# Offline, with a mocked provider: the passed-through disks keep their order on the SCSI bus, and the CD-ROM drive holds
# the ISO of the VM's node

mock_provider "proxmox" {}

# A mocked provider can't import, so the imported VM gets an empty state of its own
override_resource {
  target = proxmox_virtual_environment_vm.omv
  values = {}
}

override_resource {
  target = proxmox_download_file.installer_iso
  values = { id = "local:iso/installer.iso" }
}

variables {
  endpoint  = "https://192.0.2.1:8006/"
  api_token = "terraform@pve!test=00000000-0000-0000-0000-000000000000"
  vm = {
    name              = "nas-a"
    node_name         = "pve-a"
    vm_id             = 550
    cpu               = 2
    memory            = 8192
    disk              = 64
    mac_address       = "BC:24:11:00:00:02"
    passthrough_disks = ["/dev/disk/by-label/disk-a", "/dev/disk/by-label/disk-b"]
  }
  iso_datastore = "local"
  vm_datastore  = "local-lvm"
  bridge        = "vmbr0"
}

run "passthrough_disks_follow_the_boot_disk_in_order" {
  command = plan

  assert {
    condition = (
      [for disk in proxmox_virtual_environment_vm.omv.disk : disk.interface] == ["scsi0", "scsi1", "scsi2"]
      && [for disk in proxmox_virtual_environment_vm.omv.disk : disk.path_in_datastore if disk.datastore_id == ""]
      == ["/dev/disk/by-label/disk-a", "/dev/disk/by-label/disk-b"]
    )
    error_message = "The boot disk isn't scsi0, or the passed-through disks aren't scsi1, scsi2, ... in the list's order"
  }

  assert {
    condition = (
      proxmox_virtual_environment_vm.omv.cdrom[0].file_id == proxmox_download_file.installer_iso.id
      && proxmox_download_file.installer_iso.node_name == "pve-a"
    )
    error_message = "The VM's CD-ROM drive doesn't hold the ISO, or the ISO isn't on the VM's node"
  }
}

run "no_passthrough_disks_leaves_the_boot_disk_only" {
  command = plan
  variables {
    vm = {
      name              = "nas-a"
      node_name         = "pve-a"
      vm_id             = 550
      cpu               = 2
      memory            = 8192
      disk              = 64
      mac_address       = "BC:24:11:00:00:02"
      passthrough_disks = []
    }
  }

  assert {
    condition     = [for disk in proxmox_virtual_environment_vm.omv.disk : disk.interface] == ["scsi0"]
    error_message = "Without passed-through disks, the VM should have only its boot disk"
  }
}

# Each wrong value fails on its own variable's validation, before anything reaches Proxmox

run "passthrough_disk_listed_twice_is_refused" {
  command = plan
  variables {
    vm = {
      name              = "nas-a"
      node_name         = "pve-a"
      vm_id             = 550
      cpu               = 2
      memory            = 8192
      disk              = 64
      mac_address       = "BC:24:11:00:00:02"
      passthrough_disks = ["/dev/disk/by-label/disk-a", "/dev/disk/by-label/disk-a"]
    }
  }
  expect_failures = [var.vm]
}

run "passthrough_disk_outside_dev_is_refused" {
  command = plan
  variables {
    vm = {
      name              = "nas-a"
      node_name         = "pve-a"
      vm_id             = 550
      cpu               = 2
      memory            = 8192
      disk              = 64
      mac_address       = "BC:24:11:00:00:02"
      passthrough_disks = ["disk-a"]
    }
  }
  expect_failures = [var.vm]
}

run "memory_given_in_gib_is_refused" {
  command = plan
  variables {
    vm = {
      name              = "nas-a"
      node_name         = "pve-a"
      vm_id             = 550
      cpu               = 2
      memory            = 8
      disk              = 64
      mac_address       = "BC:24:11:00:00:02"
      passthrough_disks = []
    }
  }
  expect_failures = [var.vm]
}

run "api_token_without_its_id_is_refused" {
  command = plan
  variables {
    api_token = "00000000-0000-0000-0000-000000000000"
  }
  expect_failures = [var.api_token]
}

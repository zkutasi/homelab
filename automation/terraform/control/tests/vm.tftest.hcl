# Offline, with a mocked provider: the VM takes its values, and its CD-ROM drive holds the ISO of the VM's node

mock_provider "proxmox" {}

# A mocked provider can't import, so the imported VM gets an empty state of its own
override_resource {
  target = proxmox_virtual_environment_vm.control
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
    name        = "control-a"
    node_name   = "pve-a"
    vm_id       = 500
    cpu         = 2
    memory      = 8192
    disk        = 64
    mac_address = "BC:24:11:00:00:01"
  }
  iso_datastore = "local"
  vm_datastore  = "local-lvm"
  bridge        = "vmbr0"
}

run "vm_takes_its_values" {
  command = plan

  assert {
    condition = (
      proxmox_virtual_environment_vm.control.node_name == "pve-a"
      && proxmox_virtual_environment_vm.control.vm_id == 500
      && proxmox_virtual_environment_vm.control.disk[0].size == 64
      && proxmox_virtual_environment_vm.control.network_device[0].mac_address == "BC:24:11:00:00:01"
    )
    error_message = "The VM doesn't take its node, id, disk size or MAC address from var.vm"
  }

  assert {
    condition = (
      proxmox_virtual_environment_vm.control.cdrom[0].file_id == proxmox_download_file.installer_iso.id
      && proxmox_download_file.installer_iso.node_name == "pve-a"
    )
    error_message = "The VM's CD-ROM drive doesn't hold the ISO, or the ISO isn't on the VM's node"
  }
}

# Each wrong value fails on its own variable's validation, before anything reaches Proxmox

run "memory_given_in_gib_is_refused" {
  command = plan
  variables {
    vm = {
      name        = "control-a"
      node_name   = "pve-a"
      vm_id       = 500
      cpu         = 2
      memory      = 8
      disk        = 64
      mac_address = "BC:24:11:00:00:01"
    }
  }
  expect_failures = [var.vm]
}

run "lower_case_mac_address_is_refused" {
  command = plan
  variables {
    vm = {
      name        = "control-a"
      node_name   = "pve-a"
      vm_id       = 500
      cpu         = 2
      memory      = 8192
      disk        = 64
      mac_address = "bc:24:11:00:00:01"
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

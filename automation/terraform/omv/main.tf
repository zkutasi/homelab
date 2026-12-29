terraform {
  required_version = "~> 1.12"
  required_providers {
    proxmox = {
      source  = "bpg/proxmox"
      version = "0.127.0"
    }
  }
}

provider "proxmox" {
  endpoint  = var.endpoint
  api_token = var.api_token
  insecure  = true
}

locals {
  # The release the VM was installed from, still in its CD-ROM drive; not bumped (see the README)
  iso_release  = "7.4.17"
  iso_checksum = "ee20ddab3e42b320972cf3446b413ac698b4e5b85d1482ec52c8fdf247ffb28e"
}

# The VM and its ISO were set up by hand, before Terraform managed them
import {
  to = proxmox_download_file.installer_iso
  id = "${var.vm.node_name}/${var.iso_datastore}:iso/openmediavault_${local.iso_release}-amd64.iso"
}

import {
  to = proxmox_virtual_environment_vm.omv
  id = "${var.vm.node_name}/${var.vm.vm_id}"
}

resource "proxmox_download_file" "installer_iso" {
  content_type       = "iso"
  datastore_id       = var.iso_datastore
  node_name          = var.vm.node_name
  url                = "https://sourceforge.net/projects/openmediavault/files/iso/${local.iso_release}/openmediavault_${local.iso_release}-amd64.iso/download"
  checksum           = local.iso_checksum
  checksum_algorithm = "sha256"
  file_name          = "openmediavault_${local.iso_release}-amd64.iso"
  overwrite          = false

  lifecycle {
    ignore_changes = [checksum, checksum_algorithm, url]
  }
}

resource "proxmox_virtual_environment_vm" "omv" {
  name                = var.vm.name
  node_name           = var.vm.node_name
  vm_id               = var.vm.vm_id
  boot_order          = ["scsi0", "ide2", "net0"]
  scsi_hardware       = "virtio-scsi-single"
  reboot_after_update = false

  operating_system {
    type = "l26"
  }

  cdrom {
    interface = "ide2"
    file_id   = proxmox_download_file.installer_iso.id
  }

  cpu {
    cores = var.vm.cpu
    type  = "host"
  }

  memory {
    dedicated = var.vm.memory
  }

  disk {
    datastore_id = var.vm_datastore
    interface    = "scsi0"
    iothread     = true
    size         = var.vm.disk
  }

  # The NAS's hard disks, passed through whole, as scsi1, scsi2, ... in the order of the list
  dynamic "disk" {
    for_each = var.vm.passthrough_disks
    content {
      datastore_id      = ""
      path_in_datastore = disk.value
      interface         = "scsi${disk.key + 1}"
    }
  }

  network_device {
    bridge      = var.bridge
    firewall    = true
    mac_address = var.vm.mac_address
  }

  lifecycle {
    prevent_destroy = true
  }
}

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
  iso_release  = "24.04.3"
  iso_checksum = "c3514bf0056180d09376462a7a1b4f213c1d6e8ea67fae5c25099c6fd3d8274b"
}

# The VM and its ISO were set up by hand, before Terraform managed them
import {
  to = proxmox_download_file.installer_iso
  id = "${var.vm.node_name}/${var.iso_datastore}:iso/ubuntu-${local.iso_release}-live-server-amd64.iso"
}

import {
  to = proxmox_virtual_environment_vm.control
  id = "${var.vm.node_name}/${var.vm.vm_id}"
}

resource "proxmox_download_file" "installer_iso" {
  content_type       = "iso"
  datastore_id       = var.iso_datastore
  node_name          = var.vm.node_name
  url                = "https://releases.ubuntu.com/${local.iso_release}/ubuntu-${local.iso_release}-live-server-amd64.iso"
  checksum           = local.iso_checksum
  checksum_algorithm = "sha256"
  file_name          = "ubuntu-${local.iso_release}-live-server-amd64.iso"
  overwrite          = false

  lifecycle {
    ignore_changes = [checksum, checksum_algorithm, url]
  }
}

resource "proxmox_virtual_environment_vm" "control" {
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

  network_device {
    bridge      = var.bridge
    firewall    = true
    mac_address = var.vm.mac_address
  }

  lifecycle {
    prevent_destroy = true
  }
}

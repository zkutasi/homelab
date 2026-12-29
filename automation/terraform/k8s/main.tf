terraform {
  required_version = "~> 1.12"
  required_providers {
    proxmox = {
      source  = "bpg/proxmox"
      version = "0.127.0"
    }
    htpasswd = {
      source  = "loafoe/htpasswd"
      version = "1.2.1"
    }
  }
}

provider "proxmox" {
  endpoint  = var.endpoint
  api_token = var.api_token
  insecure  = true
  ssh {
    username = "terraform"
    password = var.ssh_password
    dynamic "node" {
      for_each = var.pves
      content {
        name    = node.value["name"]
        address = node.value["address"]
      }
    }
  }
}

provider "htpasswd" {
}

resource "htpasswd_password" "hash" {
  password = var.password
}

locals {
  # renovate: datasource=custom.ubuntu-cloud-images depName=com.ubuntu.cloud:server:24.04:amd64
  ubuntu_release  = "20250502.1"
  ubuntu_checksum = "8e7d1781c14d309f4ad6fa01d6cdb5fbf6adf95a509394135634f6a283d1f33f"

  # The PVEs and the VMs keyed by name, so that each object follows its name rather than its position in a list
  pves            = { for pve in var.pves : pve.name => pve }
  k8s_controllers = { for vm in var.k8s_controllers : vm.name => vm }
  k8s_workers     = { for vm in var.k8s_workers : vm.name => vm }
}

resource "proxmox_virtual_environment_download_file" "ubuntu_cloud_image" {
  for_each     = local.pves
  content_type = "iso"
  datastore_id = var.image_datastore
  node_name    = each.key

  url                = "https://cloud-images.ubuntu.com/releases/noble/release-${local.ubuntu_release}/ubuntu-24.04-server-cloudimg-amd64.img"
  checksum           = local.ubuntu_checksum
  checksum_algorithm = "sha256"
  file_name          = "noble-server-cloudimg-amd64.img"
  overwrite          = false
}

resource "proxmox_virtual_environment_file" "user_data_cloud_config" {
  for_each     = local.pves
  content_type = "snippets"
  datastore_id = var.image_datastore
  node_name    = each.key

  source_raw {
    data = <<-EOF
    #cloud-config
    timezone: ${var.timezone}
    users:
      - default
      - name: ${var.username}
        passwd: ${htpasswd_password.hash.sha512}
        lock_passwd: false
        groups:
          - sudo
        shell: /bin/bash
        sudo: ALL=(ALL) NOPASSWD:ALL
    ssh_pwauth: True
    package_update: true
    packages:
      - qemu-guest-agent
      - net-tools
      - curl
    runcmd:
      - systemctl enable qemu-guest-agent
      - systemctl start qemu-guest-agent
      - echo "done" > /tmp/cloud-config.done
    EOF

    file_name = "user-data-cloud-config.yaml"
  }
}

resource "proxmox_virtual_environment_file" "meta_data_cloud_config_controller" {
  for_each     = local.k8s_controllers
  content_type = "snippets"
  datastore_id = var.image_datastore
  node_name    = each.value.node_name

  source_raw {
    data = <<-EOF
    #cloud-config
    local-hostname: ${each.key}
    EOF

    file_name = "meta-data-${each.key}.yaml"
  }
}

resource "proxmox_virtual_environment_file" "meta_data_cloud_config_worker" {
  for_each     = local.k8s_workers
  content_type = "snippets"
  datastore_id = var.image_datastore
  node_name    = each.value.node_name

  source_raw {
    data = <<-EOF
    #cloud-config
    local-hostname: ${each.key}
    EOF

    file_name = "meta-data-${each.key}.yaml"
  }
}

resource "proxmox_virtual_environment_vm" "k8s_controller_vm" {
  for_each            = local.k8s_controllers
  name                = each.key
  description         = "Kubernetes controller node, managed by Terraform (automation/terraform/k8s)"
  tags                = ["controller", "kubernetes", "terraform"]
  node_name           = each.value.node_name
  vm_id               = each.value.vm_id
  reboot_after_update = false

  startup {
    order    = 1
    up_delay = 60
  }

  agent {
    enabled = true
  }

  operating_system {
    type = "l26"
  }

  initialization {
    ip_config {
      ipv4 {
        address = each.value.address
        gateway = var.gateway
      }
    }
    dns {
      domain  = var.dns_domain
      servers = var.dns_servers
    }

    user_data_file_id = proxmox_virtual_environment_file.user_data_cloud_config[each.value.node_name].id
    meta_data_file_id = proxmox_virtual_environment_file.meta_data_cloud_config_controller[each.key].id
  }

  cpu {
    cores = each.value.cpu
    type  = "host"
  }

  memory {
    dedicated = each.value.memory
    floating  = each.value.memory
  }

  disk {
    datastore_id = var.vm_datastore
    discard      = "on"
    file_id      = proxmox_virtual_environment_download_file.ubuntu_cloud_image[each.value.node_name].id
    interface    = "sata0"
    size         = each.value.disk
    ssd          = true
  }

  network_device {
    bridge = var.bridge
  }

  serial_device {}

  lifecycle {
    ignore_changes = [disk[0].file_id, initialization]
  }
}

resource "proxmox_virtual_environment_vm" "k8s_worker_vm" {
  for_each            = local.k8s_workers
  name                = each.key
  description         = "Kubernetes worker node, managed by Terraform (automation/terraform/k8s)"
  tags                = ["kubernetes", "terraform", "worker"]
  node_name           = each.value.node_name
  vm_id               = each.value.vm_id
  reboot_after_update = false

  startup {
    order = 2
  }

  agent {
    enabled = true
  }

  operating_system {
    type = "l26"
  }

  initialization {
    ip_config {
      ipv4 {
        address = each.value.address
        gateway = var.gateway
      }
    }
    dns {
      domain  = var.dns_domain
      servers = var.dns_servers
    }

    user_data_file_id = proxmox_virtual_environment_file.user_data_cloud_config[each.value.node_name].id
    meta_data_file_id = proxmox_virtual_environment_file.meta_data_cloud_config_worker[each.key].id
  }

  cpu {
    cores = each.value.cpu
    type  = "host"
  }

  memory {
    dedicated = each.value.memory
    floating  = each.value.memory
  }

  disk {
    datastore_id = var.vm_datastore
    discard      = "on"
    file_id      = proxmox_virtual_environment_download_file.ubuntu_cloud_image[each.value.node_name].id
    interface    = "sata0"
    size         = each.value.disk
    ssd          = true
  }

  disk {
    datastore_id = var.vm_datastore
    discard      = "on"
    interface    = "sata1"
    size         = each.value.disk_data
    ssd          = true
  }

  network_device {
    bridge = var.bridge
  }

  serial_device {}

  lifecycle {
    ignore_changes = [disk[0].file_id, initialization]
  }
}

variable "endpoint" {
  description = "The PVE API's address, e.g. https://<PVE address>:8006/"
  type        = string

  validation {
    condition     = can(regex("^https://[^/]+(/.*)?$", var.endpoint))
    error_message = "endpoint must be an https:// URL."
  }
}

variable "api_token" {
  description = "The Terraform user's Proxmox API token, as terraform@pve!<token name>=<secret>"
  type        = string
  sensitive   = true

  validation {
    condition     = can(regex("^[^@!=\\s]+@[^@!=\\s]+![^@!=\\s]+=\\S+$", var.api_token))
    error_message = "api_token must be the full <user>@<realm>!<token name>=<secret> string."
  }
}

variable "vm" {
  description = "The OpenMediaVault VM: `name`, `node_name` (the PVE it runs on), `vm_id`, `cpu` (cores), `memory` (MiB), `disk` (the boot disk, GiB), `mac_address` (its network device's) and `passthrough_disks` (the PVE's hard disks passed through whole, as device paths such as /dev/disk/by-label/<label>)"
  type = object({
    cpu               = number
    disk              = number
    mac_address       = string
    memory            = number
    name              = string
    node_name         = string
    passthrough_disks = list(string)
    vm_id             = number
  })

  validation {
    condition = (
      var.vm.cpu >= 1 && var.vm.disk >= 1 && var.vm.memory >= 1024
      && floor(var.vm.cpu) == var.vm.cpu && floor(var.vm.disk) == var.vm.disk && floor(var.vm.memory) == var.vm.memory
    )
    error_message = "The VM needs whole numbers: cpu at least 1, disk at least 1 (GiB) and memory at least 1024 (MiB, not GiB)."
  }

  validation {
    condition     = var.vm.vm_id >= 100 && floor(var.vm.vm_id) == var.vm.vm_id
    error_message = "vm_id must be a whole number of at least 100, as Proxmox requires."
  }

  validation {
    condition     = can(regex("^([0-9A-F]{2}:){5}[0-9A-F]{2}$", var.vm.mac_address))
    error_message = "mac_address must be six upper-case hex pairs separated by colons, as Proxmox writes it, e.g. BC:24:11:00:00:01."
  }

  validation {
    condition = (
      length(var.vm.passthrough_disks) <= 30
      && length(distinct(var.vm.passthrough_disks)) == length(var.vm.passthrough_disks)
      && alltrue([for path in var.vm.passthrough_disks : startswith(path, "/dev/")])
    )
    error_message = "passthrough_disks takes at most 30 device paths (scsi1 to scsi30), each under /dev/ and only once."
  }
}

variable "iso_datastore" {
  description = "The PVE storage, with the iso content type, holding the ISO the VM was installed from"
  type        = string

  validation {
    condition     = length(var.iso_datastore) > 0
    error_message = "iso_datastore must not be empty."
  }
}

variable "vm_datastore" {
  description = "The PVE storage the VM's boot disk is on"
  type        = string

  validation {
    condition     = length(var.vm_datastore) > 0
    error_message = "vm_datastore must not be empty."
  }
}

variable "bridge" {
  description = "The PVE network bridge the VM is connected to, e.g. vmbr0"
  type        = string

  validation {
    condition     = length(var.bridge) > 0
    error_message = "bridge must not be empty."
  }
}

variable "pves" {
  description = "The Proxmox Virtual Environments (PVE) the VMs go on: `name` is the PVE node's name, `address` its IP, which Terraform uploads the snippets to over SSH"
  type = list(object({
    name    = string
    address = string
  }))

  validation {
    condition     = length(var.pves) > 0 && length(distinct(var.pves[*].name)) == length(var.pves)
    error_message = "pves needs at least one PVE, and each PVE name only once."
  }

  validation {
    condition     = alltrue([for pve in var.pves : can(cidrhost("${pve.address}/32", 0))])
    error_message = "Each PVE's address must be an IPv4 address, without a mask."
  }
}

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

variable "ssh_password" {
  description = "The password of the Linux user terraform on the PVEs, which Terraform logs in with over SSH"
  type        = string
  sensitive   = true

  validation {
    condition     = length(var.ssh_password) > 0
    error_message = "ssh_password must not be empty."
  }
}

variable "k8s_controllers" {
  description = "The Kubernetes controller VMs: `name` (the hostname), `node_name` (the PVE it goes on, one of pves), `vm_id`, `address` (IPv4 with its mask, e.g. 192.0.2.10/24), `cpu` (cores), `memory` (MiB) and `disk` (the boot disk, GiB)"
  type = list(object({
    address   = string
    cpu       = number
    disk      = number
    memory    = number
    name      = string
    node_name = string
    vm_id     = number
  }))

  validation {
    condition     = alltrue([for vm in var.k8s_controllers : contains(var.pves[*].name, vm.node_name)])
    error_message = "Each controller's node_name must be the name of one of pves."
  }

  validation {
    condition     = alltrue([for vm in var.k8s_controllers : can(cidrhost(vm.address, 0)) && strcontains(vm.address, "/")])
    error_message = "Each controller's address must be an IPv4 address with its mask, e.g. 192.0.2.10/24."
  }

  validation {
    condition = alltrue([
      for vm in var.k8s_controllers :
      vm.cpu >= 1 && vm.disk >= 1 && vm.memory >= 1024 && floor(vm.cpu) == vm.cpu && floor(vm.disk) == vm.disk && floor(vm.memory) == vm.memory
    ])
    error_message = "Each controller needs whole numbers: cpu at least 1, disk at least 1 (GiB) and memory at least 1024 (MiB, not GiB)."
  }

  validation {
    condition     = alltrue([for vm in var.k8s_controllers : vm.vm_id >= 100 && floor(vm.vm_id) == vm.vm_id])
    error_message = "Each controller's vm_id must be a whole number of at least 100, as Proxmox requires."
  }
}

variable "k8s_workers" {
  description = "The Kubernetes worker VMs: the fields of k8s_controllers, plus `disk_data` (the data disk, GiB)"
  type = list(object({
    address   = string
    cpu       = number
    disk      = number
    disk_data = number
    memory    = number
    name      = string
    node_name = string
    vm_id     = number
  }))

  validation {
    condition     = alltrue([for vm in var.k8s_workers : contains(var.pves[*].name, vm.node_name)])
    error_message = "Each worker's node_name must be the name of one of pves."
  }

  validation {
    condition     = alltrue([for vm in var.k8s_workers : can(cidrhost(vm.address, 0)) && strcontains(vm.address, "/")])
    error_message = "Each worker's address must be an IPv4 address with its mask, e.g. 192.0.2.11/24."
  }

  validation {
    condition = alltrue([
      for vm in var.k8s_workers :
      vm.cpu >= 1 && vm.disk >= 1 && vm.disk_data >= 1 && vm.memory >= 1024
      && floor(vm.cpu) == vm.cpu && floor(vm.disk) == vm.disk && floor(vm.disk_data) == vm.disk_data && floor(vm.memory) == vm.memory
    ])
    error_message = "Each worker needs whole numbers: cpu at least 1, disk and disk_data at least 1 (GiB) and memory at least 1024 (MiB, not GiB)."
  }

  validation {
    condition     = alltrue([for vm in var.k8s_workers : vm.vm_id >= 100 && floor(vm.vm_id) == vm.vm_id])
    error_message = "Each worker's vm_id must be a whole number of at least 100, as Proxmox requires."
  }

  # Checked here, as it needs both lists
  validation {
    condition = (
      length(distinct(concat(var.k8s_controllers[*].name, var.k8s_workers[*].name))) == length(var.k8s_controllers) + length(var.k8s_workers)
      && length(distinct(concat(var.k8s_controllers[*].vm_id, var.k8s_workers[*].vm_id))) == length(var.k8s_controllers) + length(var.k8s_workers)
      && length(distinct(concat(var.k8s_controllers[*].address, var.k8s_workers[*].address))) == length(var.k8s_controllers) + length(var.k8s_workers)
    )
    error_message = "Each name, vm_id and address may be used only once, across the controllers and the workers."
  }
}

variable "username" {
  description = "The user created on the VMs"
  type        = string

  validation {
    condition     = can(regex("^[a-z_][a-z0-9_-]*$", var.username))
    error_message = "username must be a Linux user name: lowercase letters, digits, - and _, not starting with a digit or -."
  }
}

variable "password" {
  description = "The password of the user created on the VMs, 32 letters and digits"
  type        = string
  sensitive   = true

  validation {
    condition     = length(var.password) > 0
    error_message = "password must not be empty."
  }
}

variable "timezone" {
  description = "The VMs' timezone, e.g. Europe/Budapest"
  type        = string

  validation {
    condition     = can(regex("^[A-Za-z0-9_+-]+(/[A-Za-z0-9_+-]+)*$", var.timezone))
    error_message = "timezone must be a tz database name, e.g. Europe/Budapest."
  }
}

variable "gateway" {
  description = "The VMs' default gateway, an IPv4 address"
  type        = string

  validation {
    condition     = can(cidrhost("${var.gateway}/32", 0))
    error_message = "gateway must be an IPv4 address, without a mask."
  }
}

variable "dns_domain" {
  description = "The VMs' DNS search domain"
  type        = string

  validation {
    condition     = length(var.dns_domain) > 0
    error_message = "dns_domain must not be empty."
  }
}

variable "dns_servers" {
  description = "The VMs' DNS servers, IPv4 addresses"
  type        = list(string)

  validation {
    condition     = length(var.dns_servers) > 0 && alltrue([for server in var.dns_servers : can(cidrhost("${server}/32", 0))])
    error_message = "dns_servers needs at least one IPv4 address, without a mask."
  }
}

variable "image_datastore" {
  description = "The PVE storage for the Ubuntu cloud image and the cloud-init snippets: local, the only one the terraform user may write snippets into"
  type        = string

  validation {
    condition     = var.image_datastore == "local"
    error_message = "image_datastore must be local: the terraform user may write the snippets with sudo only into /var/lib/vz/snippets."
  }
}

variable "vm_datastore" {
  description = "The PVE storage the VMs' disks are created on"
  type        = string

  validation {
    condition     = length(var.vm_datastore) > 0
    error_message = "vm_datastore must not be empty."
  }
}

variable "bridge" {
  description = "The PVE network bridge the VMs are connected to, e.g. vmbr0"
  type        = string

  validation {
    condition     = length(var.bridge) > 0
    error_message = "bridge must not be empty."
  }
}

# Offline, with mocked providers: each VM takes the image and the user-data snippet of its own node, and a meta-data
# snippet of its own on that node

mock_provider "proxmox" {}

# The provider checks the file ids' format, so each file gets a fixed id of its own
override_resource {
  target = proxmox_virtual_environment_download_file.ubuntu_cloud_image["pve-a"]
  values = { id = "local:iso/image-pve-a.img" }
}

override_resource {
  target = proxmox_virtual_environment_file.user_data_cloud_config["pve-a"]
  values = { id = "local:snippets/user-data-pve-a.yaml" }
}

override_resource {
  target = proxmox_virtual_environment_download_file.ubuntu_cloud_image["pve-b"]
  values = { id = "local:iso/image-pve-b.img" }
}

override_resource {
  target = proxmox_virtual_environment_file.user_data_cloud_config["pve-b"]
  values = { id = "local:snippets/user-data-pve-b.yaml" }
}

override_resource {
  target = proxmox_virtual_environment_file.meta_data_cloud_config_controller["controller-a"]
  values = { id = "local:snippets/meta-data-controller-a.yaml" }
}

override_resource {
  target = proxmox_virtual_environment_file.meta_data_cloud_config_controller["controller-b"]
  values = { id = "local:snippets/meta-data-controller-b.yaml" }
}

override_resource {
  target = proxmox_virtual_environment_file.meta_data_cloud_config_worker["worker-a"]
  values = { id = "local:snippets/meta-data-worker-a.yaml" }
}

override_resource {
  target = proxmox_virtual_environment_file.meta_data_cloud_config_worker["worker-b"]
  values = { id = "local:snippets/meta-data-worker-b.yaml" }
}

mock_provider "htpasswd" {}

variables {
  pves = [
    { name = "pve-a", address = "192.0.2.1" },
    { name = "pve-b", address = "192.0.2.2" },
  ]
  endpoint     = "https://192.0.2.1:8006/"
  api_token    = "terraform@pve!test=00000000-0000-0000-0000-000000000000"
  ssh_password = "test-ssh-password"
  k8s_controllers = [
    { name = "controller-a", node_name = "pve-a", vm_id = 100, address = "192.0.2.10/24", cpu = 2, disk = 20, memory = 4096 },
    { name = "controller-b", node_name = "pve-b", vm_id = 200, address = "192.0.2.20/24", cpu = 2, disk = 20, memory = 4096 },
  ]
  k8s_workers = [
    { name = "worker-a", node_name = "pve-a", vm_id = 101, address = "192.0.2.11/24", cpu = 4, disk = 20, disk_data = 100, memory = 8192 },
    { name = "worker-b", node_name = "pve-b", vm_id = 201, address = "192.0.2.21/24", cpu = 4, disk = 20, disk_data = 100, memory = 8192 },
  ]
  username        = "test-user"
  password        = "test-password"
  timezone        = "Etc/UTC"
  gateway         = "192.0.2.254"
  dns_domain      = "example.test"
  dns_servers     = ["192.0.2.53"]
  image_datastore = "local"
  vm_datastore    = "local-lvm"
  bridge          = "vmbr0"
}

run "each_vm_uses_its_own_node_files" {
  command = apply

  assert {
    condition = alltrue([
      for name, vm in merge(proxmox_virtual_environment_vm.k8s_controller_vm, proxmox_virtual_environment_vm.k8s_worker_vm) :
      vm.disk[0].file_id == proxmox_virtual_environment_download_file.ubuntu_cloud_image[vm.node_name].id
    ])
    error_message = "A VM's boot disk isn't imported from the image of its own node"
  }

  assert {
    condition = alltrue([
      for name, vm in merge(proxmox_virtual_environment_vm.k8s_controller_vm, proxmox_virtual_environment_vm.k8s_worker_vm) :
      vm.initialization[0].user_data_file_id == proxmox_virtual_environment_file.user_data_cloud_config[vm.node_name].id
    ])
    error_message = "A VM doesn't use the user-data snippet of its own node"
  }

  assert {
    condition = alltrue(concat(
      [for name, vm in proxmox_virtual_environment_vm.k8s_controller_vm :
      vm.initialization[0].meta_data_file_id == proxmox_virtual_environment_file.meta_data_cloud_config_controller[name].id],
      [for name, vm in proxmox_virtual_environment_vm.k8s_worker_vm :
      vm.initialization[0].meta_data_file_id == proxmox_virtual_environment_file.meta_data_cloud_config_worker[name].id],
    ))
    error_message = "A VM doesn't use its own meta-data snippet"
  }

  assert {
    condition = alltrue(concat(
      [for name, snippet in proxmox_virtual_environment_file.meta_data_cloud_config_controller :
        snippet.node_name == var.k8s_controllers[index(var.k8s_controllers[*].name, name)].node_name
      && snippet.source_raw[0].file_name == "meta-data-${name}.yaml"],
      [for name, snippet in proxmox_virtual_environment_file.meta_data_cloud_config_worker :
        snippet.node_name == var.k8s_workers[index(var.k8s_workers[*].name, name)].node_name
      && snippet.source_raw[0].file_name == "meta-data-${name}.yaml"],
    ))
    error_message = "A meta-data snippet isn't on its VM's node, or isn't named after the VM"
  }

  assert {
    condition = (
      sort(keys(proxmox_virtual_environment_download_file.ubuntu_cloud_image)) == tolist(["pve-a", "pve-b"])
      && sort(keys(proxmox_virtual_environment_file.user_data_cloud_config)) == tolist(["pve-a", "pve-b"])
    )
    error_message = "Every PVE gets one image and one user-data snippet"
  }
}

# Each wrong value fails on its own variable's validation, before anything reaches Proxmox

run "memory_given_in_gib_is_refused" {
  command = plan
  variables {
    k8s_controllers = [
      { name = "controller-a", node_name = "pve-a", vm_id = 100, address = "192.0.2.10/24", cpu = 2, disk = 20, memory = 4 },
    ]
  }
  expect_failures = [var.k8s_controllers]
}

run "node_name_missing_from_pves_is_refused" {
  command = plan
  variables {
    k8s_workers = [
      { name = "worker-c", node_name = "pve-c", vm_id = 301, address = "192.0.2.31/24", cpu = 4, disk = 20, disk_data = 100, memory = 8192 },
    ]
  }
  expect_failures = [var.k8s_workers]
}

run "address_without_mask_is_refused" {
  command = plan
  variables {
    k8s_controllers = [
      { name = "controller-a", node_name = "pve-a", vm_id = 100, address = "192.0.2.10", cpu = 2, disk = 20, memory = 4096 },
    ]
  }
  expect_failures = [var.k8s_controllers]
}

run "vm_id_used_by_a_controller_and_a_worker_is_refused" {
  command = plan
  variables {
    k8s_workers = [
      { name = "worker-a", node_name = "pve-a", vm_id = 100, address = "192.0.2.11/24", cpu = 4, disk = 20, disk_data = 100, memory = 8192 },
    ]
  }
  expect_failures = [var.k8s_workers]
}

run "name_used_by_a_controller_and_a_worker_is_refused" {
  command = plan
  variables {
    k8s_workers = [
      { name = "controller-a", node_name = "pve-a", vm_id = 101, address = "192.0.2.11/24", cpu = 4, disk = 20, disk_data = 100, memory = 8192 },
    ]
  }
  expect_failures = [var.k8s_workers]
}

run "api_token_without_its_id_is_refused" {
  command = plan
  variables {
    api_token = "00000000-0000-0000-0000-000000000000"
  }
  expect_failures = [var.api_token]
}

run "image_datastore_other_than_local_is_refused" {
  command = plan
  variables {
    image_datastore = "nfs-share"
  }
  expect_failures = [var.image_datastore]
}

run "pve_address_with_a_mask_is_refused" {
  command = plan
  variables {
    pves = [
      { name = "pve-a", address = "192.0.2.1/24" },
      { name = "pve-b", address = "192.0.2.2" },
    ]
  }
  expect_failures = [var.pves]
}

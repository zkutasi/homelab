# Semaphore UI

Modern UI and powerful API for Ansible, Terraform/OpenTofu/Terragrunt, PowerShell and other DevOps tools.

- [Official site](https://semaphoreui.com/)
- [Source repository](https://github.com/semaphoreui/semaphore)
- [Documentation](https://semaphoreui.com/docs)
- [Image repo](https://hub.docker.com/r/semaphoreui/semaphore)
- ~~Other sites~~

## The setup

The homelab has a bunch of Ansible playbooks. Some of them require scheduled execution, like the SW updates.

## Prerequisites

- A git repo that has the automations in it
- A way the inventory can be injected
  - In the same (public) git repo protected with Ansible Vault
  - In a separate private git repo (preferred)

## Usage

### Ansible inventory setup

Variables that are shared by several Apps are not listed here, but in the more generic README files higher up in the folder structure, that cover all Apps or a whole group of Apps. Only the variables specific to this App are listed below.

1. Add the following variables to the inventory, usually where the Level column says: `all` into `group_vars/all`, a group's name into that group's `group_vars` file, `host` into the host's own entry. Any of them can be set at another level where needed:

    |Name|Level|Mandatory/Optional|Details|
    |----|-----|------------------|-------|
    |semaphoreui_username|all|M|The username of the admin user to create|
    |semaphoreui_password|all|M|The password of the admin user|

### Deploy the app

1. Generate configuration from the Ansible inventory

    ```bash
    ./common-ansible-run-playbook.sh --playbook automation/semaphoreui/generate-configuration.yaml --no-check
    ```

2. Install with the provided script

    ```bash
    ./deploy-k8s.sh
    ```

### Post deployment

On the GUI, set up the required things: Repositories, Inventories, Task Templates, etc....

## Metrics, Alerts, Notifications

## Commands

## Notable comments

- In the world of automation, SemaphoreUI seems a bit limiting: cannot execute commands in their own custom docker container, and I could not solve the secret handling with SOPS only as I could not chain together a pipeline with one Script Task and one Ansible Task. Not to mention the SOPS binary is nowhere to be found in Semaphore's environment.
- Certain things are only for certain kinds of Tasks: Vaults can only be passed to Ansible type of tasks for example
- Ansible Vault is highly recommended, as Semaphore UI closely integrates into Vault and is able to use the decryption facilities. No extra commands or dependencies required. Otherwise it is pretty hard to provide the inventory from the git repo itself.

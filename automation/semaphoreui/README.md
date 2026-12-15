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
    |semaphoreui.username|all|M|The username of the admin user to create|
    |semaphoreui.password|all|M|The password of the admin user|
    |semaphoreui.url|all|M|The URL to access Semaphore UI on|
    |semaphoreui.ssh_keys|all|M|The SSH keys Semaphore clones the repositories with, each with `name`, `private_key` and an optional `login` and `passphrase`. Generate one with `ssh-keygen -t ed25519 -N '' -f semaphore-key`, e.g. as a read-only deploy key|
    |semaphoreui.repositories|all|M|The git repositories Semaphore clones, each with `name`, `git_url`, `ssh_key` (the name of an entry of `semaphoreui.ssh_keys`) and an optional `git_branch`, default `master`. The first one is the default repository of the task templates|
    |semaphoreui.inventories|all|M|The Ansible inventories, each with `name`, `repository` (the name of an entry of `semaphoreui.repositories`), `path` inside it, `ssh_key` (the key Ansible connects to the hosts with) and an optional `type`, default `file`. The first one is the default inventory of the task templates|
    |semaphoreui.environments|all|O|The environments, each with `name` and optional `extra_vars` and `env` dictionaries. Default is one empty environment named `Empty`. The first one is the default environment of the task templates|
    |semaphoreui.project_name|all|O|The project that holds the task templates. Default is `homelab`|
    |semaphoreui.templates|all|O|The task templates to keep in sync, each with `name`, `playbook`, and optionally `limit` (one inventory group), `cron` (a schedule), `arguments` (a list), `app` (default `ansible`), and `repository`, `inventory` and `environment` by name (default: the first of each list). Default is none|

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

1. Set up the project, its SSH keys, repositories, inventories, environments, task templates and their schedules

    ```bash
    ./common-ansible-run-playbook.sh --playbook automation/semaphoreui/configure-semaphoreui.yaml
    ```

## Metrics, Alerts, Notifications

## Commands

## Notable comments

- In the world of automation, SemaphoreUI seems a bit limiting: cannot execute commands in their own custom docker container, and I could not solve the secret handling with SOPS only as I could not chain together a pipeline with one Script Task and one Ansible Task. Not to mention the SOPS binary is nowhere to be found in Semaphore's environment.
- Certain things are only for certain kinds of Tasks: Vaults can only be passed to Ansible type of tasks for example
- Ansible Vault is highly recommended, as Semaphore UI closely integrates into Vault and is able to use the decryption facilities. No extra commands or dependencies required. Otherwise it is pretty hard to provide the inventory from the git repo itself.
- The configure playbook marks the task templates it manages with a description. It deletes a marked template that has left `semaphoreui.templates`, and leaves templates made on the UI alone.
- The configure playbook creates or updates repositories and inventories, and creates missing keys and environments, but never deletes any of them: Semaphore has no field to mark them as managed, so ones made on the UI can't be told apart.
- The API never returns an SSH key's private part, so the configure playbook only creates a key when it is missing, and finds it by name. A changed key has to be updated on the UI.
- Semaphore has no self-registration: only an admin creates users. LDAP and OIDC sign-ins would create users on first login, and neither is configured

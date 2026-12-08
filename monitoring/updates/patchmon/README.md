# PatchMon

Linux Patch Management & Automation Platform

- [Official site](https://patchmon.net/)
- [Source repository](https://github.com/PatchMon/PatchMon)
- [Documentation](https://patchmon.net/docs)
- ~~Image repo~~
- ~~Other sites~~

## The setup

## Prerequisites

## Usage

### Ansible inventory setup

Variables that are shared by several Apps are not listed here, but in the more generic README files higher up in the folder structure, that cover all Apps or a whole group of Apps. Only the variables specific to this App are listed below.

1. Add the following variables to the inventory, usually where the Level column says: `all` into `group_vars/all`, a group's name into that group's `group_vars` file, `host` into the host's own entry. Any of them can be set at another level where needed:

    |Name|Level|Mandatory/Optional|Details|
    |----|-----|------------------|-------|
    |patchmon_redis_password|all|M|A randomly generated password for the bundled Redis instance, of letters and digits only, e.g. from `openssl rand -hex 32`|
    |patchmon_database_password|all|M|The Postgres database password|
    |patchmon_jwt_secret|all|M|A randomly generated secret, e.g. from `openssl rand -hex 64`|
    |patchmon_admin_username|all|O|PatchMon's admin user (made on its first-run page), with which the agents playbook creates the hosts that lack the agent and gets their credentials|
    |patchmon_admin_password|all|O|The password of PatchMon's admin user|

### Deploy the app

1. Generate configuration from the Ansible inventory

    ```bash
    ./common-ansible-run-playbook.sh --playbook monitoring/updates/patchmon/central/generate-configuration.yaml --no-check
    ```

2. Install with the provided script

    ```bash
    ./deploy-k8s.sh
    ```

### Post deployment

1. Install the agent on every `linux-selfmanaged` host except the `external` ones that lack it: the playbook creates each of them in PatchMon (or gives a host PatchMon already lists new credentials), then runs that host's installer

    ```bash
    ./common-ansible-run-playbook.sh --playbook monitoring/updates/patchmon/agents/deploy-patchmon-agent.yaml --no-check
    ```

## Metrics, Alerts, Notifications

## Commands

## Notable comments

- A host counts as having the agent when it has `/etc/patchmon/credentials.yml`; to enrol it again, remove the agent first (PatchMon's `remove` script), then rerun the agents playbook.
- A host's name in PatchMon is its `id`.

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

1. Add the agents from the UI, it is just one copy-paste command per host.

## Metrics, Alerts, Notifications

## Commands

## Notable comments

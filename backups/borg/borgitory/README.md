# Borgitory

Web UI for managing BorgBackup repositories with scheduling, monitoring, and cloud sync

- [Official site](https://borgitory.com)
- [Source repository](https://github.com/mlapaglia/Borgitory)
- [Documentation](https://borgitory.com)
- [Image repo](https://hub.docker.com/r/mlapaglia/borgitory)
- ~~Other sites~~

## The setup

I only use the repository monitoring capabilities, as Borgmatic handles my daily backups perfectly fine.

## Prerequisites

## Usage

### Ansible inventory setup

Variables that are shared by several Apps are not listed here, but in the more generic README files higher up in the folder structure, that cover all Apps or a whole group of Apps. Only the variables specific to this App are listed below.

1. Add the following variables to the inventory, usually where the Level column says: `all` into `group_vars/all`, a group's name into that group's `group_vars` file, `host` into the host's own entry. Any of them can be set at another level where needed:

    |Name|Level|Mandatory/Optional|Details|
    |----|-----|------------------|-------|
    |borgitory.port|all|M|The host port of the Borgitory web UI|

### Deploy the app

1. Install with the provided script

    ```bash
    ./common-ansible-run-playbook.sh --playbook backups/borg/borgitory/deploy-borgitory.yaml --no-check
    ```

### Post deployment

## Metrics, Alerts, Notifications

## Commands

## Notable comments

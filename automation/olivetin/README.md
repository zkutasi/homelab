# OliveTin

OliveTin gives safe and simple access to predefined shell commands from a web interface.

- [Official site](https://olivetin.app/)
- [Source repository](https://github.com/OliveTin/OliveTin)
- [Documentation](https://docs.olivetin.app/)
- [Image repo](https://hub.docker.com/r/jamesread/olivetin)
- ~~Other sites~~

## The setup

## Prerequisites

## Usage

### Ansible inventory setup

Variables that are shared by several Apps are not listed here, but in the more generic README files higher up in the folder structure, that cover all Apps or a whole group of Apps. Only the variables specific to this App are listed below.

1. Add the following variables to the inventory, usually where the Level column says: `all` into `group_vars/all`, a group's name into that group's `group_vars` file, `host` into the host's own entry. Any of them can be set at another level where needed:

    |Name|Level|Mandatory/Optional|Details|
    |----|-----|------------------|-------|
    |port_olivetin|all|M|The host port of the OliveTin web UI|

### Deploy the app

1. Install with the provided script

    ```bash
    ./common-ansible-run-playbook.sh --playbook automation/olivetin/deploy-olivetin.yaml --no-check
    ```

### Post deployment

## Metrics, Alerts, Notifications

## Commands

## Notable comments

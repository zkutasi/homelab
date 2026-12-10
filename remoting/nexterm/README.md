# Nexterm

The open source server management software for SSH, VNC & RDP

- [Official site](https://nexterm.dev/)
- [Source repository](https://github.com/gnmyt/Nexterm)
- [Documentation](https://docs.nexterm.dev/)
- [Image repo](https://hub.docker.com/r/germannewsmaker/nexterm)
- ~~Other sites~~

## The setup

## Prerequisites

## Usage

### Ansible inventory setup

Variables that are shared by several Apps are not listed here, but in the more generic README files higher up in the folder structure, that cover all Apps or a whole group of Apps. Only the variables specific to this App are listed below.

1. Add the following variables to the inventory, usually where the Level column says: `all` into `group_vars/all`, a group's name into that group's `group_vars` file, `host` into the host's own entry. Any of them can be set at another level where needed:

    |Name|Level|Mandatory/Optional|Details|
    |----|-----|------------------|-------|
    |nexterm.encryption_key|all|M|The key encrypting the stored credentials, 64 hex characters, from `openssl rand -hex 32`|

### Deploy the app

1. Install with the provided script

    ```bash
    ./common-ansible-run-playbook.sh --playbook remoting/nexterm/deploy-nexterm.yaml --no-check
    ```

### Post deployment

## Metrics, Alerts, Notifications

## Commands

## Notable comments

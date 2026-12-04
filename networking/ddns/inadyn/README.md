# Inadyn

In-a-Dyn is a dynamic DNS client with multiple SSL/TLS library support

- ~~Official site~~
- [Source repository](https://github.com/troglobit/inadyn)
- ~~Documentation~~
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

### Deploy the app

1. Install with the provided script

    ```bash
    ./common-ansible-run-playbook.sh --playbook networking/ddns/inadyn/deploy-inadyn.yaml --no-check
    ```

### Post deployment

## Metrics, Alerts, Notifications

## Commands

## Notable comments

- No healthcheck: inadyn has no endpoint or status command, and it is the container's main process, so a crash stops the container and the restart policy brings it back. Its cache only changes when the IP does, so it can't tell how fresh the last update is.

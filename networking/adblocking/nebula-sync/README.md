# Nebula-sync

Synchronize configuration of multiple Pi-hole v6.x instances.

- ~~Official site~~
- [Source repository](https://github.com/lovelaze/nebula-sync)
- ~~Documentation~~
- [Image repo](https://github.com/lovelaze/nebula-sync/pkgs/container/nebula-sync)
- ~~Other sites~~

## The setup

## Prerequisites

## Usage

### Ansible inventory setup

Variables that are shared by several Apps are not listed here, but in the more generic README files higher up in the folder structure, that cover all Apps or a whole group of Apps. Only the variables specific to this App are listed below.

1. Add the following variables to the inventory, usually where the Level column says: `all` into `group_vars/all`, a group's name into that group's `group_vars` file, `host` into the host's own entry. Any of them can be set at another level where needed:

    |Name|Level|Mandatory/Optional|Details|
    |----|-----|------------------|-------|
    |pihole_secondary_address|all|M|The full URL to the Secondary Pi-hole instance in order to call its API|

### Deploy the app

1. Install with the provided script

    ```bash
    ./common-ansible-run-playbook.sh --playbook networking/adblocking/nebula-sync/deploy-nebula-sync.yaml --no-check
    ```

### Post deployment

## Metrics, Alerts, Notifications

## Commands

## Notable comments

- `nebula-sync` has no healthcheck in its compose file, as its image defines one

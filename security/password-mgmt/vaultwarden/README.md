# VaultWarden

Unofficial Bitwarden compatible server written in Rust, formerly known as bitwarden_rs

- ~~Official site~~
- [Source repository](https://github.com/dani-garcia/vaultwarden)
- ~~Documentation~~
- [Image repo](https://hub.docker.com/r/vaultwarden/server)
- ~~Other sites~~

## The setup

## Prerequisites

1. A reverse proxy with HTTPS and a domain to serve for VaultWarden

## Usage

### Ansible inventory setup

Variables that are shared by several Apps are not listed here, but in the more generic README files higher up in the folder structure, that cover all Apps or a whole group of Apps. Only the variables specific to this App are listed below.

1. Add the following variables to the inventory, usually where the Level column says: `all` into `group_vars/all`, a group's name into that group's `group_vars` file, `host` into the host's own entry. Any of them can be set at another level where needed:

    |Name|Level|Mandatory/Optional|Details|
    |----|-----|------------------|-------|
    |vaultwarden.port|all|M|The host port of the Vaultwarden web UI|

### Deploy the app

1. Install with the provided script

    ```bash
    ./common-ansible-run-playbook.sh --playbook security/password-mgmt/vaultwarden/deploy-vaultwarden.yaml --no-check
    ```

### Post deployment

## Metrics, Alerts, Notifications

## Commands

## Notable comments

- `vaultwarden` has no healthcheck in its compose file, as its image defines one

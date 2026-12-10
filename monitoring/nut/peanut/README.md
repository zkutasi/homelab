# PeaNUT

A tiny dashboard for Network UPS Tools

- ~~Official site~~
- [Source repository](https://github.com/Brandawg93/PeaNUT)
- ~~Documentation~~
- [Image repo](https://hub.docker.com/r/brandawg93/peanut)
- ~~Other sites~~

## The setup

## Prerequisites

## Usage

### Ansible inventory setup

Variables that are shared by several Apps are not listed here, but in the more generic README files higher up in the folder structure, that cover all Apps or a whole group of Apps. Only the variables specific to this App are listed below.

1. Add the following variables to the inventory, usually where the Level column says: `all` into `group_vars/all`, a group's name into that group's `group_vars` file, `host` into the host's own entry. Any of them can be set at another level where needed:

    |Name|Level|Mandatory/Optional|Details|
    |----|-----|------------------|-------|
    |peanut.port|all|M|The host port of the PeaNUT web UI|

### Deploy the app

1. Install with the provided script

    ```bash
    ./common-ansible-run-playbook.sh --playbook monitoring/nut/peanut/deploy-peanut.yaml --no-check
    ```

### Post deployment

## Metrics, Alerts, Notifications

## Commands

## Notable comments

- I have chosen `network_mode=host`, because otherwise I would need to give a very specific IP address to the Synology NUT Server as allowed remote hosts.
- The NUT connection (host, port, monitoring user) is written into `config/settings.yml` from the inventory at deploy, and `AUTH_DISABLED` turns off PeaNUT's login, so no setup wizard is shown
- `peanut` has no healthcheck in its compose file, as its image defines one

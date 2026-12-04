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
    |peanut_api_password|all|M|A password to protect the PeaNUT API with|
    |port_peanut|all|M|The host port of the PeaNUT web UI|

### Deploy the app

1. Install with the provided script

    ```bash
    ./common-ansible-run-playbook.sh --playbook monitoring/nut/peanut/deploy-peanut.yaml --no-check
    ```

### Post deployment

1. Go to the Web UI and complete the Setup with the Wizard.

## Metrics, Alerts, Notifications

## Commands

## Notable comments

- I have chosen `network_mode=host`, because otherwise I would need to give a very specific IP address to the Synology NUT Server as allowed remote hosts.
- `peanut` has no healthcheck in its compose file, as its image defines one

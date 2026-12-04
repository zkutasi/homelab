# Flood

A modern web UI for various torrent clients with a Node.js backend and React frontend.

- [Official site](https://flood.js.org/)
- [Source repository](https://github.com/jesec/flood)
- [Documentation](https://github.com/jesec/flood/wiki)
- [Image repo](https://hub.docker.com/r/jesec/flood)
- ~~Other sites~~

## The setup

## Prerequisites

## Usage

### Ansible inventory setup

Variables that are shared by several Apps are not listed here, but in the more generic README files higher up in the folder structure, that cover all Apps or a whole group of Apps. Only the variables specific to this App are listed below.

1. Add the following variables to the inventory, usually where the Level column says: `all` into `group_vars/all`, a group's name into that group's `group_vars` file, `host` into the host's own entry. Any of them can be set at another level where needed:

    |Name|Level|Mandatory/Optional|Details|
    |----|-----|------------------|-------|
    |port_flood|all|M|The host port of the Flood web UI|

### Deploy the app

1. Install with the provided script

    ```bash
    ./common-ansible-run-playbook.sh --playbook torrenting/flood/deploy-flood.yaml --no-check
    ```

### Post deployment

## Metrics, Alerts, Notifications

## Commands

## Notable comments

- Compared to the official QBittorrent UI, it is extremely limited: no Categories, or Tags I like to use.
- For handling multiple UIs, one needs to log in as multiple users.

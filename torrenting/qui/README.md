# Qui

A fast, single-binary qBittorrent web UI: manage multiple instances, automate torrent workflows, and cross-seed across trackers.

- [Official site](https://getqui.com/)
- [Source repository](https://github.com/autobrr/qui)
- [Documentation](https://getqui.com/docs/intro/)
- [Image repo](https://github.com/autobrr/qui/pkgs/container/qui)
- ~~Other sites~~

## The setup

## Prerequisites

## Usage

### Ansible inventory setup

Variables that are shared by several Apps are not listed here, but in the more generic README files higher up in the folder structure, that cover all Apps or a whole group of Apps. Only the variables specific to this App are listed below.

1. Add the following variables to the inventory, usually where the Level column says: `all` into `group_vars/all`, a group's name into that group's `group_vars` file, `host` into the host's own entry. Any of them can be set at another level where needed:

    |Name|Level|Mandatory/Optional|Details|
    |----|-----|------------------|-------|
    |qui.port|all|M|The host port of the qui web UI|
    |qui.hostname|all|M|The host name the app is reached on through the reverse proxy; the only one qui accepts requests for besides localhost (`QUI__ALLOWED_HOSTS`)|

### Deploy the app

1. Install with the provided script

    ```bash
    ./common-ansible-run-playbook.sh --playbook torrenting/qui/deploy-qui.yaml --no-check
    ```

### Post deployment

## Metrics, Alerts, Notifications

## Commands

## Notable comments

- `qui` has no healthcheck in its compose file, as its image defines one

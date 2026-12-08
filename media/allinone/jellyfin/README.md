# Jellyfin

The Free Software Media System - Server Backend & API

- [Official site](https://jellyfin.org/)
- [Source repository](https://github.com/jellyfin/jellyfin)
- [Documentation](https://jellyfin.org/docs/)
- [Image repo](https://hub.docker.com/r/jellyfin/jellyfin)
- ~~Other sites~~

## The setup

## Prerequisites

## Usage

### Ansible inventory setup

Variables that are shared by several Apps are not listed here, but in the more generic README files higher up in the folder structure, that cover all Apps or a whole group of Apps. Only the variables specific to this App are listed below.

1. Add the following variables to the inventory, usually where the Level column says: `all` into `group_vars/all`, a group's name into that group's `group_vars` file, `host` into the host's own entry. Any of them can be set at another level where needed:

    |Name|Level|Mandatory/Optional|Details|
    |----|-----|------------------|-------|
    |port_jellyfin_http|all|M|The host port of the Jellyfin web UI over HTTP|
    |jellyfin_ignores|host|O|A list of `.ignore` files to place on the host holding the media files|
    |jellyfin_ignores.destination||M|The media folder to put the `.ignore` file into|
    |jellyfin_ignores.content||M|The content of the `.ignore` file (the patterns to ignore)|
    |jellyfin_admin_username|all|O|Jellyfin's admin user (made on its first-run wizard). With it and its password, the deploys of Jellyfin's consumers (Homepage, Autopulse) create or reuse their API key, named after the consumer, through Jellyfin's API|
    |jellyfin_admin_password|all|O|The password of Jellyfin's admin user. If not set, the consumers leave Jellyfin out|

### Deploy the app

1. Install with the provided script

    ```bash
    ./common-ansible-run-playbook.sh --playbook media/allinone/jellyfin/deploy-jellyfin.yaml --no-check
    ```

### Post deployment

1. Configure ignored files

    ```bash
    ./common-ansible-run-playbook.sh --playbook media/allinone/jellyfin/configure-ignore.yaml --no-check
    ```

## Metrics, Alerts, Notifications

## Commands

## Notable comments

- Its consumers (Homepage's configure playbook, Autopulse's deploy) create or reuse their own API key, named after the consumer (`Homepage`, `Autopulse`; matched case-insensitively), through Jellyfin's API with `jellyfin_admin_username` and `jellyfin_admin_password` (`api-key-jellyfin.yaml`, imported by them). They reach Jellyfin directly on the first `mediaserver` host. Keys made on the UI under another name stay, unused.

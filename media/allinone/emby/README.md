# Emby

Bringing all of your home videos, music, and photos together into one place has never been easier. Your personal Emby Server automatically converts and streams your media on-the-fly to play on any device.

- [Official site](https://emby.media/)
- ~~Source repository~~
- ~~Documentation~~
- [Image repo](https://hub.docker.com/r/emby/embyserver)
- ~~Other sites~~

## The setup

## Prerequisites

## Usage

### Ansible inventory setup

Variables that are shared by several Apps are not listed here, but in the more generic README files higher up in the folder structure, that cover all Apps or a whole group of Apps. Only the variables specific to this App are listed below.

1. Add the following variables to the inventory, usually where the Level column says: `all` into `group_vars/all`, a group's name into that group's `group_vars` file, `host` into the host's own entry. Any of them can be set at another level where needed:

    |Name|Level|Mandatory/Optional|Details|
    |----|-----|------------------|-------|
    |emby.port_http|all|M|The host port of the Emby web UI over HTTP|
    |emby.port_https|all|M|The host port of the Emby web UI over HTTPS|
    |emby.embyignores|host|O|A list of `.embyignore` files to place on the host holding the media files|
    |emby.embyignores.destination||M|The media folder to put the `.embyignore` file into|
    |emby.embyignores.content||M|The content of the `.embyignore` file (the patterns to ignore)|
    |emby.admin_username|all|O|Emby's admin user, created by `configure-emby.yaml` with the first-run wizard on a fresh install; if not set, the wizard is left to the web UI. With it, the deploys of Emby's consumers (Homepage, Autopulse) create or reuse their API key, named after the consumer, through Emby's API|
    |emby.admin_password|all|O|The password of Emby's admin user. Not set for a passwordless admin, which Emby lets log in from the local network|
    |emby.url|all|O|The URL the app is reached on through the reverse proxy, without a trailing slash; Autopulse updates it there|

### Deploy the app

1. Install with the provided script

    ```bash
    ./common-ansible-run-playbook.sh --playbook media/allinone/emby/deploy-emby.yaml --no-check
    ```

2. Create the admin user and complete the first-run wizard. It is skipped once the wizard is completed, or when `emby.admin_username` isn't set

    ```bash
    ./common-ansible-run-playbook.sh --playbook media/allinone/emby/configure-emby.yaml --no-check
    ```

### Post deployment

1. Configure ignored files

    ```bash
    ./common-ansible-run-playbook.sh --playbook media/allinone/emby/configure-embyignore.yaml --no-check
    ```

## Metrics, Alerts, Notifications

## Commands

## Notable comments

- Its consumers (Homepage's configure playbook, Autopulse's deploy) create or reuse their own API key, named after the consumer (`Homepage`, `Autopulse`; matched case-insensitively), through Emby's API with `emby.admin_username` and, unless the admin is passwordless, `emby.admin_password` (`api-key-emby.yaml`, imported by them). They reach Emby directly on the first `mediaserver` host. Keys made on the UI under another name stay, unused.

# Kodi

Kodi is an award-winning free and open source home theater/media center software and entertainment hub for digital media.

- [Official site](https://kodi.tv/)
- [Source repository](https://github.com/xbmc/xbmc)
- [Documentation](https://kodi.wiki/)
- ~~Image repo~~
- [Other sites](https://flathub.org/apps/tv.kodi.Kodi)

## The setup

Kodi runs natively on the HTPC, and is started automatically on login. The autostart waits for the Media Server containers (Emby, Plex, Jellyfin) and its API to be up first.

## Prerequisites

1. A desktop environment (GNOME) on the HTPC
2. The `kodi-wait-for-emby.sh` script deployed to the HTPC with `basics/scripts/setup-scripts.yaml`

## Usage

### Ansible inventory setup

Variables that are shared by several Apps are not listed here, but in the more generic README files higher up in the folder structure, that cover all Apps or a whole group of Apps. Only the variables specific to this App are listed below.

1. Add the following variables to the inventory, usually where the Level column says: `all` into `group_vars/all`, a group's name into that group's `group_vars` file, `host` into the host's own entry. Any of them can be set at another level where needed:

    |Name|Level|Mandatory/Optional|Details|
    |----|-----|------------------|-------|

### Deploy the app

1. Install with the provided script

    ```bash
    ./common-ansible-run-playbook.sh --playbook media/allinone/kodi/deploy-kodi.yaml --no-check
    ```

### Post deployment

## Metrics, Alerts, Notifications

## Commands

## Notable comments

# Autopulse

automated lightweight service that updates media servers like Plex and Jellyfin based on notifications from media organizers like Sonarr and Radarr

- [Official site](https://autopulse.dancodes.online/autopulse/)
- [Source repository](https://github.com/dan-online/autopulse)
- [Documentation](https://autopulse.dancodes.online/autopulse/)
- [Image repo](https://github.com/dan-online/autopulse/pkgs/container/autopulse)
- ~~Other sites~~

## The setup

## Prerequisites

## Usage

### Ansible inventory setup

Variables that are shared by several Apps are not listed here, but in the more generic README files higher up in the folder structure, that cover all Apps or a whole group of Apps. Only the variables specific to this App are listed below.

1. Add the following variables to the inventory, usually where the Level column says: `all` into `group_vars/all`, a group's name into that group's `group_vars` file, `host` into the host's own entry. Any of them can be set at another level where needed:

    |Name|Level|Mandatory/Optional|Details|
    |----|-----|------------------|-------|
    |autopulse.password|all|M|The password of the Autopulse login, for the API and the Admin UI, 48 letters and digits (the torrent script passes it to `curl -u` unquoted), e.g. from the generator in the root README's secrets section|
    |autopulse.username|all|M|The username of the Autopulse login, for the API and the Admin UI|
    |emby.admin_username|all|O|Emby's admin user, created by `configure-emby.yaml` with the first-run wizard on a fresh install; if not set, the wizard is left to the web UI. With it, the deploys of Emby's consumers (Homepage, Autopulse) create or reuse their API key, named after the consumer, through Emby's API. If not set, Emby is not updated; with it, the deploy creates or reuses Emby's `Autopulse` API key|
    |emby.admin_password|all|O|The password of Emby's admin user. Not set for a passwordless admin, which Emby lets log in from the local network. Not set for a passwordless admin|
    |jellyfin.admin_username|all|O|Jellyfin's admin user, created by `configure-jellyfin.yaml` with the first-run wizard on a fresh install. With it and its password, the deploys of Jellyfin's consumers (Homepage, Autopulse) create or reuse their API key, named after the consumer, through Jellyfin's API. With it, the deploy creates or reuses Jellyfin's `Autopulse` API key|
    |jellyfin.admin_password|all|O|The password of Jellyfin's admin user. If not set, the first-run wizard is left to the web UI and the consumers leave Jellyfin out. If not set, Jellyfin is not updated|
    |plex.token|all|O|The Plex authentication token (X-Plex-Token) of the server. If not set, Plex is not updated|
    |autopulse.port|all|M|The host port of the Autopulse API|
    |autopulse.url|all|M|The URL the app is reached on through the reverse proxy, without a trailing slash|
    |plex.url|all|O|The URL the app is reached on through the reverse proxy, without a trailing slash; Autopulse updates it there. Needed together with `plex.token`|
    |emby.url|all|O|The URL the app is reached on through the reverse proxy, without a trailing slash; Autopulse updates it there. Needed together with `emby.admin_username`|
    |jellyfin.url|all|O|The URL the app is reached on through the reverse proxy, without a trailing slash; Autopulse updates it there. Needed together with `jellyfin.admin_password`|

### Deploy the app

1. Install with the provided script

    ```bash
    ./common-ansible-run-playbook.sh --playbook media/autopulse/deploy-autopulse.yaml --no-check
    ```

### Post deployment

## Metrics, Alerts, Notifications

## Commands

## Notable comments

- The API and the Admin UI share one login, set from `autopulse.username` and `autopulse.password` in the config file's `auth` section on every start
- If one uses a read-only `MergerFS` pool, there is a slight problem: while the download happens on the mapped filesystems, there will be no inotify events generated on the mergerFS filesystem. A simple touch on the mergerFS side triggers the watcher if it watches the `mergerFS` paths. So in theory, the torrent completion script shall touch the mergerFS path... however that one shall not even be mapped into the torrent client.
- Another issue is that currently the timestamp of the file is not checked... so if the file is present, then the trigger immediately is fired. Would be better to wait a bit for the download client to finish writing the file. But anyway this is problematic, as if the download gets stuck, and the age parameter threshold is reached, it still would update the targets. A better approach is to trigger a manual update via the torrent-completion script.
- `autopulse` has no healthcheck in its compose file, as its image defines one

# Plex

Don’t just store your movies and music—experience it like never before. Plex personal media server magically scans and organizes your files, sorting your media intuitively and beautifully.

- [Official site](https://www.plex.tv/personal-media-server/)
- ~~Source repository~~
- ~~Documentation~~
- [Image repo](https://hub.docker.com/r/plexinc/pms-docker)
- ~~Other sites~~

Tautulli - The best web application to monitor, view analytics, and receive notifications about your Plex Media Server.

- [Official site](https://tautulli.com/)
- [Source repository](https://github.com/Tautulli/Tautulli)
- [Documentation](https://github.com/Tautulli/Tautulli/wiki)
- [Image repo](https://hub.docker.com/r/tautulli/tautulli)
- ~~Other sites~~

## The setup

## Prerequisites

## Usage

### Ansible inventory setup

Variables that are shared by several Apps are not listed here, but in the more generic README files higher up in the folder structure, that cover all Apps or a whole group of Apps. Only the variables specific to this App are listed below.

1. Add the following variables to the inventory, usually where the Level column says: `all` into `group_vars/all`, a group's name into that group's `group_vars` file, `host` into the host's own entry. Any of them can be set at another level where needed:

    |Name|Level|Mandatory/Optional|Details|
    |----|-----|------------------|-------|
    |plex.token|all|O|The Plex authentication token (X-Plex-Token) of the server|
    |plex.port_http|all|O|The port of the Plex web UI (32400 by default)|
    |tautulli.port|all|M|The host port of the Tautulli web UI|
    |plex.plexignores|host|O|A list of `.plexignore` files to place on the host holding the media files|
    |plex.plexignores.destination||M|The media folder to put the `.plexignore` file into|
    |plex.plexignores.content||M|The content of the `.plexignore` file (the patterns to ignore)|
    |plex.url|all|O|The URL the app is reached on through the reverse proxy, without a trailing slash; Autopulse updates it there|

### Deploy the app

1. Install with the provided script

    ```bash
    ./common-ansible-run-playbook.sh --playbook media/allinone/plex/deploy-plex.yaml --no-check
    ```

### Post deployment

1. Configure ignored files

    ```bash
    ./common-ansible-run-playbook.sh --playbook media/allinone/plex/configure-plexignore.yaml --no-check
    ```

2. Block plex.direct to enable localplay properly

    ```bash
    ./common-ansible-run-playbook.sh --playbook media/allinone/plex/configure-unbound-allow-localplay.yaml --no-check
    ```

## Metrics, Alerts, Notifications

## Commands

## Notable comments

- Without a Plex Pass, the client has to be on the same Subnet as the Server. This makes docker bridge networking problematic as usually the host's Subnet is totally different than the docker bridges. Plex can set up ranges for local playback ONLY with a Plex Pass, so this totally does not work. The easiest solution is to set host-mode for the network.
- Plex behind Pi-hole & Unbound was problematic if accessed through the local DNS record, as it identified the access as Remote. A simple solution is to block plex.direct from resolving, making it 0.0.0.0, and then everything shall work as expected.

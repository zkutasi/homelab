# Homepage

A highly customizable homepage (or startpage / application dashboard) with Docker and service API integrations.

- [Official site](https://gethomepage.dev/)
- [Source repository](https://github.com/gethomepage/homepage)
- [Documentation](https://gethomepage.dev/configs/)
- [Image repo](https://github.com/gethomepage/homepage/pkgs/container/homepage)
- ~~Other sites~~

## The setup

## Prerequisites

## Usage

### Ansible inventory setup

Variables that are shared by several Apps are not listed here, but in the more generic README files higher up in the folder structure, that cover all Apps or a whole group of Apps. Only the variables specific to this App are listed below.

1. Add the following variables to the inventory, usually where the Level column says: `all` into `group_vars/all`, a group's name into that group's `group_vars` file, `host` into the host's own entry. Any of them can be set at another level where needed:

    |Name|Level|Mandatory/Optional|Details|
    |----|-----|------------------|-------|
    |homepage.allowed_hosts|all|M|Comma-separated list of the host[:port] values Homepage is opened on in the browser (e.g. `192.168.1.10:3000,dashboard.example.home`)|
    |grimmory.password|all|O|The password of that Grimmory user. If not set, the widget is not shown|
    |grimmory.username|all|O|A Grimmory web UI username for the dashboard widget. If not set, the widget is not shown|
    |immich.api_key|all|O|API key for external apps to access Immich. If not set, the widget is not shown|
    |kopia.server_password|all|O|The above user's password. If not set, the widget is not shown|
    |kopia.server_username|all|O|The Kopia central server username, also acts as the control-server username. If not set, the widget is not shown|
    |netalertx.api_token|all|O|API token for the API and its metrics, set into NetAlertX on every start. 40 random letters and digits, e.g. from the generator in the root README's secrets section. If not set, the widget is not shown|
    |omv.password|all|O|The password of an OMV web UI user, for API access. If not set, the widget is not shown|
    |omv.username|all|O|The username of an OMV web UI user, for API access. If not set, the widget is not shown|
    |pihole.apikey|all|O|The API key (app password) of the Primary Pi-hole instance, generated on its web UI. If not set, the widget is not shown|
    |plex.token|all|O|The Plex authentication token (X-Plex-Token) of the server. If not set, the widget is not shown|
    |speedtest_tracker.api_key|all|O|An API token generated on the Speedtest Tracker UI. If not set, the widget is not shown|
    |urbackup.password|all|O|The password of that UrBackup Server user. If not set, the widget is not shown|
    |urbackup.username|all|O|A UrBackup Server web UI username. If not set, the widget is not shown|
    |homepage.port|all|M|The host port of the Homepage web UI|
    |pihole.port_webui_https|all|O|The host port of the Pi-hole web UI over HTTPS. Needed together with `pihole.apikey`|
    |qbittorrent.password|all|O|The qBittorrent WebUI password. If not set, the widget is not shown|
    |qbittorrent.username|all|O|The qBittorrent WebUI username. If not set, the widget is not shown|
    |ups|host|O|If the host has a UPS attached, create this mapping. Its `name` is the UPS the PeaNUT widget shows (`ups` if not set, as on a Synology DSM NUT server)|
    |ups.name||M|The name of the UPS to identify|
    |ups.driver||M|The USB driver to use. Use nut-scanner to discover the value required.|
    |ups.vendorid||M|The UPS Vendor ID. Use nut-scanner to discover the value required.|
    |ups.productid||M|The UPS Product ID. Use nut-scanner to discover the value required.|
    |ups.desc||M|The UPS description|
    |emby.admin_username|all|O|Emby's admin user, created by `configure-emby.yaml` with the first-run wizard on a fresh install; if not set, the wizard is left to the web UI. With it, the deploys of Emby's consumers (Homepage, Autopulse) create or reuse their API key, named after the consumer, through Emby's API. If not set, the Emby widget is not shown; with it, the configure playbook creates or reuses Emby's `Homepage` API key for the widget|
    |emby.admin_password|all|O|The password of Emby's admin user. Not set for a passwordless admin, which Emby lets log in from the local network. Not set for a passwordless admin|
    |jellyfin.admin_username|all|O|Jellyfin's admin user, created by `configure-jellyfin.yaml` with the first-run wizard on a fresh install. With it and its password, the deploys of Jellyfin's consumers (Homepage, Autopulse) create or reuse their API key, named after the consumer, through Jellyfin's API. With it, the configure playbook creates or reuses Jellyfin's `Homepage` API key for the widget|
    |jellyfin.admin_password|all|O|The password of Jellyfin's admin user. If not set, the first-run wizard is left to the web UI and the consumers leave Jellyfin out. If not set, the Jellyfin widget is not shown|

### Deploy the app

1. Install with the provided script

    ```bash
    ./common-ansible-run-playbook.sh --playbook dashboard/app/homepage/deploy-homepage.yaml --no-check
    ```

### Post deployment

1. Generate the dashboard configuration, including an entry for every service exposed through the Kubernetes ingress. Re-run it whenever services are added or removed.

    ```bash
    ./common-ansible-run-playbook.sh --playbook dashboard/app/homepage/configure-homepage.yaml --no-check
    ```

## Metrics, Alerts, Notifications

## Commands

## Notable comments

- `homepage` has no healthcheck in its compose file, as its image defines one

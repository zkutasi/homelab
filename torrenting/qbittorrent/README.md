# QBitTorrent

qBittorrent is a BitTorrent client programmed in C++ / Qt that uses libtorrent (sometimes called libtorrent-rasterbar) by Arvid Norberg.

- [Official site](https://www.qbittorrent.org/)
- [Source repository](https://github.com/qbittorrent/qBittorrent)
- ~~Documentation~~
- ~~Image repo~~
- ~~Other sites~~

## The setup

Multiple clients (in docker) run on multiple hosts independently.

## Prerequisites

## Usage

### Ansible inventory setup

Variables that are shared by several Apps are not listed here, but in the more generic README files higher up in the folder structure, that cover all Apps or a whole group of Apps. Only the variables specific to this App are listed below.

1. Add the following variables to the inventory, usually where the Level column says: `all` into `group_vars/all`, a group's name into that group's `group_vars` file, `host` into the host's own entry. Any of them can be set at another level where needed:

    |Name|Level|Mandatory/Optional|Details|
    |----|-----|------------------|-------|
    |qbittorrent_username|all|M|The qBittorrent WebUI username|
    |qbittorrent_password|all|M|The qBittorrent WebUI password|
    |port_qbittorrent|all|M|The host port of the qBittorrent web UI and API|
    |qbittorrent_extra_mounts|host|O|A list of extra folders to mount into the container, to transfer data from/to|
    |qbittorrent_extra_mounts.from||M|The folder on the host|
    |qbittorrent_extra_mounts.to||M|Where the folder appears inside the container|
    |docker_ipv6_ipam_subnet_qbittorrent_nox|host|O|An IPv6 subnet ending in `::` for the qBittorrent docker network (e.g. `fd00:13::/64`), its gateway will be the `::1` address. If not set, the network is IPv4 only|

### Deploy the app

1. Install with the provided script

    ```bash
    ./common-ansible-run-playbook.sh --playbook torrenting/qbittorrent/deploy-qbittorrent.yaml --no-check
    ```

### Post deployment

1. Configure with the provided script

    ```bash
    ./common-ansible-run-playbook.sh --playbook torrenting/qbittorrent/configure-qbittorrent.yaml --no-check
    ```

This does the following:

- Sets a completion-script that runs every time a torrent Completes.
- Turns on "Bypass authentication for clients on localhost", so the container's healthcheck can call the API: it stays unhealthy until this has run. Only requests from inside the container skip the login; other containers and the published port still log in.

## Metrics, Alerts, Notifications

## Commands

## Notable comments

There are various other cool projects to help manage things in a different way:

- [VueTorrent](https://github.com/VueTorrent/VueTorrent) - Built around Vue.JS. Has to be set as an alternative UI in QBitTorrent itself
- [QbitWebUI](https://github.com/Maciejonos/qbitwebui) - Similar to Qui, but less feature-rich. Also communicates via the QbitTorrent REST API, but currently with only one instance.
- [QbitController](https://github.com/Bartuzen/qBitController) - An Android App to control the torrent client.
- [Qbit Manage](https://github.com/StuffAnThings/qbit_manage) - A python tool to interact with the QbitTorrent API and do categorization, tagging and various other tedious things. Pretty opinionated.

### Prometheus exporters

- [qbittorrent-exporter by martabal](https://github.com/martabal/qbittorrent-exporter)
- [prometheus-qbittorrent-exporter by Esteban Sanchez](https://github.com/esanchezm/prometheus-qbittorrent-exporter)

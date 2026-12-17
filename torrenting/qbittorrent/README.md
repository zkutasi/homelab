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
    |qbittorrent.username|all|M|The qBittorrent WebUI username|
    |qbittorrent.password|all|M|The qBittorrent WebUI password|
    |qbittorrent.port|all|M|The host port of the qBittorrent web UI and API|
    |qbittorrent.extra_mounts|host|O|A list of extra folders to mount into the container, to transfer data from/to|
    |qbittorrent.extra_mounts.from||M|The folder on the host|
    |qbittorrent.extra_mounts.to||M|Where the folder appears inside the container|
    |qbittorrent.docker_ipv6_ipam_subnet|host|O|An IPv6 subnet ending in `::` for the qBittorrent docker network (e.g. `fd00:13::/64`), its gateway will be the `::1` address. If not set, the network is IPv4 only|
    |qbittorrent.max_active_torrents|host|O|How many torrents may be active, and so announce to their trackers, at a time; the rest wait in the queue. Default is 500|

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
- Limits the tracker announces: only `qbittorrent.max_active_torrents` torrents are active and announce, the others wait in the queue; slow (stalled) torrents count towards the limit, at most 50 announces run at the same time, and the stopped announce at shutdown is skipped.
- Turns on "Bypass authentication for clients on localhost", so the container's healthcheck can call the API: it stays unhealthy until this has run. Only requests from inside the container skip the login; other containers and the published port still log in.

## Metrics, Alerts, Notifications

## Commands

## Notable comments

- Every tracker announce is a new connection, and the uplink's carrier-grade NAT keeps a session for each for minutes: with thousands of seeding torrents announcing, the carrier ran out of sessions and rejected new IPv4 connections for the whole LAN. Hence the active-torrent limit, with `dont_count_slow_torrents` off (otherwise idle seeds bypass it), `max_concurrent_http_announces` 50 (libtorrent's default) and `stop_tracker_timeout` 0 (no burst of stopped announces at shutdown). A queued torrent doesn't announce, so the tracker doesn't list it and its leechers can't connect; qBittorrent only learns about them from scrapes, at most one queued torrent every 5 minutes, and then swaps the torrents that need seeding most into the active set.

There are various other cool projects to help manage things in a different way:

- [VueTorrent](https://github.com/VueTorrent/VueTorrent) - Built around Vue.JS. Has to be set as an alternative UI in QBitTorrent itself
- [QbitWebUI](https://github.com/Maciejonos/qbitwebui) - Similar to Qui, but less feature-rich. Also communicates via the QbitTorrent REST API, but currently with only one instance.
- [QbitController](https://github.com/Bartuzen/qBitController) - An Android App to control the torrent client.
- [Qbit Manage](https://github.com/StuffAnThings/qbit_manage) - A python tool to interact with the QbitTorrent API and do categorization, tagging and various other tedious things. Pretty opinionated.

### Prometheus exporters

- [qbittorrent-exporter by martabal](https://github.com/martabal/qbittorrent-exporter)
- [prometheus-qbittorrent-exporter by Esteban Sanchez](https://github.com/esanchezm/prometheus-qbittorrent-exporter)

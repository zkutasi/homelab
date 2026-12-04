# Textfile collectors

Scripts that write metrics into node-exporter's textfile directory, run by cron on the hosts, for what no running exporter can see: the host's package, disk, service and container state. Their metrics arrive with node-exporter's own, so they need no scrape configuration.

## Requirements

- Free and Open source, preferably 0$ cost

## Contenders

- [Docker-containers-exporter](docker-containers-exporter/README.md) - Docker containers that aren't running
- [lvm-prom-collector](https://github.com/prometheus-community/node-exporter-textfile-collector-scripts) - LVM thin pool usage
- [Pkg-exporter](https://github.com/margau/pkg-exporter) - Pending APT package updates
- [SnapRAID-exporter](https://www.snapraid.it/) - SnapRAID scrub, sync and error state
- [Systemd-units-exporter](systemd-units-exporter/README.md) - Failed systemd services and service restarts
- [WAN-flows-exporter](wan-flows-exporter/README.md) - IPv4 connections towards public addresses

## Usage

### Ansible inventory setup

Variables that are shared more widely than this group of Apps are not listed here, but in the more generic README files higher up in the folder structure. Only the variables shared by the Apps of this group are listed below.

1. Add the following variables to the inventory, usually where the Level column says: `all` into `group_vars/all`, a group's name into that group's `group_vars` file, `host` into the host's own entry. Any of them can be set at another level where needed:

    |Name|Level|Mandatory/Optional|Details|
    |----|-----|------------------|-------|

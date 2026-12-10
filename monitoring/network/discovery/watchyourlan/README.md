# WatchYourLAN

Lightweight network IP scanner written in Go. With notifications, history, export to Grafana

- ~~Official site~~
- [Source repository](https://github.com/aceberg/WatchYourLAN)
- ~~Documentation~~
- [Image repo](https://hub.docker.com/r/aceberg/watchyourlan)
- ~~Other sites~~

## The setup

## Prerequisites

## Usage

### Ansible inventory setup

Variables that are shared by several Apps are not listed here, but in the more generic README files higher up in the folder structure, that cover all Apps or a whole group of Apps. Only the variables specific to this App are listed below.

1. Add the following variables to the inventory, usually where the Level column says: `all` into `group_vars/all`, a group's name into that group's `group_vars` file, `host` into the host's own entry. Any of them can be set at another level where needed:

    |Name|Level|Mandatory/Optional|Details|
    |----|-----|------------------|-------|
    |watchyourlan.port|all|M|The host port of the WatchYourLAN web UI|
    |watchyourlan.interface|host|M|The interface to listen on|

### Deploy the app

1. Install with the provided script

    ```bash
    ./common-ansible-run-playbook.sh --playbook monitoring/network/discovery/watchyourlan/deploy-watchyourlan.yaml --no-check
    ```

### Post deployment

## Metrics, Alerts, Notifications

## Commands

## Notable comments

- It runs as root, which the convention allows here:
  - the image has no non-root user and ignores `PUID`/`PGID` (still in 2.1.4, the latest);
  - its `arp-scan` needs raw sockets (`NET_RAW`) and has no file capability, and Docker only gives that capability to root.

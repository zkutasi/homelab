# SmokePing

SmokePing is a deluxe latency measurement tool. It can measure, store and display latency, latency distribution and packet loss. SmokePing uses RRDtool to maintain a longterm data-store and to draw pretty graphs, giving up to the minute information on the state of each network connection.

- [Official site](https://oss.oetiker.ch/smokeping/)
- ~~Source repository~~
- [Documentation](https://oss.oetiker.ch/smokeping/doc/index.en.html)
- [Image repo](https://hub.docker.com/r/linuxserver/smokeping)
- ~~Other sites~~

## The setup

## Prerequisites

## Usage

### Ansible inventory setup

Variables that are shared by several Apps are not listed here, but in the more generic README files higher up in the folder structure, that cover all Apps or a whole group of Apps. Only the variables specific to this App are listed below.

1. Add the following variables to the inventory, usually where the Level column says: `all` into `group_vars/all`, a group's name into that group's `group_vars` file, `host` into the host's own entry. Any of them can be set at another level where needed:

    |Name|Level|Mandatory/Optional|Details|
    |----|-----|------------------|-------|
    |smokeping.port|all|M|The host port of the SmokePing web UI|

### Deploy the app

1. Install with the provided script

    ```bash
    ./common-ansible-run-playbook.sh --playbook monitoring/network/testers/smokeping/deploy-smokeping.yaml --no-check
    ```

### Post deployment

## Metrics, Alerts, Notifications

## Commands

## Notable comments

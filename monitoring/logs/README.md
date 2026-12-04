# Log collection

Storing and querying the logs of the hosts and containers.

## Requirements

- Free and Open source, preferably 0$ cost

## Contenders

- [Loki](https://grafana.com/oss/loki/) - Log aggregation system inspired by Prometheus

## Usage

### Ansible inventory setup

Variables that are shared more widely than this group of Apps are not listed here, but in the more generic README files higher up in the folder structure. Only the variables shared by the Apps of this group are listed below.

1. Add the following variables to the inventory, usually where the Level column says: `all` into `group_vars/all`, a group's name into that group's `group_vars` file, `host` into the host's own entry. Any of them can be set at another level where needed:

    |Name|Level|Mandatory/Optional|Details|
    |----|-----|------------------|-------|

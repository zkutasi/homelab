# Crosswatch

Synchronize your data across media servers, media agents and trackers. Keep your movies and shows in sync, no matter where you watch.

- [Official site](https://wiki.crosswatch.app/)
- [Source repository](https://github.com/cenodude/CrossWatch)
- [Documentation](https://wiki.crosswatch.app/)
- [Image repo](https://hub.docker.com/r/cenodude/crosswatch)
- ~~Other sites~~

## The setup

## Prerequisites

## Usage

### Ansible inventory setup

Variables that are shared by several Apps are not listed here, but in the more generic README files higher up in the folder structure, that cover all Apps or a whole group of Apps. Only the variables specific to this App are listed below.

1. Add the following variables to the inventory, usually where the Level column says: `all` into `group_vars/all`, a group's name into that group's `group_vars` file, `host` into the host's own entry. Any of them can be set at another level where needed:

    |Name|Level|Mandatory/Optional|Details|
    |----|-----|------------------|-------|
    |port_crosswatch|all|M|The host port of the CrossWatch web UI|

### Deploy the app

```bash
./common-ansible-run-playbook.sh --playbook media/monitoring/crosswatch/deploy-crosswatch.yaml --no-check
```

### Post deployment

## Metrics, Alerts, Notifications

## Commands

## Notable comments

- `crosswatch` has no healthcheck in its compose file, as its image defines one

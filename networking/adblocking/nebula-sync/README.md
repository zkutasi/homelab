# Nebula-sync

Synchronize configuration of multiple Pi-hole v6.x instances.

- ~~Official site~~
- [Source repository](https://github.com/lovelaze/nebula-sync)
- ~~Documentation~~
- [Image repo](https://github.com/lovelaze/nebula-sync/pkgs/container/nebula-sync)
- ~~Other sites~~

## The setup

## Prerequisites

## Usage

### Ansible inventory setup

Variables that are shared by several Apps are not listed here, but in the more generic README files higher up in the folder structure, that cover all Apps or a whole group of Apps. Only the variables specific to this App are listed below.

1. Add the following variables to the inventory, usually where the Level column says: `all` into `group_vars/all`, a group's name into that group's `group_vars` file, `host` into the host's own entry. Any of them can be set at another level where needed:

    |Name|Level|Mandatory/Optional|Details|
    |----|-----|------------------|-------|
    |pihole_secondary_address|all|M|The full URL to the Secondary Pi-hole instance in order to call its API|
    |nebula_sync.cron|all|O|When the sync runs, as cron expressions|
    |nebula_sync.cron.on_change||O|The cron expression (5 fields) of the check that syncs only when the primary Pi-hole's records or lists changed. Default is every 5 minutes, `*/5 * * * *`|
    |nebula_sync.cron.nightly||O|The cron expression (5 fields) of the sync that runs even when nothing changed, so a rebuilt or drifted secondary catches up. Default is every night at 04:00, `0 4 * * *`|

### Deploy the app

1. Install with the provided script

    ```bash
    ./common-ansible-run-playbook.sh --playbook networking/adblocking/nebula-sync/deploy-nebula-sync.yaml --no-check
    ```

### Post deployment

## Metrics, Alerts, Notifications

## Commands

## Notable comments

- `nebula-sync` runs once and exits (`restart: "no"`, no `CRON`): every sync imports a Teleporter archive into the secondary Pi-hole, which restarts its FTL for a few seconds, so it runs only when there is something to copy
- It copies the local DNS records (`hosts`, `cnameRecords`), the domain lists and the blocklists with their groups, so the playbooks write all of these into the primary Pi-hole only; `RUN_GRAVITY` rebuilds gravity after each sync, so copied blocklists take effect
- Cron jobs in `/etc/cron.d/nebula-sync` start the sync:
  - on the `nebula_sync.cron.on_change` schedule, only when the primary's records or lists changed since the last successful sync
  - on the `nebula_sync.cron.nightly` schedule, unconditionally, so a rebuilt or drifted secondary catches up
- `nebula-sync` has no healthcheck in its compose file: a run takes seconds, and the image's own check asks nebula-sync's API, which only runs with a `CRON` schedule

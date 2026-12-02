# SnapRAID-exporter

A small script that writes SnapRAID's state as Prometheus metrics for node-exporter's textfile collector, so the parity can't go stale unnoticed.

- [Official site](https://www.snapraid.it/)
- ~~Source repository~~
- [Documentation](https://www.snapraid.it/manual)
- ~~Image repo~~
- ~~Other sites~~

## The setup

A cron job runs `config/static/snapraid-prom.sh` as root twice a day on the `openmediavault` hosts, away from the SnapRAID job of OpenMediaVault (`omv-snapraid-diff`), and writes `snapraid.prom` into node-exporter's textfile directory:

- From `snapraid status`: the time since the oldest, median and newest block was scrubbed or synced (in whole days, as seconds), the never scrubbed share, whether a sync is running, and the errors found
- The last sync: when SnapRAID's content files were last written
- The end of the last `omv-snapraid-diff` job, from its log (`/var/log/snapraid.log`)

## Prerequisites

1. The SnapRAID array and its scheduled `omv-snapraid-diff` job, set up in OpenMediaVault
2. Node-exporter with its textfile directory on the hosts

## Usage

### Ansible inventory setup

Variables that are shared by several Apps are not listed here, but in the more generic README files higher up in the folder structure, that cover all Apps or a whole group of Apps. Only the variables specific to this App are listed below.

1. Add the following variables into the `all` group_vars file:

    |Name|Mandatory/Optional|Details|
    |----|------------------|-------|

2. For each Ansible host, the following variables can be set

    |Name|Mandatory/Optional|Details|
    |----|------------------|-------|
    |node_exporter_textfiles_dir|M|The directory where node-exporter reads the textfiles from|

### Deploy the app

1. Install the script and its cron job with the provided script

    ```bash
    ./common-ansible-run-playbook.sh --playbook monitoring/metrics/prometheus-exporters/snapraid-exporter/deploy-snapraid-exporter.yaml --no-check
    ```

### Post deployment

## Metrics, Alerts, Notifications

1. Deploy the alert rules

    ```bash
    ./deploy-k8s.sh
    ```

    - `SnapRAIDErrors`: SnapRAID found errors in the array
    - `SnapRAIDScrubOld`: the oldest block wasn't scrubbed for more than 45 days
    - `SnapRAIDJobNotRunning`: the `omv-snapraid-diff` job didn't end for more than 5 days
    - `SnapRAIDStatusFailing`: `snapraid status` has been failing for a day

## Commands

## Notable comments

- `snapraid status` loads the whole content file (several GB of memory, about half a minute), so it only runs twice a day.
- When `snapraid status` fails, for example while the SnapRAID job holds its lock, the previous values stay and only `snapraid_status_success` turns 0.
- The days since the last scrub count synced blocks as scrubbed, as SnapRAID itself does.

# Systemd-units-exporter

A textfile collector script of this repository that reports each host's failed systemd services and the services' automatic restart counts, under the metric names of node-exporter's systemd collector, so that the systemd alert rules of kube-prometheus-stack work.

- ~~Official site~~
- ~~Source repository~~
- ~~Documentation~~
- ~~Image repo~~
- ~~Other sites~~

## The setup

A cron job runs the script as root every minute on every Linux host and on the Synologies, and writes `systemd-units.prom` into node-exporter's textfile directory, so the metrics arrive with node-exporter's own.

## Prerequisites

1. Node-exporter with its textfile directory on the hosts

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
    ./common-ansible-run-playbook.sh --playbook monitoring/metrics/prometheus-exporters/systemd-units-exporter/deploy-systemd-units-exporter.yaml --no-check
    ```

### Post deployment

## Metrics, Alerts, Notifications

1. The metrics need no Prometheus config of their own, and the alert rules come with kube-prometheus-stack:

    - `node_systemd_unit_state{name, state="failed", type="service"}`: one series per failed service, with the value 1
    - `node_systemd_service_restart_total{name}`: how often systemd restarted a service on its own, for the services restarted at least once
    - `NodeSystemdServiceFailed`: a service is in the failed state
    - `NodeSystemdServiceCrashlooping`: a service was restarted more than twice in 5 minutes

## Commands

## Notable comments

- Node-exporter's own systemd collector can't be used: in a container, Docker's and containerd's AppArmor profiles block its D-Bus connection to systemd, and lifting that would leave the container unconfined.
- Only the failed state is written, not all five states of every unit as the collector does, which keeps the series count small.
- The Synologies' systemd predates the restart count (`NRestarts`, systemd 235), so they report failed services only.
- The output goes to a temporary file that is renamed when complete, so node-exporter never reads a half-written file.

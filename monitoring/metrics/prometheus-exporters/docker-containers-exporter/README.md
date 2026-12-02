# Docker-containers-exporter

A textfile collector script of this repository that reports each Docker host's containers that aren't running, with their state, restart policy and exit code. Neither the Docker daemon's metrics (a count per state, without names) nor cAdvisor (stopped containers drop out) can tell a stopped service from a run-once container that finished.

- ~~Official site~~
- ~~Source repository~~
- ~~Documentation~~
- ~~Image repo~~
- ~~Other sites~~

## The setup

A cron job runs the script as root every minute on the Docker hosts and writes `docker-containers.prom` into node-exporter's textfile directory, so the metrics arrive with node-exporter's own.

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
    ./common-ansible-run-playbook.sh --playbook monitoring/metrics/prometheus-exporters/docker-containers-exporter/deploy-docker-containers-exporter.yaml --no-check
    ```

### Post deployment

## Metrics, Alerts, Notifications

1. Deploy the alert rules

    ```bash
    ./deploy-k8s.sh
    ```

    - `homelab_docker_container_not_running{name, state, restart_policy, exit_code}`: one series per container that isn't running, with the value 1
    - `DockerContainerNotRunning`: for 15 minutes, a container with a restart policy isn't running, or a run-once container (restart policy `no`) exited with an error

## Commands

- Which container an OOM kill hit, after `HostOOMKillDetected`: `increase(container_oom_events_total{host="<host>", name=~".+"}[1h]) > 0`

## Notable comments

- Run-once containers, like the media servers' mount checks, are told apart by their restart policy `no`: a clean exit of theirs is expected, any other stopped container is not.
- A container stopped on purpose alerts too; remove it, or undeploy its App, if it is no longer wanted.
- Container OOM kills get no rule of their own: `HostOOMKillDetected` counts the kills inside containers too, and a second rule would raise a second alert for the same kill.
- The output goes to a temporary file that is renamed when complete, so node-exporter never reads a half-written file.

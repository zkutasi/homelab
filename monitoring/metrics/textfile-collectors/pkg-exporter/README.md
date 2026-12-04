# Pkg-exporter

This project provides an textfile-based exporter for apt-repositories.

- ~~Official site~~
- [Source repository](https://github.com/margau/pkg-exporter)
- [Documentation](https://margau.net/posts/2021-06-26-prometheus-pkg-exporter/)
- ~~Image repo~~
- ~~Other sites~~

## The setup

The setup was based on [this blogpost](https://margau.net/posts/2021-06-26-prometheus-pkg-exporter/) about the solution.

## Prerequisites

1. Requires pipx 1.7.0+, so install a pipx managed pipx via `setup-python.yaml`

## Usage

### Ansible inventory setup

Variables that are shared by several Apps are not listed here, but in the more generic README files higher up in the folder structure, that cover all Apps or a whole group of Apps. Only the variables specific to this App are listed below.

1. Add the following variables to the inventory, usually where the Level column says: `all` into `group_vars/all`, a group's name into that group's `group_vars` file, `host` into the host's own entry. Any of them can be set at another level where needed:

    |Name|Level|Mandatory/Optional|Details|
    |----|-----|------------------|-------|

### Deploy the app

1. Configure with the provided script

    ```bash
    ./common-ansible-run-playbook.sh --playbook monitoring/metrics/textfile-collectors/pkg-exporter/configure-pkg-exporter.yaml --no-check
    ```

2. Install with the provided script

    ```bash
    ./common-ansible-run-playbook.sh --playbook monitoring/metrics/textfile-collectors/pkg-exporter/deploy-pkg-exporter.yaml --no-check
    ```

### Post deployment

## Metrics, Alerts, Notifications

1. Deploy the Prometheus configs locally

    ```bash
    ./deploy-k8s.sh
    ```

## Commands

## Notable comments

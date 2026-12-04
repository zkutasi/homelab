# UptimeKuma

A fancy self-hosted monitoring tool

- [Official site](https://uptime.kuma.pet/)
- [Source repository](https://github.com/louislam/uptime-kuma)
- [Documentation](https://github.com/louislam/uptime-kuma/wiki)
- [Image repo](https://hub.docker.com/r/louislam/uptime-kuma)
- ~~Other sites~~

AutoKuma - AutoKuma is a utility that automates the creation of Uptime Kuma monitors based on Docker container labels. With AutoKuma, you can eliminate the need for manual monitor creation in the Uptime Kuma UI.

- [Official site](https://autokuma.bigboot.dev/dev/)
- [Source repository](https://github.com/BigBoot/AutoKuma)
- [Documentation](https://autokuma.bigboot.dev/dev/)
- ~~Image repo~~
- ~~Other sites~~

## The setup

## Prerequisites

## Usage

### Ansible inventory setup

Variables that are shared by several Apps are not listed here, but in the more generic README files higher up in the folder structure, that cover all Apps or a whole group of Apps. Only the variables specific to this App are listed below.

1. Add the following variables to the inventory, usually where the Level column says: `all` into `group_vars/all`, a group's name into that group's `group_vars` file, `host` into the host's own entry. Any of them can be set at another level where needed:

    |Name|Level|Mandatory/Optional|Details|
    |----|-----|------------------|-------|
    |uptimekuma_username|all|M|For Autokuma|
    |uptimekuma_password|all|M|For Autokuma|

### Deploy the app

1. Generate configuration from the Ansible inventory

    ```bash
    ./common-ansible-run-playbook.sh --playbook monitoring/uptime/uptimekuma/central/generate-configuration.yaml --no-check
    ```

2. Install with the provided script

    ```bash
    ./deploy-k8s.sh
    ```

### Post deployment

## Metrics, Alerts, Notifications

## Commands

## Notable comments

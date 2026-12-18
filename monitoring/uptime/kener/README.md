# Kener

Stunning status pages, batteries included!

- [Official site](https://kener.ing/)
- [Source repository](https://github.com/rajnandan1/kener)
- [Documentation](https://kener.ing/docs)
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
    |kener.redis_password|all|M|A random password for the bundled Redis instance, 12 letters and digits, e.g. from the generator in the root README's secrets section|
    |kener.secret_key|all|M|A random secret, 64 letters and digits, e.g. from the generator in the root README's secrets section|
    |kener.url|all|M|The full URL the app is reached on (e.g. `https://kener.example.home`)|

### Deploy the app

1. Generate configuration from the Ansible inventory

    ```bash
    ./common-ansible-run-playbook.sh --playbook monitoring/uptime/kener/central/generate-configuration.yaml --no-check
    ```

2. Install with the provided script

    ```bash
    ./deploy-k8s.sh
    ```

### Post deployment

## Metrics, Alerts, Notifications

## Commands

## Notable comments

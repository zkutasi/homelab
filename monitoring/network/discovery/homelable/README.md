# Homelable

Self-hosted homelab infrastructure visualizer — interactive network diagram with live status monitoring

- [Official site](https://homelable.net/)
- [Source repository](https://github.com/Pouzor/homelable)
- ~~Documentation~~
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
    |homelable.auth_username|all|M|The login username|
    |homelable.auth_password|all|M|The login password|
    |homelable.secret_key|all|M|A random secret, 64 letters and digits, e.g. from the generator in the root README's secrets section|
    |homelable.url|all|M|The full URL the app is reached on (e.g. `https://homelable.example.home`)|

### Deploy the app

1. Generate configuration from the Ansible inventory

    ```bash
    ./common-ansible-run-playbook.sh --playbook monitoring/network/discovery/homelable/generate-configuration.yaml --no-check
    ```

2. Install with the provided script

    ```bash
    ./deploy-k8s.sh
    ```

### Post deployment

## Metrics, Alerts, Notifications

## Commands

## Notable comments

- Homelable takes only a bcrypt hash of the login password (`AUTH_PASSWORD_HASH`), so generate-configuration computes it from `homelable.auth_password`. The hash's salt comes from the username and the URL, so the values, and with them the pod, only change when one of the three does.

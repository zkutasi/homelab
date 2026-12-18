# Pricebuddy

A self hostable app that tracks prices and sends you notifications when prices match your preferences

- [Official site](https://pricebuddy.jez.me/)
- [Source repository](https://github.com/jez500/pricebuddy)
- [Documentation](https://pricebuddy.jez.me/installation.html)
- Image repo:
  - [Pricebuddy](https://hub.docker.com/r/jez500/pricebuddy)
  - [Scraper](https://hub.docker.com/r/jez500/seleniumbase-scrapper)
- ~~Other sites~~

## The setup

## Prerequisites

## Usage

### Ansible inventory setup

Variables that are shared by several Apps are not listed here, but in the more generic README files higher up in the folder structure, that cover all Apps or a whole group of Apps. Only the variables specific to this App are listed below.

1. Add the following variables to the inventory, usually where the Level column says: `all` into `group_vars/all`, a group's name into that group's `group_vars` file, `host` into the host's own entry. Any of them can be set at another level where needed:

    |Name|Level|Mandatory/Optional|Details|
    |----|-----|------------------|-------|
    |pricebuddy.app_key|all|M|A Laravel App-key, exactly 32 letters and digits (taken as is, without `base64:`), e.g. from the generator in the root README's secrets section|
    |pricebuddy.database_password|all|M|The database password, 12 letters and digits, e.g. from the generator in the root README's secrets section|
    |pricebuddy.database_rootpassword|all|M|The database rootpassword, 12 letters and digits, e.g. from the generator in the root README's secrets section|
    |pricebuddy.user_email|all|M|The email address the app user logs in with|
    |pricebuddy.user_password|all|M|The app password|

### Deploy the app

1. Generate configuration from the Ansible inventory

    ```bash
    ./common-ansible-run-playbook.sh --playbook change-tracking/pricebuddy/generate-configuration.yaml --no-check
    ```

2. Install with the provided script

    ```bash
    ./deploy-k8s.sh
    ```

### Post deployment

## Metrics, Alerts, Notifications

## Commands

## Notable comments

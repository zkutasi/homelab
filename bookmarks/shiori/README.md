# Shiori

Simple bookmark manager built with Go

- ~~Official site~~
- [Source repository](https://github.com/go-shiori/shiori)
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
    |shiori.admin_password|all|M|The password of Shiori's owner account, which `configure-shiori.yaml` sets in place of the default `gopher` on a fresh install|
    |shiori.admin_username|all|M|The username of Shiori's owner account, which `configure-shiori.yaml` renames the default `shiori` account to on a fresh install|
    |shiori.database_password|all|M|The Postgres database password, 12 letters and digits, e.g. from the generator in the root README's secrets section|
    |shiori.secret_key|all|M|The key Shiori signs its login sessions with, so they survive restarts; any string, e.g. 64 letters and digits from the generator in the root README's secrets section|
    |shiori.url|all|M|The URL the app is reached on, without a trailing slash; the API `configure-shiori.yaml` calls|

### Deploy the app

1. Generate configuration from the Ansible inventory

    ```bash
    ./common-ansible-run-playbook.sh --playbook bookmarks/shiori/generate-configuration.yaml --no-check
    ```

2. Install with the provided script

    ```bash
    ./deploy-k8s.sh
    ```

### Post deployment

1. Replace the default `shiori/gopher` owner login with the inventory's username and password. It is skipped once the default login no longer works

    ```bash
    ./common-ansible-run-playbook.sh --playbook bookmarks/shiori/configure-shiori.yaml --no-check
    ```

## Metrics, Alerts, Notifications

## Commands

## Notable comments

- Shiori creates a `shiori/gopher` owner account on start whenever it has no accounts. `configure-shiori.yaml` changes it only while that default login still works, so a password changed later in the inventory doesn't reach Shiori.

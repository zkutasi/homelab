# Linkwarden

Self-hosted collaborative bookmark manager to collect, read, annotate, and fully preserve what matters, all in one place.

- [Official site](https://linkwarden.app/)
- [Source repository](https://github.com/linkwarden/linkwarden)
- [Documentation](https://docs.linkwarden.app/)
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
    |linkwarden.database_password|all|M|The Postgres database password, 12 letters and digits, e.g. from the generator in the root README's secrets section|
    |linkwarden.nextauth_url|all|M|The URL the app is reached on, followed by `/api/v1/auth`, used by NextAuth for login callbacks and redirects|

### Deploy the app

1. Generate configuration from the Ansible inventory

    ```bash
    ./common-ansible-run-playbook.sh --playbook bookmarks/linkwarden/generate-configuration.yaml --no-check
    ```

2. Install with the provided script

    ```bash
    ./deploy-k8s.sh
    ```

### Post deployment

## Metrics, Alerts, Notifications

## Commands

## Notable comments

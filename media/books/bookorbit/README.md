# BookOrbit

A self-hosted library management and reading platform for ebooks, PDFs, audiobooks, and comics.

- [Official site](https://bookorbit.app/)
- [Source repository](https://github.com/bookorbit/bookorbit)
- [Documentation](https://bookorbit.app/what-is-bookorbit)
- [Image repo](https://github.com/bookorbit/bookorbit/pkgs/container/bookorbit)
- ~~Other sites~~

## The setup

## Prerequisites

## Usage

### Ansible inventory setup

Variables that are shared by several Apps are not listed here, but in the more generic README files higher up in the folder structure, that cover all Apps or a whole group of Apps. Only the variables specific to this App are listed below.

1. Add the following variables to the inventory, usually where the Level column says: `all` into `group_vars/all`, a group's name into that group's `group_vars` file, `host` into the host's own entry. Any of them can be set at another level where needed:

    |Name|Level|Mandatory/Optional|Details|
    |----|-----|------------------|-------|
    |bookorbit.app_url|all|M|The full URL the app is reached on (e.g. `https://bookorbit.example.home`)|
    |bookorbit.bootstrap_token|all|M|A randomly generated token for the one-time setup wizard, e.g. from `openssl rand -hex 32`|
    |bookorbit.jwt_secret|all|M|A randomly generated secret, e.g. from `openssl rand -hex 32`|
    |bookorbit.postgres_password|all|M|The DB password|
    |bookorbit.port|all|M|The host port of the BookOrbit web UI|
    |bookorbit.port_postgres|all|M|The host port of the BookOrbit PostgreSQL database|

### Deploy the app

```bash
./common-ansible-run-playbook.sh --playbook media/books/bookorbit/deploy-bookorbit.yaml --no-check
```

### Post deployment

## Metrics, Alerts, Notifications

## Commands

## Notable comments

- Has out-of-the-box migration from BookLore & Grimmory.

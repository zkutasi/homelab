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
    |bookorbit.admin_email|all|M|The e-mail address of the admin user that `configure-bookorbit.yaml` creates on a fresh install|
    |bookorbit.admin_name|all|O|The display name of that admin user. Defaults to `bookorbit.admin_username`|
    |bookorbit.admin_password|all|M|The password of that admin user, at least 8 characters, with an uppercase letter, a lowercase letter and a digit|
    |bookorbit.admin_username|all|M|The username of that admin user, at least 3 characters|
    |bookorbit.app_url|all|M|The full URL the app is reached on (e.g. `https://bookorbit.example.home`)|
    |bookorbit.bootstrap_token|all|M|A random token for the one-time setup wizard, 64 letters and digits, e.g. from the generator in the root README's secrets section|
    |bookorbit.jwt_secret|all|M|A random secret, 64 letters and digits, e.g. from the generator in the root README's secrets section|
    |bookorbit.postgres_password|all|M|The DB password, 12 letters and digits, e.g. from the generator in the root README's secrets section|
    |bookorbit.port|all|M|The host port of the BookOrbit web UI|
    |bookorbit.port_postgres|all|M|The host port of the BookOrbit PostgreSQL database|

### Deploy the app

```bash
./common-ansible-run-playbook.sh --playbook media/books/bookorbit/deploy-bookorbit.yaml --no-check
```

### Post deployment

1. Create the admin user, which completes the one-time setup wizard with `bookorbit.bootstrap_token`. It is skipped when BookOrbit already has a user

    ```bash
    ./common-ansible-run-playbook.sh --playbook media/books/bookorbit/configure-bookorbit.yaml --no-check
    ```

## Metrics, Alerts, Notifications

## Commands

## Notable comments

- Has out-of-the-box migration from BookLore & Grimmory.
- BookOrbit's self-registration is off by default (the `allow_registration` setting), so only the admin adds users. OIDC sign-ins would create users only for a provider with auto provisioning on, and none is configured

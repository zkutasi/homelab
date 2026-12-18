# Paperless-NGX

A community-supported supercharged document management system: scan, index and archive all your documents

- [Official site](https://docs.paperless-ngx.com/)
- [Source repository](https://github.com/paperless-ngx/paperless-ngx)
- [Documentation](https://docs.paperless-ngx.com/)
- [Image repo](https://hub.docker.com/r/paperlessngx/paperless-ngx)
- ~~Other sites~~

## The setup

## Prerequisites

## Usage

### Ansible inventory setup

Variables that are shared by several Apps are not listed here, but in the more generic README files higher up in the folder structure, that cover all Apps or a whole group of Apps. Only the variables specific to this App are listed below.

1. Add the following variables to the inventory, usually where the Level column says: `all` into `group_vars/all`, a group's name into that group's `group_vars` file, `host` into the host's own entry. Any of them can be set at another level where needed:

    |Name|Level|Mandatory/Optional|Details|
    |----|-----|------------------|-------|
    |paperless_ngx.db_password|all|M|The Postgres database password, 12 letters and digits, e.g. from the generator in the root README's secrets section|
    |paperless_ngx.secret_key|all|M|A random secret, 64 letters and digits, e.g. from the generator in the root README's secrets section|
    |paperless_ngx.url|all|M|The full URL the app is reached on (e.g. `https://paperless.example.home`)|
    |paperless_ngx.port|all|M|The host port of the Paperless-ngx web UI|
    |paperless_ngx.port_postgres|all|M|The host port of the Paperless-ngx PostgreSQL database|

### Deploy the app

1. Install with the provided script

    ```bash
    ./common-ansible-run-playbook.sh --playbook documents/paperless-ngx/deploy-paperless-ngx.yaml --no-check
    ```

### Post deployment

## Metrics, Alerts, Notifications

## Commands

When retagging or any change is required due to some fine-tuning, run this command:

```bash
docker exec -ti paperless-ngx document_retagger -T -t -c -s -f
```

- T is tags
- t is document-type
- c is correspondent
- s is storage_path
- f is for overwriting (force mode)

## Notable comments

- `paperless-ngx` has no healthcheck in its compose file, as its image defines one

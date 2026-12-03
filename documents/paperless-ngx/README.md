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

1. Add the following variables into the `all` group_vars file:

    |Name|Mandatory/Optional|Details|
    |----|------------------|-------|
    |paperless_ngx_db_password|M|The Postgres database password|
    |paperless_ngx_secret_key|M|A randomly generated secret|
    |paperless_ngx_url|M|The full URL the app is reached on (e.g. `https://paperless.example.home`)|
    |port_paperless_ngx|M|The host port of the Paperless-ngx web UI|
    |port_paperless_ngx_postgres|M|The host port of the Paperless-ngx PostgreSQL database|

2. For each Ansible host, the following variables can be set

    |Name|Mandatory/Optional|Details|
    |----|------------------|-------|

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

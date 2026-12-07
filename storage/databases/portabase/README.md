# Portabase

Portabase - Database backup & restore tool for PostgreSQL, MySQL, MsSQL, MariaDB, Firebird SQL, SQLite, MongoDB, Redis, Files and Docker Volume

- [Official site](https://portabase.io/)
- [Source repository](https://github.com/Portabase/portabase)
- [Documentation](https://portabase.io/docs)
- [Helm Chart](https://github.com/Portabase/portabase/tree/main/helm)
- ~~Image repo~~
- ~~Other sites~~

## The setup

Only agent-based architecture is supported!
Since I already want to expose relevant databases to be able to browse them, the single Agent is deployed next to the Dashboard UI in Kubernetes.

## Prerequisites

## Usage

### Ansible inventory setup

Variables that are shared by several Apps are not listed here, but in the more generic README files higher up in the folder structure, that cover all Apps or a whole group of Apps. Only the variables specific to this App are listed below.

1. Add the following variables to the inventory, usually where the Level column says: `all` into `group_vars/all`, a group's name into that group's `group_vars` file, `host` into the host's own entry. Any of them can be set at another level where needed:

    |Name|Level|Mandatory/Optional|Details|
    |----|-----|------------------|-------|
    |portabase_url|all|M|The URL to access Portabase on|
    |portabase_secret|all|M|A randomly generated secret, e.g. from `openssl rand -hex 32`|
    |portabase_edge_key|all|M|The central server's key for the agents|
    |grimmory_db_user_password|all|O|The DB user password. If not set, that database is not configured in Portabase|
    |paperless_ngx_db_password|all|O|The Postgres database password. If not set, that database is not configured in Portabase|
    |wygiwyh_database_password|all|O|The Postgres database password. If not set, that database is not configured in Portabase|

### Deploy the central UI

1. Generate configuration from the Ansible inventory

    ```bash
    ./common-ansible-run-playbook.sh --playbook storage/databases/portabase/central/generate-configuration.yaml --no-check
    ```

2. Install with the provided script

    ```bash
    ./deploy-k8s.sh
    ```

### Post deployment of the central UI

1. Create a new Agent on the UI, and note the edge key of it

### Deploy the agent next to the central UI

1. Generate configuration from the Ansible inventory

    ```bash
    ./common-ansible-run-playbook.sh --playbook storage/databases/portabase/agents/generate-configuration.yaml --no-check
    ```

2. Install with the provided script

    ```bash
    ./deploy-k8s.sh
    ```

### Post deployment

- Create an Organization
- Connect the Created Agent into your Organization
- Create a Storage Channel (for example S3)
- Connect the Storage Channel into your Organization
- Create a Project and select the databases from the Agents to connect to
- In the Project settings, drill down into the databases one by one, and set the following settings (little icons at the top)
  - Retention policy
  - Backup method (cron schedule)
  - Storage Policy (connect to your Storage Channel)

## Metrics, Alerts, Notifications

## Commands

## Notable comments

- Does not handle turning off certificate verification at any point: S3 endpoint must either be HTTP or with a known CA certificate, and also the Agent cannot connect to a self-signed certificate UI.
- The main page answers a plain HTTP request with a 500 status, and only a browser follows on to the working page. The HTTPProxy therefore points the uptime checks to `/api/health` in its `homelab/health-endpoint` annotation, as suggested by the author.

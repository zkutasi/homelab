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
    |portabase.url|all|M|The URL to access Portabase on|
    |portabase.secret|all|M|A random secret, 64 letters and digits, e.g. from the generator in the root README's secrets section|
    |portabase.admin_email|all|M|The e-mail address of Portabase's admin user, created by the playbooks' sign-in on a fresh install, with which the playbooks create or reuse the agent, the organization, the storage channels and the project|
    |portabase.admin_password|all|M|The password of Portabase's admin user. Portabase wants at least 8 characters, with a number, a lower and an uppercase letter and a special character|
    |portabase.admin_name|all|O|The display name of Portabase's admin user, set when it is created. Default is Admin|
    |portabase.agent_name|all|O|The name of the agent next to the central UI, created if missing. Default is Agent|
    |portabase.organization_name|all|O|The organization the agent, the storage channels and the project belong to, created if missing. Default is Default Organization, which every install has|
    |portabase.project_name|all|O|The project the agent's databases are added to, created if missing. Default is Homelab|
    |portabase.backup_cron|all|O|The project's backup schedule, a cron expression. Default is `00 02 * * *`, daily at 2:00|
    |portabase.retention|all|O|The project's backup retention. Default is `days`, 30 days, with the counts 7 and GFS 0/7/4/12/3 kept for a later switch of `type`|
    |portabase.retention.type||M|Which rule applies|
    |portabase.retention.count||M|The number of backups kept, for `count` (1-100)|
    |portabase.retention.days||M|The number of days the backups are kept, for `days` (1-3650)|
    |portabase.retention.gfs||M|The grandfather-father-son counts|
    |portabase.retention.gfs.hourly||M|Hourly backups kept, for `gfs`|
    |portabase.retention.gfs.daily||M|Daily backups kept, for `gfs` (at least 1)|
    |portabase.retention.gfs.weekly||M|Weekly backups kept, for `gfs`|
    |portabase.retention.gfs.monthly||M|Monthly backups kept, for `gfs`|
    |portabase.retention.gfs.yearly||M|Yearly backups kept, for `gfs`|
    |portabase.storage_channels|all|O|The storage channels, created if missing, shared with the organization and all used by the project's storage policy. If not set, the project gets no storage channel|
    |portabase.storage_channels.name||M|The channel's name on Portabase (5-40 characters), by which the playbook finds it|
    |portabase.storage_channels.provider||M|The channel's type, as Portabase names it (e.g. `s3`, `local`, `google-drive`, `blob`)|
    |portabase.storage_channels.config||M|The provider's settings, as Portabase's API takes them (for `s3`: `endPointUrl` without the scheme, `port`, `ssl`, `bucketName`, `accessKey`, `secretKey`, optional `region`). Used only when the channel is created|
    |grimmory.db_user_password|all|O|The DB user password, 12 letters and digits, e.g. from the generator in the root README's secrets section. If not set, that database is not configured in Portabase|
    |paperless_ngx.db_password|all|O|The Postgres database password, 12 letters and digits, e.g. from the generator in the root README's secrets section. If not set, that database is not configured in Portabase|
    |wygiwyh.database_password|all|O|The Postgres database password, 12 letters and digits, e.g. from the generator in the root README's secrets section. If not set, that database is not configured in Portabase|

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

### Deploy the agent next to the central UI

1. Generate configuration from the Ansible inventory. It creates the agent on Portabase if it is missing, and fetches its edge key

    ```bash
    ./common-ansible-run-playbook.sh --playbook storage/databases/portabase/agents/generate-configuration.yaml --no-check
    ```

2. Install with the provided script

    ```bash
    ./deploy-k8s.sh
    ```

### Post deployment

1. Once the agent has reported its databases, set up the organization, the storage channels, the project and its policies

    ```bash
    ./common-ansible-run-playbook.sh --playbook storage/databases/portabase/central/configure-portabase.yaml
    ```

## Metrics, Alerts, Notifications

## Commands

## Notable comments

- Does not handle turning off certificate verification at any point: S3 endpoint must either be HTTP or with a known CA certificate, and also the Agent cannot connect to a self-signed certificate UI.
- Portabase's API is off by default, and its chart has no value to turn it on. A Kustomize post-renderer (`central/kustomize.sh`) therefore adds `API_ENABLED` to the chart's ConfigMap.
- Sign-up is turned off (`auth.signupEnabled: false`), as Portabase otherwise lets anyone who reaches it sign up and join the default organization as admin. The very first account can still sign up: the playbooks' sign-in (`login-portabase.yaml`) creates the admin from the inventory that way on a fresh install
- The playbooks sign in as the admin and create a temporary API key named `homelab-ansible`, which they delete at the end. A run that fails halfway leaves its key behind, and the next run deletes it.
- The API never returns a storage channel's settings, so the configure playbook only creates a channel when it is missing, and finds it by name. Changed settings, such as a new key, have to be updated on the channel on the UI.
- The project's backup schedule, retention and storage apply to each of its databases that has none of its own. Settings made on a database on the UI take precedence.
- The main page answers a plain HTTP request with a 500 status, and only a browser follows on to the working page. The HTTPProxy therefore points the uptime checks to `/api/health` in its `homelab/health-endpoint` annotation, as suggested by the author.

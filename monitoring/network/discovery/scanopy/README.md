# Scanopy

Network diagrams that update themselves

- [Official site](https://scanopy.net/)
- [Source repository](https://github.com/scanopy/scanopy)
- [Documentation](https://scanopy.net/docs/)
- [Image repo](https://github.com/scanopy/scanopy/pkgs/container/scanopy%2Fdaemon)
- ~~Other sites~~

## The setup

Deploy Agents to everywhere and deploy the Server into Kubernetes.

## Prerequisites

## Usage

### Ansible inventory setup

Variables that are shared by several Apps are not listed here, but in the more generic README files higher up in the folder structure, that cover all Apps or a whole group of Apps. Only the variables specific to this App are listed below.

1. Add the following variables to the inventory, usually where the Level column says: `all` into `group_vars/all`, a group's name into that group's `group_vars` file, `host` into the host's own entry. Any of them can be set at another level where needed:

    |Name|Level|Mandatory/Optional|Details|
    |----|-----|------------------|-------|
    |scanopy.admin_email|all|M|The email address the Scanopy admin logs in with; the agents deploy registers this admin on a fresh server|
    |scanopy.admin_password|all|M|The Scanopy admin's password, at least 10 characters with an uppercase letter, a lowercase letter and a digit, e.g. `Aa1` followed by 32 letters and digits from the generator in the root README's secrets section|
    |scanopy.server_host|all|M|The URL of the Scanopy server, with its port|
    |scanopy.database_password|all|M|The Postgres database password, 12 letters and digits, e.g. from the generator in the root README's secrets section|
    |scanopy.port_daemon|all|M|The host port of the Scanopy daemons|

### Deploy the central server

1. Generate configuration from the Ansible inventory

    ```bash
    ./common-ansible-run-playbook.sh --playbook monitoring/network/discovery/scanopy/central/generate-configuration.yaml --no-check
    ```

2. Install with the provided script

    ```bash
    ./deploy-k8s.sh
    ```

### Deploy the agents

1. Install with the provided script

    ```bash
    ./common-ansible-run-playbook.sh --playbook monitoring/network/discovery/scanopy/agents/deploy-scanopy.yaml --no-check
    ```

### Post deployment

## Metrics, Alerts, Notifications

## Commands

## Notable comments

- The agents deploy sets up the server through its API, logging in as `scanopy.admin_email`:
  - on a fresh server it registers that admin, with the organization `Homelab` and the site `Home`;
  - each daemon gets an API key of its own, which Scanopy generates and shows only once: the deploy provisions the daemon under the host's `id`, with the server's default Docker socket credential, and passes the key in the compose file;
  - a later deploy reuses the key the daemon stored in its `config.json`, rotates the key of a daemon the server knows but whose stored key is gone, and provisions again a daemon the server doesn't know, such as after a server reinstall.
- The Scanopy API limits unauthenticated requests per IP address, which a daemon with a wrong key on the same host also uses up, so the deploy retries its login calls when the server answers 429.
- Scanopy has no open self-registration: a registration creates its own organization, and the server allows only one, so after the admin's a newcomer gets 403 and needs an invite from the admin

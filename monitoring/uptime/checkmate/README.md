# Checkmate

An open-source, self-hosted tool designed to track and monitor server hardware, uptime, response times, and incidents in real-time with beautiful visualizations.

- [Official site](https://checkmate.so/)
- [Source repository](https://github.com/bluewave-labs/checkmate)
- [Documentation](https://checkmate.so/docs)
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
    |checkmate.jwt_secret|all|M|A random secret, 64 letters and digits, e.g. from the generator in the root README's secrets section|
    |checkmate.url|all|M|The full URL the app is reached on (e.g. `https://checkmate.example.home`)|

### Deploy the app

1. Generate configuration from the Ansible inventory

    ```bash
    ./common-ansible-run-playbook.sh --playbook monitoring/uptime/checkmate/central/generate-configuration.yaml --no-check
    ```

2. Install with the provided script

    ```bash
    ./deploy-k8s.sh
    ```

### Post deployment

## Metrics, Alerts, Notifications

## Commands

## Notable comments

- Swagger API docs are available at `/api-docs`.
- Infrastructure as code is not possible, but the API is there to automate.
- Bulk import seems possible, though the button is missing from the UI for me.
- No API keys are possible, only username/password auth on the API.
- For each monitor, the settings are not as diverse as the other contenders: only the response JSON can be matched against a regex, but not the status code for example.

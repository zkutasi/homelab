# Omnisight

It is a monitoring platform that allows you to monitor multiple platforms on a single page.

- [Official site](https://demo-omnisight.caglaryalcin.com)
- [Source repository](https://github.com/caglaryalcin/OmniSight)
- ~~Documentation~~
- [Image repo](https://github.com/caglaryalcin/omnisight/pkgs/container/omnisight)
- ~~Other sites~~

## The setup

## Prerequisites

## Usage

### Ansible inventory setup

Variables that are shared by several Apps are not listed here, but in the more generic README files higher up in the folder structure, that cover all Apps or a whole group of Apps. Only the variables specific to this App are listed below.

1. Add the following variables to the inventory, usually where the Level column says: `all` into `group_vars/all`, a group's name into that group's `group_vars` file, `host` into the host's own entry. Any of them can be set at another level where needed:

    |Name|Level|Mandatory/Optional|Details|
    |----|-----|------------------|-------|
    |omnisight.url|all|M|The full URL the app is reached on (e.g. `https://omnisight.example.home`), by the playbooks and the agents alike|
    |omnisight.admin_username|all|M|The admin user that `configure-omnisight.yaml` creates on a fresh install, also the playbooks' login|
    |omnisight.admin_password|all|M|The password of that admin user, 32 letters and digits, e.g. from the generator in the root README's secrets section. Omnisight wants at least one lowercase and one uppercase letter in it|
    |omnisight.agent_interval|all|O|Seconds between two reports of an agent. Defaults to 15|

### Deploy the central component

1. Generate configuration from the Ansible inventory

    ```bash
    ./common-ansible-run-playbook.sh --playbook monitoring/allinone/omnisight/central/generate-configuration.yaml --no-check
    ```

2. Install with the provided script

    ```bash
    ./deploy-k8s.sh
    ```

3. Create the admin user. It is skipped when Omnisight already has one

    ```bash
    ./common-ansible-run-playbook.sh --playbook monitoring/allinone/omnisight/configure-omnisight.yaml --no-check
    ```

### Deploy the unified agents

1. Install the agents on the Linux hosts outside the `external` group; the agents of hosts no longer in the inventory are removed from Omnisight

    ```bash
    ./common-ansible-run-playbook.sh --playbook monitoring/allinone/omnisight/agents/deploy-omnisight-agent.yaml --no-check
    ```

### Post deployment

## Metrics, Alerts, Notifications

1. Deploy the Prometheus configs locally

    ```bash
    ./deploy-k8s.sh
    ```

2. Load in any of the matching Grafana dashboards

## Commands

## Notable comments

- Does not seem to support docker-compose based Agent deployment.
- Has all kinds of API integrations for example into NAS ecosystems, Dockhand, Portainer, Uptime Kuma, Databases, even Kubernetes. Maybe tries to do too much.
- The agents playbook enrols the hosts of `linuxselfmanaged` outside `external`, each with its inventory name as the agent ID, and removes every other agent: agents aren't added on the UI.
- The agents skip TLS verification (`OMNISIGHT_INSECURE_TLS=1`), as the hosts don't trust the internal CA.
- The agents playbook downloads the agent script only once; Omnisight's Update action on its Agents page updates it afterwards.

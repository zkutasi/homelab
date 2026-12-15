# Beszel

Lightweight server monitoring with historical data, docker stats, and alerts.

- [Official site](https://beszel.dev/)
- [Source repository](https://github.com/henrygd/beszel)
- [Documentation](https://beszel.dev/guide/getting-started)
- [Image repo](https://hub.docker.com/r/henrygd/beszel)
- ~~Other sites~~

## The setup

## Prerequisites

## Usage

### Ansible inventory setup

Variables that are shared by several Apps are not listed here, but in the more generic README files higher up in the folder structure, that cover all Apps or a whole group of Apps. Only the variables specific to this App are listed below.

1. Add the following variables to the inventory, usually where the Level column says: `all` into `group_vars/all`, a group's name into that group's `group_vars` file, `host` into the host's own entry. Any of them can be set at another level where needed:

    |Name|Level|Mandatory/Optional|Details|
    |----|-----|------------------|-------|
    |beszel.hub_url|all|M|The Beszel Hub URL for the agents|
    |beszel.username|all|M|Beszel username (email)|
    |beszel.password|all|M|Beszel password|
    |beszel.port|all|M|The port the Beszel agents listen on|

### Deploy the central hub

1. Generate configuration from the Ansible inventory

    ```bash
    ./common-ansible-run-playbook.sh --playbook monitoring/allinone/beszel/central/generate-configuration.yaml --no-check
    ```

2. Install with the provided script

    ```bash
    ./deploy-k8s.sh
    ```

### Deploy the agents on the Docker hosts

1. Install with the provided script

    ```bash
    ./common-ansible-run-playbook.sh --playbook monitoring/allinone/beszel/agents/docker/deploy-beszel-agent.yaml --no-check
    ```

### Deploy the agents on Dockerless hosts

1. Install with the provided script

    ```bash
    ./common-ansible-run-playbook.sh --playbook monitoring/allinone/beszel/agents/host/deploy-beszel-agent.yaml --no-check
    ```

### Deploy the agents on the Kubernetes hosts

When the regular Agents are deployed, the required Env variables are fetched from the Hub and printed.

1. Generate configuration from the Ansible inventory

    ```bash
    ./common-ansible-run-playbook.sh --playbook monitoring/allinone/beszel/agents/k8s/generate-configuration.yaml --no-check
    ```

2. Install with the provided script

    ```bash
    ./deploy-k8s.sh
    ```

### Post deployment

## Metrics, Alerts, Notifications

## Commands

## Notable comments

- The agent deploys fetch the universal token and the hub's SSH key from the hub. If the token is not yet permanent, they make it permanent (as the switch in `Settings->Tokens & Fingerprints` does), keeping its value.
- The Docker agent runs as root, which the convention allows here:
  - the image has no non-root user and ignores `PUID`/`PGID` (still in 0.21.2);
  - SMART needs the added `SYS_RAWIO` and `SYS_ADMIN` capabilities, which only take effect for root;
  - Docker API access through the socket is root-equivalent anyway; its `:ro` mount doesn't limit the API.
- The host agent on the Proxmox hosts runs as root too: upstream's installer would use a `beszel` user in the `disk` group, but the NVMe devices are root-only, so their SMART data would be lost.
- Beszel has no self-registration: only its first-run page creates a user, and further users are added by the admin. OAuth sign-ins would create users only with `USER_CREATION=true`, which is not set

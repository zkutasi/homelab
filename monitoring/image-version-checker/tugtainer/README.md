# Tugtainer

An application for automated Docker container updates with a web UI

- ~~Official site~~
- [Source repository](https://github.com/Quenary/tugtainer)
- ~~Documentation~~
- [Image repo](https://hub.docker.com/r/quenary/tugtainer)
- ~~Other sites~~

## The setup

Deploy the central component in Kubernetes and handle all other Hosts with agents

## Prerequisites

## Usage

### Ansible inventory setup

Variables that are shared by several Apps are not listed here, but in the more generic README files higher up in the folder structure, that cover all Apps or a whole group of Apps. Only the variables specific to this App are listed below.

1. Add the following variables to the inventory, usually where the Level column says: `all` into `group_vars/all`, a group's name into that group's `group_vars` file, `host` into the host's own entry. Any of them can be set at another level where needed:

    |Name|Level|Mandatory/Optional|Details|
    |----|-----|------------------|-------|
    |tugtainer.port_agent|all|M|The host port of the Tugtainer agents|
    |tugtainer.agent_secret|all|M|A random secret shared between the central component and the agents, 64 letters and digits, e.g. from the generator in the root README's secrets section|
    |tugtainer.password|all|M|The password of Tugtainer's web UI, set from the inventory and also used by the configure playbook; needs an uppercase letter, a lowercase letter and a digit, e.g. `Aa1` followed by 32 letters and digits from the generator in the root README's secrets section|
    |tugtainer.url|all|M|The URL of the central component, without a trailing slash; the API `configure-tugtainer.yaml` calls|

### Deploy the central component

1. Generate configuration from the Ansible inventory

    ```bash
    ./common-ansible-run-playbook.sh --playbook monitoring/image-version-checker/tugtainer/central/generate-configuration.yaml --no-check
    ```

2. Install with the provided script

    ```bash
    ./deploy-k8s.sh
    ```

### Deploy the agents

1. Install with the provided script

    ```bash
    ./common-ansible-run-playbook.sh --playbook monitoring/image-version-checker/tugtainer/agents/deploy-tugtainer.yaml --no-check
    ```

### Register the agents

1. Register every host of the `docker` group as a Tugtainer host, deleting the hosts of agents no longer in the group

    ```bash
    ./common-ansible-run-playbook.sh --playbook monitoring/image-version-checker/tugtainer/central/configure-tugtainer.yaml --no-check
    ```

### Post deployment

## Metrics, Alerts, Notifications

## Commands

## Notable comments

- WARNING: it seems it only supports the "latest" tag and check newer images for those only. So no check for new versions of Semantic versioned containers.
- The agent runs as root, which the convention allows here:
  - the agent image has no non-root user and ignores `PUID`/`PGID` (still in 2.1.1);
  - it updates containers through the Docker socket, which is root-equivalent anyway.
- The central component runs as root with a writable root filesystem: since 2.0 its supervisord writes `supervisord.log` into `/`, so it fails as UID 33 or on a read-only root filesystem (still in 2.1.1).
- `tugtainer` has no healthcheck in its compose file, as its image defines one
- The web UI password can't be changed on the UI: the central component reads its hash, rendered from `tugtainer.password`, from a read-only Secret (`PASSWORD_FILE`), which skips the one-time setup code Tugtainer otherwise logs for the first password.
- The central component only connects to agents in `network.subnet` and on the hosts of the `external` group (`AGENT_ALLOW_NETWORKS`, from the inventory): after adding a host to `external`, regenerate the configuration and redeploy the central component before running the configure playbook.
- The configure playbook leaves hosts added by hand on the UI alone, unless their URL uses `tugtainer.port_agent`. It doesn't detect a changed `tugtainer.agent_secret`: after changing it, delete the agents' hosts on the UI and rerun the playbook.

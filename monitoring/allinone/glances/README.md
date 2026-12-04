# Glances

Glances an Eye on your system. A top/htop alternative for GNU/Linux, BSD, macOS and Windows operating systems.

- [Official site](https://nicolargo.github.io/glances/)
- [Source repository](https://github.com/nicolargo/glances)
- [Documentation](https://glances.readthedocs.io/en/latest/)
- [Image repo](https://hub.docker.com/r/nicolargo/glances)
- ~~Other sites~~

## The setup

## Prerequisites

## Usage

### Ansible inventory setup

Variables that are shared by several Apps are not listed here, but in the more generic README files higher up in the folder structure, that cover all Apps or a whole group of Apps. Only the variables specific to this App are listed below.

1. Add the following variables to the inventory, usually where the Level column says: `all` into `group_vars/all`, a group's name into that group's `group_vars` file, `host` into the host's own entry. Any of them can be set at another level where needed:

    |Name|Level|Mandatory/Optional|Details|
    |----|-----|------------------|-------|
    |port_glances|all|M|The host port of the Glances agents' web UI and API|

### Deploy the central component

1. Generate configuration from the Ansible inventory

    ```bash
    ./common-ansible-run-playbook.sh --playbook monitoring/allinone/glances/central/generate-configuration.yaml --no-check
    ```

2. Install with the provided script

    ```bash
    ./deploy-k8s.sh
    ```

### Deploy the agents

```bash
./common-ansible-run-playbook.sh --playbook monitoring/allinone/glances/agents/deploy-glances.yaml --no-check
```

### Post deployment

## Metrics, Alerts, Notifications

## Commands

## Notable comments

- The agent runs as root, which the convention allows here:
  - the image has no non-root user and ignores `PUID`/`PGID` (its Dockerfile has the user commented out, still in 4.5.9);
  - SMART needs the added `SYS_RAWIO` and `SYS_ADMIN` capabilities, which only take effect for root, and reading every process's details under `pid: host` needs root too.

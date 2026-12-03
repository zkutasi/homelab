# DockHand

Dockhand - Docker management you will like.

- [Official site](https://dockhand.pro)
- [Source repository](https://github.com/Finsys/dockhand)
- [Documentation](https://dockhand.pro/manual/)
- Image repo:
  - [Dockhand](https://hub.docker.com/r/fnsys/dockhand)
  - [Hawser](https://github.com/finsys/hawser/pkgs/container/hawser)
- ~~Other sites~~

## The setup

## Prerequisites

## Usage

### Ansible inventory setup

Variables that are shared by several Apps are not listed here, but in the more generic README files higher up in the folder structure, that cover all Apps or a whole group of Apps. Only the variables specific to this App are listed below.

1. Add the following variables into the `all` group_vars file:

    |Name|Mandatory/Optional|Details|
    |----|------------------|-------|
    |dockhand_agent_token|M|The token to securely communicate with the Agent|
    |dockhand_database_password|M|The Database password to use|
    |dockhand_url|M|The URL of the central Dockhand, used to register the agents as environments|
    |port_dockhand|M|The host port of the Dockhand agents|

2. For each Ansible host, the following variables can be set

    |Name|Mandatory/Optional|Details|
    |----|------------------|-------|

### Deploy the central component

1. Generate configuration from the Ansible inventory

    ```bash
    ./common-ansible-run-playbook.sh --playbook container-mgmt/dockhand/central/generate-configuration.yaml --no-check
    ```

2. Install with the provided script

    ```bash
    ./deploy-k8s.sh
    ```

### Deploy the agents

1. Install with the provided script

    ```bash
    ./common-ansible-run-playbook.sh --playbook container-mgmt/dockhand/agents/deploy-dockhand.yaml --no-check
    ```

### Post deployment

1. Register each agent as an environment in Dockhand: hosts already registered under their name are skipped, and the agent environments of hosts no longer in the `docker` group are deleted

    ```bash
    ./common-ansible-run-playbook.sh --playbook container-mgmt/dockhand/agents/configure-dockhand.yaml --no-check
    ```

## Metrics, Alerts, Notifications

1. The Prometheus configs are deployed together with the central component by `./deploy-k8s.sh`

## Commands

## Notable comments

- Undeploying the agents leaves their environments in Dockhand; the configure playbook deletes them once their hosts have left the `docker` group.
  - Deleting an environment also deletes what Dockhand keeps for it: its stacks, schedules and settings.
- The Hawser agent runs as the App user with the host's `docker` group (`docker_docker_group_id`), not as root. Docker API access is still root-equivalent, but the process isn't uid 0.
  - Stacks deployed through the agent would fail: the image creates its `STACKS_DIR` (`/data/stacks`) as root. Before using them, mount a host folder owned by the App user there.
- `dockhand-hawser` has no healthcheck in its compose file, as its image defines one

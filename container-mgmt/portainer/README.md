# Portainer

Making Docker and Kubernetes management easy.

- [Official site](https://www.portainer.io/)
- [Source repository](https://github.com/portainer/portainer)
- [Documentation](https://docs.portainer.io/)
- Image repo:
  - [Central](https://hub.docker.com/r/portainer/portainer-ce)
  - [Agent](https://hub.docker.com/r/portainer/agent)
- ~~Other sites~~

## The setup

The central management server is deployed on the Kubernetes cluster, and it manages/observes the Pods and objects there too. All other Hosts in the system have the Portainer Agent installed and attached to the central management server as remote hosts, observing those too.

## Prerequisites

## Usage

### Ansible inventory setup

Variables that are shared by several Apps are not listed here, but in the more generic README files higher up in the folder structure, that cover all Apps or a whole group of Apps. Only the variables specific to this App are listed below.

1. Add the following variables to the inventory, usually where the Level column says: `all` into `group_vars/all`, a group's name into that group's `group_vars` file, `host` into the host's own entry. Any of them can be set at another level where needed:

    |Name|Level|Mandatory/Optional|Details|
    |----|-----|------------------|-------|
    |portainer.hostname|all|M|The URL of the Portainer service, to access its REST API|
    |portainer.admin_username|all|M|The admin's username, to log in to the REST API; admin on a fresh install, as Portainer names the admin it creates so|
    |portainer.admin_password|all|M|The admin's password, set on the first start and used to log in to the REST API|
    |portainer.port_agent|all|M|The host port of the Portainer agents|

### Deploy the central component

1. Generate configuration from the Ansible inventory

    ```bash
    ./common-ansible-run-playbook.sh --playbook container-mgmt/portainer/central/generate-configuration.yaml --no-check
    ```

2. Install with the provided script

    ```bash
    ./deploy-k8s.sh
    ```

### Deploy the agents

1. Install with the provided script

    ```bash
    ./common-ansible-run-playbook.sh --playbook container-mgmt/portainer/agents/deploy-portainer-agent.yaml --no-check
    ```

### Post deployment

1. Register all of the hosts on the REST API; the agent endpoints of hosts no longer in the `docker` group are deleted

    ```bash
    ./common-ansible-run-playbook.sh --playbook container-mgmt/portainer/configure-portainer.yaml --no-check
    ```

## Metrics, Alerts, Notifications

## Commands

## Notable comments

- The admin is created on the first start through Portainer's `--admin-password` flag, with a bcrypt hash of `portainer.admin_password`. The chart has no setting for container arguments, so the flag goes in through `feature.flags`, which it passes on as they are. The hash's salt comes from the username and the hostname, so the arguments, and with them the pod, only change when one of the three does. Once an admin exists, Portainer skips the flag: a changed password in the inventory doesn't reach it.
- `configure-portainer.yaml` logs in with the admin's credentials (`login-portainer.yaml`) and calls the REST API with the token it gets back, so no access token is made by hand.
- Undeploying the agents leaves their endpoints in Portainer; the configure playbook deletes them once their hosts have left the `docker` group. Only agent endpoints on `portainer.port_agent` are its kind: endpoints of another type or port, such as ones added on the UI, stay.
- The agents have no healthcheck: a `/ping` check was tried and removed, as it failed at random and left zombie processes (the agent runs as PID 1 and doesn't reap them).

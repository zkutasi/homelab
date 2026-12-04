# Cup

Docker container updates made easy

- [Official site](https://cup.sergi0g.dev/)
- [Source repository](https://github.com/sergi0g/cup)
- [Documentation](https://cup.sergi0g.dev/docs)
- [Image repo](https://github.com/sergi0g/cup/pkgs/container/cup)
- ~~Other sites~~

## The setup

Run this in my Kubernetes cluster and configured so that it watches all of the remote Hosts. No Kubernetes support as of yet though, so that part is not monitored at all. Also, I required to spin up a Docker-in-Docker sidecar, as the tool does not yet support a non-docker-host install, and wants to connect locally always. A Workaround of course is to just install it on one of your Docker hosts.

## Prerequisites

## Usage

### Ansible inventory setup

Variables that are shared by several Apps are not listed here, but in the more generic README files higher up in the folder structure, that cover all Apps or a whole group of Apps. Only the variables specific to this App are listed below.

1. Add the following variables to the inventory, usually where the Level column says: `all` into `group_vars/all`, a group's name into that group's `group_vars` file, `host` into the host's own entry. Any of them can be set at another level where needed:

    |Name|Level|Mandatory/Optional|Details|
    |----|-----|------------------|-------|
    |cup_control_server|all|O|The name of the cup instance that shall be the controller of the system, if any. In my case, this will be not set as the control-server will be running inside K8s|
    |cup_registries|all|O|A map of registries and their access tokens if a rate-limit is reached and the app starts behaving erratic due to the Unauthorized issues.|
    |cup_registries.\<registry\>.authentication||M|The access token Cup logs in to the registry with|
    |cup_servers|all|O|A map of server names to URLs the control-server shall handle as remotes. Since the control-server runs in Kubernetes, this is not needed here.|
    |port_cup|all|M|The host port of the Cup agents|

### Deploy the agents

1. Install with the provided script

    ```bash
    ./common-ansible-run-playbook.sh --playbook monitoring/image-version-checker/cup/agents/deploy-cup.yaml --no-check
    ```

### Deploy the central component

1. Generate configuration from the Ansible inventory

    ```bash
    ./common-ansible-run-playbook.sh --playbook monitoring/image-version-checker/cup/central/generate-configuration.yaml --no-check
    ```

2. Install with the provided script

    ```bash
    ./deploy-k8s.sh
    ```

### Post deployment

## Metrics, Alerts, Notifications

## Commands

## Notable comments

- Sometimes cup states that a certain container image cannot be read from the repo due to Unauthorized issue. This indicates that the public anonymous access APIs have hit their rate limits. It is advised to generate an access token for each problematic repo and set them up to try to mitigate these issues.

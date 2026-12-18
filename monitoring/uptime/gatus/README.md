# Gatus

Automated developer-oriented status page with alerting and incident support

- [Official site](https://gatus.io/)
- [Source repository](https://github.com/TwiN/gatus)
- [Documentation](https://gatus.io/docs)
- [Image repo](https://hub.docker.com/r/twinproduction/gatus)
- ~~Other sites~~

## The setup

The central Gatus runs in Kubernetes. A second, standalone Gatus instance runs in docker on the network monitoring host, checking with ICMP (over IPv4 and/or IPv6) that the Dynamic DNS names of all hosts resolve and respond.

## Prerequisites

## Usage

### Ansible inventory setup

Variables that are shared by several Apps are not listed here, but in the more generic README files higher up in the folder structure, that cover all Apps or a whole group of Apps. Only the variables specific to this App are listed below.

1. Add the following variables to the inventory, usually where the Level column says: `all` into `group_vars/all`, a group's name into that group's `group_vars` file, `host` into the host's own entry. Any of them can be set at another level where needed:

    |Name|Level|Mandatory/Optional|Details|
    |----|-----|------------------|-------|
    |gatus.database_password|all|M|The Postgres database password, 12 letters and digits, e.g. from the generator in the root README's secrets section|
    |gatus.port|all|M|The host port of the Gatus agents' web UI|
    |gatus.agent_url|all|M|The URL of the Gatus agent on the first `networkmonitoring` host through the reverse proxy, without a trailing slash; the central Gatus reads the agent's endpoint statuses there|
    |ddns.hostname|all|M (a host has `ddns.aliases`)|The Dynamic DNS hostname to be updated with the correct IP|
    |ddns.aliases|host|O|The list of aliases to set the IP on. If empty, the DDNS client is not deployed on that host. Gatus pings each alias over IPv4 and IPv6|
    |ddns.ipv4|host|O|Specify whether IPv4 IPs are needed. Defaults to true.|
    |ddns.ipv6|host|O|Specify whether IPv6 IPs are needed. Defaults to true.|

### Deploy the central component

1. Generate configuration from the Ansible inventory

    ```bash
    ./common-ansible-run-playbook.sh --playbook monitoring/uptime/gatus/central/generate-configuration.yaml --no-check
    ```

2. Install with the provided script

    ```bash
    ./deploy-k8s.sh
    ```

### Deploy the agents

1. Install the DDNS-checking instance with the provided script

    ```bash
    ./common-ansible-run-playbook.sh --playbook monitoring/uptime/gatus/agents/deploy-gatus-agent.yaml --no-check
    ```

### Post deployment

## Metrics, Alerts, Notifications

1. The Prometheus configs are deployed together with the central component by `./deploy-k8s.sh`

## Commands

## Notable comments

- The agents have no healthcheck: the image is built from scratch, with only the Gatus binary and no shell or HTTP client, and the binary has no health command. Their /health endpoint can only be checked from outside the container.

# Wazuh

Wazuh - The Open Source Security Platform. Unified XDR and SIEM protection for endpoints and cloud workloads.

- [Official site](https://wazuh.com/)
- [Source repository](https://github.com/wazuh/wazuh)
- [Documentation](https://documentation.wazuh.com/current/index.html)
- ~~Image repo~~
- ~~Other sites~~

## The setup

Run the dashboard and the data-stack in Kubernetes, and install the agents into the remote endpoints.

## Prerequisites

## Usage

### Ansible inventory setup

Variables that are shared by several Apps are not listed here, but in the more generic README files higher up in the folder structure, that cover all Apps or a whole group of Apps. Only the variables specific to this App are listed below.

1. Add the following variables to the inventory, usually where the Level column says: `all` into `group_vars/all`, a group's name into that group's `group_vars` file, `host` into the host's own entry. Any of them can be set at another level where needed:

    |Name|Level|Mandatory/Optional|Details|
    |----|-----|------------------|-------|
    |wazuh_manager_hostname|all|M|The manager IP or hostname that the agents use to communicate with|
    |wazuh_registration_password|all|M|This is the enrollment password that the Agents use to enroll|

### Deploy the central component

1. Generate configuration from the Ansible inventory

    ```bash
    ./common-ansible-run-playbook.sh --playbook security/wazuh/central/generate-configuration.yaml --no-check
    ```

2. Install with the provided script

    ```bash
    ./deploy-k8s.sh
    ```

### Deploy the Agents

1. Deploy the agents to every host required

    ```bash
    ./common-ansible-run-playbook.sh --playbook security/wazuh/agents/deploy-wazuh-agent.yaml --no-check
    ```

### Post deployment

## Metrics, Alerts, Notifications

## Commands

- To remove an agent or handle them in any way, from the CLI, use the following command

    ```bash
    kubectl exec -ti -n wazuh wazuh-manager-master-0 -- /var/ossec/bin/manage_agents
    ```

- To see information about an agent

    ```bash
    kubectl exec -ti -n wazuh wazuh-manager-master-0 -- /var/ossec/bin/agent_control -i <AGENT_ID>
    ```

## Notable comments

- Manager master and Worker Nodes require a LOT of disk. For me 10GB filled up in a few hours, and if the disk fills up, then agents cannot connect, and nothing works (and this is not noted anywhere). So be sure to graph the PVC usage and if those are at 100%, increase immediately.
- I opted for a native Linux installation of the agents, because the [dockerized version](https://github.com/wazuh/wazuh-docker) is questionable, whether all of the features are usable or not: after all a dockerized agent cannot access anything on the host that is not explicitly allowed, and allowing everything is just way too cumbersome. Even the Wazuh dashboard only utilizes binary service agents, not the dockerized one.
- Also the agent installation is based on the one-liner install that the Wazuh server offers, and not templating out the whole `ossec.conf` file, though fine-tuning on it might be required. Do it on your own later on.

# LibreNMS

Community-based GPL-licensed network monitoring system

- [Official site](https://www.librenms.org/)
- [Source repository](https://github.com/librenms/librenms)
- [Documentation](https://docs.librenms.org/)
- [Image repo](https://hub.docker.com/r/librenms/librenms)
- [Helm Chart](https://github.com/librenms/helm-charts/tree/main/charts/librenms)
- ~~Other sites~~

## The setup

In this tool, one needs to either add the monitored hosts manually or there is a possibility to discover the hosts using SNMP sweep on a given internal IP network. The tool uses the hosts' SNMP daemon to provide information on various layers of data.

## Prerequisites

1. Deploy SNMP on each monitored host.

## Usage

### Ansible inventory setup

Variables that are shared by several Apps are not listed here, but in the more generic README files higher up in the folder structure, that cover all Apps or a whole group of Apps. Only the variables specific to this App are listed below.

1. Add the following variables to the inventory, usually where the Level column says: `all` into `group_vars/all`, a group's name into that group's `group_vars` file, `host` into the host's own entry. Any of them can be set at another level where needed:

    |Name|Level|Mandatory/Optional|Details|
    |----|-----|------------------|-------|
    |snmp.auth_pass|all|M|The SNMPv3 authentication passphrase of the read-only user|
    |snmp.priv_pass|all|M|The SNMPv3 privacy (encryption) passphrase of the read-only user|
    |librenms.appkey|all|M|A Laravel App-key, exactly 32 letters and digits (taken as is, without `base64:`), e.g. from the generator in the root README's secrets section|

### Deploy the app

1. Generate configuration from the Ansible inventory

    ```bash
    ./common-ansible-run-playbook.sh --playbook monitoring/network/discovery/librenms/generate-configuration.yaml --no-check
    ```

2. Install with the provided script

    ```bash
    ./deploy-k8s.sh
    ```

### Post deployment

## Metrics, Alerts, Notifications

## Commands

## Notable comments

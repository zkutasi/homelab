# Calico Whisker

You can observe network traffic in your cluster by viewing flow logs in the Calico Whisker web console.

- [Official site](https://docs.tigera.io/calico/latest/observability/view-flow-logs)
- ~~Source repository~~
- ~~Documentation~~
- ~~Image repo~~
- ~~Other sites~~

## The setup

Normally, Calico Whisker requires the Calico Tigera Operator, in which case Whisker is enabled by default. However Kubespray installs Calico in the manifest-only way, in which case it is a bit more difficult. Fortunately here is a [detailed description](https://www.tigera.io/blog/how-to-deploy-whisker-and-goldmane-in-manifest-only-calico-setups/) how to install Whisker in this case. Even more info is in [this GitHub discussion](https://github.com/orgs/projectcalico/discussions/11445).

## Prerequisites

1. Calico installed in the Kubernetes cluster
2. Some settings in Kubespray
    1. Enable Calico Typha (this is a cache between Calico-Node and the KubeAPI server)
    2. Enable Typha TLS

## Usage

### Ansible inventory setup

Variables that are shared by several Apps are not listed here, but in the more generic README files higher up in the folder structure, that cover all Apps or a whole group of Apps. Only the variables specific to this App are listed below.

1. Add the following variables to the inventory, usually where the Level column says: `all` into `group_vars/all`, a group's name into that group's `group_vars` file, `host` into the host's own entry. Any of them can be set at another level where needed:

    |Name|Level|Mandatory/Optional|Details|
    |----|-----|------------------|-------|

### Deploy the app

1. Generate configuration from the Ansible inventory

    ```bash
    ./common-ansible-run-playbook.sh --playbook monitoring/ebpf/calico-whisker/generate-configuration.yaml --no-check
    ```

2. Generate Goldmane and Whisker-backend TLS certs using the Typha Kubernetes CA

    ```bash
    ./common-ansible-run-playbook.sh --playbook monitoring/ebpf/calico-whisker/generate-certs.yaml --no-check
    ```

3. Create the Kubernetes TLS secrets for Goldmane and Whisker-backend from these certs

    ```bash
    ./common-ansible-run-playbook.sh --playbook monitoring/ebpf/calico-whisker/generate-secrets-from-certs.yaml --no-check
    ```

4. Install with the provided script

    ```bash
    ./deploy-k8s.sh
    ```

### Post deployment

## Metrics, Alerts, Notifications

## Commands

## Notable comments

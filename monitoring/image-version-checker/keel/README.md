# Keel

Kubernetes Operator to automate Helm, DaemonSet, StatefulSet & Deployment updates

- [Official site](https://keel.sh/)
- [Source repository](https://github.com/keel-hq/keel)
- [Documentation](https://keel.sh/docs/)
- [Helm Chart](https://github.com/keel-hq/keel/tree/master/chart/keel)
- ~~Image repo~~
- ~~Other sites~~

## The setup

## Prerequisites

## Usage

### Ansible inventory setup

Variables that are shared by several Apps are not listed here, but in the more generic README files higher up in the folder structure, that cover all Apps or a whole group of Apps. Only the variables specific to this App are listed below.

1. Add the following variables to the inventory, usually where the Level column says: `all` into `group_vars/all`, a group's name into that group's `group_vars` file, `host` into the host's own entry. Any of them can be set at another level where needed:

    |Name|Level|Mandatory/Optional|Details|
    |----|-----|------------------|-------|
    |keel_username|all|M|The dashboard login (basic auth) username|
    |keel_password|all|M|The dashboard login (basic auth) password|

### Deploy the app

1. Generate configuration from the Ansible inventory

    ```bash
    ./common-ansible-run-playbook.sh --playbook monitoring/image-version-checker/keel/generate-configuration.yaml --no-check
    ```

2. Install with the provided script

    ```bash
    ./deploy-k8s.sh
    ```

### Post deployment

## Metrics, Alerts, Notifications

## Commands

## Notable comments

- Lacks a dark mode on the Dashboard.
- It is more like for self-built images, as all the different kinds of webhook triggers are only possible for those. Polling also works though for community images.
- Requires that every tracked Workload gets annotated with specific `keel.sh` annotations that control the tool (policy, trigger, approvals, etc...).
- It is quite cool, that manual approvals can also be set. So if one never approves anything, then this tool can Check only. Approvals can be done on the UI as well.

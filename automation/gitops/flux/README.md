# Flux

Open and extensible continuous delivery solution for Kubernetes. Powered by GitOps Toolkit.

- [Official site](https://fluxcd.io/)
- [Source repository](https://github.com/fluxcd/flux2)
- [Documentation](https://fluxcd.io/flux/)
- ~~Image repo~~
- ~~Other sites~~

## The setup

To bootstrap a cluster, there are multiple options:

- Use the built in Flux CLI tool - This is the chosen approach at first as all the other modes are adding more abstraction layers.
- Use [Terraform](https://github.com/fluxcd/terraform-provider-flux)
- Use the [Flux Operator](https://github.com/controlplaneio-fluxcd/flux-operator) - This also adds Flux to the managed things, which is super cool

## Prerequisites

## Usage

### Ansible inventory setup

Variables that are shared by several Apps are not listed here, but in the more generic README files higher up in the folder structure, that cover all Apps or a whole group of Apps. Only the variables specific to this App are listed below.

1. Add the following variables to the inventory, usually where the Level column says: `all` into `group_vars/all`, a group's name into that group's `group_vars` file, `host` into the host's own entry. Any of them can be set at another level where needed:

    |Name|Level|Mandatory/Optional|Details|
    |----|-----|------------------|-------|

### Deploy the app

1. First deploy the Flux CLI tool

  ```bash
  ./common-ansible-run-playbook.sh --playbook automation/gitops/flux/deploy-flux-cli.yaml --no-check
  ```

### Post deployment

## Metrics, Alerts, Notifications

## Commands

## Notable comments

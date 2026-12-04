# Renovate

Home of the Renovate CLI: Cross-platform Dependency Automation by Mend.io

- [Official site](https://www.mend.io/renovate/)
- [Source repository](https://github.com/renovatebot/renovate)
- [Documentation](https://docs.renovatebot.com/)
- ~~Image repo~~
- ~~Other sites~~

## The setup

The easiest way to run Renovate is to add it as an [App](https://github.com/apps/renovate) to your GitHub profile. This runs Renovate on Mend's infrastructure, but you gain a very simple configuration.

There are multiple ways to run Renovate as a Helm Chart, which is preferred:

- The [OSS CLI tool](https://github.com/renovatebot/helm-charts) is the free open source version, which sets up a Cronjob and calls the CLI tool like that.
- [Community Edition (CE)](https://github.com/mend/renovate-ce-ee) - Adds a Kubernetes Operator, a job scheduler, a webhook listener. Many of these are useful only with multiple dependent repos. Also requires a (free) license.
- [Renovate Operator](https://github.com/mogenius/renovate-operator)

The latter variations are useful mostly for many repos, teams, and bigger projects. They also are heavier.

## Prerequisites

### Create a GitHub Personal Access Token (PAT)

This token has to have the following accesses:

- Contents - RW
- Dependabot Alerts - R
- Issues - RW
- Metadata - R
- Pull Requests - RW

## Usage

### Ansible inventory setup

Variables that are shared by several Apps are not listed here, but in the more generic README files higher up in the folder structure, that cover all Apps or a whole group of Apps. Only the variables specific to this App are listed below.

1. Add the following variables to the inventory, usually where the Level column says: `all` into `group_vars/all`, a group's name into that group's `group_vars` file, `host` into the host's own entry. Any of them can be set at another level where needed:

    |Name|Level|Mandatory/Optional|Details|
    |----|-----|------------------|-------|
    |github_pat_renovate|all|M|The Renovate Personal Access Token (PAT) to access the GitHub repo|

### Deploy the app

1. Generate configuration from the Ansible inventory

    ```bash
    ./common-ansible-run-playbook.sh --playbook automation/gitops/renovate/renovate-oss/generate-configuration.yaml --no-check
    ```

2. Install with the provided script

    ```bash
    ./deploy-k8s.sh
    ```

### Post deployment

## Metrics, Alerts, Notifications

## Commands

- Test a changed `renovate.json` before committing it: Renovate runs locally against the working copy, in full dry-run mode, with the same image as the deployed chart. Needs `RENOVATE_TOKEN`.

    ```bash
    RENOVATE_TOKEN=XXXX ./automation/gitops/renovate/dry-run.sh
    ```

    `--quiet` logs at info level instead of debug and leaves out the resolved config: what Renovate would update, warnings and errors stay.

- Add the `# renovate: image=…` comment to every local chart's `Chart.yaml` that names exactly one image in its values, so Renovate tracks its `appVersion`.

    ```bash
    ./automation/gitops/renovate/add-renovate-comment.sh
    ```

## Notable comments

- In case of `values.yaml` files for TrueCharts, the image patterns must have the `image` string in them for Renovate to find. Make sure the naming follows this best practice. Single image values.yaml files shall use the `image` default key.

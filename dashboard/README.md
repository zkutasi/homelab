# Dashboards

Dashboards give a UI over the homelab: a start page for the Apps, a Kubernetes cluster manager, Linux host administration, and screens for e-paper displays.

## Requirements

- Free and Open source, preferably 0$ cost

## Contenders

- App dashboards - Start pages linking to the Apps, with their health and App-specific info
- Kubernetes dashboards - Manage Kubernetes clusters from a UI instead of the CLI
- Linux dashboards - Administer Linux hosts from a web UI
- E-ink dashboards - Render screens for e-paper displays such as TRMNL

## Usage

### Ansible inventory setup

Variables that are shared more widely than this group of Apps are not listed here, but in the more generic README files higher up in the folder structure. Only the variables shared by the Apps of this group are listed below.

1. Add the following variables to the inventory, usually where the Level column says: `all` into `group_vars/all`, a group's name into that group's `group_vars` file, `host` into the host's own entry. Any of them can be set at another level where needed:

    |Name|Level|Mandatory/Optional|Details|
    |----|-----|------------------|-------|

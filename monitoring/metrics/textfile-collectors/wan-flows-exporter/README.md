# WAN-flows-exporter

A textfile collector script of this repository that counts each host's IPv4 connections towards public addresses. Behind a carrier-grade NAT every one of them takes a session there, and the carrier refuses new connections once a customer holds too many.

- ~~Official site~~
- ~~Source repository~~
- ~~Documentation~~
- ~~Image repo~~
- ~~Other sites~~

## The setup

A cron job runs the script as root every minute on the home hosts and writes `wan-flows.prom` into node-exporter's textfile directory, so the metrics arrive with node-exporter's own.

## Prerequisites

1. Node-exporter with its textfile directory on the hosts
2. The `conntrack` command, installed by `basics/setup-packages.yaml`; where it is missing, as on Synology, the script reads `/proc/net/nf_conntrack` instead

## Usage

### Ansible inventory setup

Variables that are shared by several Apps are not listed here, but in the more generic README files higher up in the folder structure, that cover all Apps or a whole group of Apps. Only the variables specific to this App are listed below.

1. Add the following variables to the inventory, usually where the Level column says: `all` into `group_vars/all`, a group's name into that group's `group_vars` file, `host` into the host's own entry. Any of them can be set at another level where needed:

    |Name|Level|Mandatory/Optional|Details|
    |----|-----|------------------|-------|

### Deploy the app

1. Install the script and its cron job with the provided script

    ```bash
    ./common-ansible-run-playbook.sh --playbook monitoring/metrics/textfile-collectors/wan-flows-exporter/deploy-wan-flows-exporter.yaml --no-check
    ```

### Post deployment

## Metrics, Alerts, Notifications

1. The metrics need no Prometheus config of their own:

    - `node_conntrack_wan_ipv4_flows{protocol, state}`: the IPv4 connections the host tracks towards public addresses; `state` is the TCP state, or `none` for the other protocols

## Commands

## Notable comments

- The Proxmox hosts are left out: they don't load the connection tracking module, as nothing on them uses NAT or a stateful firewall, and their VMs track their own connections.
- On a host without the module the script writes no file at all, because listing the table would load the module.
- A connection counts when its original destination is outside the private, loopback, link-local, shared (`100.64.0.0/10`) and multicast ranges.
- A connection is counted on the host whose kernel tracks it: containers and pods on the host itself, whatever leaves a VM on that VM. Devices outside the inventory, like phones, aren't counted; only the router sees them.
- The output goes to a temporary file that is renamed when complete, so node-exporter never reads a half-written file.

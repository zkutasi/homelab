# Network discovery

Applications, that periodically scans the subnet of the network your hosts are deployed and look for certain things: services, open ports, or even metrics. Able to notify also of changes, so you will know when a Host is down or even a completely new host is attached.

## Requirements

- Free and Open source, preferably 0$ cost

## Contenders

- [ArpWatch](https://www.tecmint.com/monitor-ethernet-activity-in-linux/) - CLI Tool to discover MAC-IP assignments and alert on them via email
- [LibreNMS](https://www.librenms.org/) - SNMP-based network monitoring and discovery
- [NetAlertX](https://netalertx.com/) - Formerly Pi-Alert, a similar look & feel to Pi-hole
- [WatchYourLAN](https://github.com/aceberg/WatchYourLAN) - Lightweight network IP scanner written in Go. With notifications, history, export to Grafana
- [RunZero](https://www.runzero.com/) - Network threat detection and exposure management. On its own it is just an asset-discovery tool, threat detection requires some integration.
- [Portracker](https://github.com/mostafa-wahied/portracker) - Network wide port tracking and discovery, supports multi-hosts too
- [PortNote](https://github.com/crocofied/PortNote) - Minimalist port-tracker
- [Scanopy](https://scanopy.net/) - Formerly Netvisor. Automatically scans the local subnet and generates a visual documentation of services and hosts
- [LanLens](https://github.com/AlexRosbach/LanLens) - Scans your local network, identifies devices by MAC/IP, and gives you a clean web UI to document, classify, and connect to them.
- [HomeLabInfo](https://github.com/gregluffy/HomeLabInfo) - A modern, self-hosted network discovery and visualization suite designed for homelab enthusiasts.
- [Homelable](https://homelable.net/) - Self-hosted homelab infrastructure visualizer — interactive network diagram with live status monitoring
- [LanGuard](https://github.com/hillaliy/LanGuard) - LAN visibility and alerting tool for home networks and small offices

## Usage

### Ansible inventory setup

Variables that are shared more widely than this group of Apps are not listed here, but in the more generic README files higher up in the folder structure. Only the variables shared by the Apps of this group are listed below.

1. Add the following variables to the inventory, usually where the Level column says: `all` into `group_vars/all`, a group's name into that group's `group_vars` file, `host` into the host's own entry. Any of them can be set at another level where needed:

    |Name|Level|Mandatory/Optional|Details|
    |----|-----|------------------|-------|

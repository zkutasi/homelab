# Dynamic DNS Clients

Dynamic DNS Clients I have investigated and used or using.

## Requirements

- Work with dynu.com, which is what I use
- Handle IPv4 and IPv6 seamlessly, both together and in either/or fashion
- Flexibility and fine-tuning in configuration

## Contenders

- [Ddclient](https://ddclient.net/) - The original software, but it really is a mess with configuring IPv6 due to its legacy. A lot of times it was not flexible enough for my DDNS Provider, sending the incorrect API request
- [Inadyn](https://github.com/troglobit/inadyn) - A relative new contender, but did not find any issues yet. Sadly, as of 2025 October, the project closed down (repo moved into read-only)
- [DDNS-updater](https://github.com/qdm12/ddns-updater) - Looks pretty abandoned at 2025, with 160 open issues and no releases past 2024

## Usage

### Ansible inventory setup

Variables that are shared more widely than this group of Apps are not listed here, but in the more generic README files higher up in the folder structure. Only the variables shared by the Apps of this group are listed below.

1. Add the following variables to the inventory, usually where the Level column says: `all` into `group_vars/all`, a group's name into that group's `group_vars` file, `host` into the host's own entry. Any of them can be set at another level where needed:

    |Name|Level|Mandatory/Optional|Details|
    |----|-----|------------------|-------|
    |ddns.hostname|all|M|The Dynamic DNS hostname to be updated with the correct IP|
    |ddns.password|all|M|The password to connect towards the DDNS service|
    |ddns.username|all|M|The username to connect towards the DDNS service|
    |ddns.aliases|host|O|The list of aliases to set the IP on. If empty, the DDNS client is not deployed on that host|
    |ddns.interface|host|M|The network interface to check for the IP address on|
    |ddns.ipv4|host|O|Specify whether IPv4 IPs are needed. Defaults to true.|
    |ddns.ipv6|host|O|Specify whether IPv6 IPs are needed. Defaults to true.|

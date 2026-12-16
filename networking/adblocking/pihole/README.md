# Pi-hole

A black hole for Internet advertisements

- [Official site](https://pi-hole.net/)
- [Source repository](https://github.com/pi-hole/docker-pi-hole)
- ~~Documentation~~
- [Image repo](https://hub.docker.com/r/pihole/pihole)
- ~~Other sites~~

Unbound - Unbound is a validating, recursive, caching DNS resolver. It is designed to be fast and lean and incorporates modern features based on open standards.

- [Official site](https://unbound.docs.nlnetlabs.nl/en/latest/)
- [Source repository](https://github.com/NLnetLabs/unbound)
- [Documentation](https://unbound.docs.nlnetlabs.nl/en/latest/)
- [Image repo](https://hub.docker.com/r/madnuttah/unbound)
- ~~Other sites~~

## The setup

A Pi-hole Host is running in the network, as a DNS resolver, capable to act as a complete replacement for the DNS servers used from the ISP.

Then [Unbound](https://nlnetlabs.nl/projects/unbound/about/) is used as a DNS resolver. There are two ways to resolve DNS:

- Forwarding mode means the DNS requests are forwarded to other big DNS resolvers, like Google (8.8.8.8) or Cloudflare (1.1.1.1) or Quad9 (9.9.9.9).
- Recursive mode means the DNS requests are truly resolved by visiting the authoritative DNS servers for the domain in question, in reverse order (so for example in case of mail.google.com, first the .com domain is resolved, then google.com, and then mail.google.com)

This Unbound instance is configured in Recursive mode.

## Prerequisites

## Usage

### Ansible inventory setup

Variables that are shared by several Apps are not listed here, but in the more generic README files higher up in the folder structure, that cover all Apps or a whole group of Apps. Only the variables specific to this App are listed below.

1. Add the following variables to the inventory, usually where the Level column says: `all` into `group_vars/all`, a group's name into that group's `group_vars` file, `host` into the host's own entry. Any of them can be set at another level where needed:

    |Name|Level|Mandatory/Optional|Details|
    |----|-----|------------------|-------|
    |pihole.docker_network_3digit|all|M|The used docker network between Pi-hole and Unbound. Only give the first 3 digits, the last digit is not needed.|
    |pihole_secondary_address|all|O|The full URL to the Secondary Pi-hole instance in order to call its API|
    |pihole.apikey|all|M|The API key (app password) of the Primary Pi-hole instance, generated on its web UI|
    |pihole.port_unbound|all|M|The host port of the bundled Unbound DNS resolver (TCP and UDP)|
    |pihole.port_webui_http|all|M|The host port of the Pi-hole web UI over HTTP|
    |pihole.port_webui_https|all|M|The host port of the Pi-hole web UI over HTTPS|
    |pihole.max_db_days|all|O|The days Pi-hole keeps queries in its long-term database (`database.maxDBdays`). Default is 91|
    |pihole.reverse_server|all|O|The DHCP server (usually the router) Pi-hole asks for the names of the clients in `network.subnet` (`dns.revServers`). Pi-hole keeps a client's last known name when nothing answers, so without it, an address that passes to another device keeps the old device's name|
    |pihole.denylist|all|O|The domains the Pi-holes block exactly, on their exact denylist. `configure-pihole-denylist.yaml` adds them to the primary Pi-hole and deletes the ones it added that left the list (entries added on the UI stay); nebula-sync copies them to the secondary. Default is none|
    |pihole.adlists|all|O|The blocklist URLs the Pi-holes subscribe to. `configure-pihole-adlists.yaml` adds them to the primary Pi-hole, deletes the ones it added that left the list (lists added on the UI stay) and rebuilds gravity when something changed; nebula-sync copies them to the secondary. Default is none|

### Deploy the app

1. Prepare the host: switch off the built-in Stub DNS resolver that would prevent to attach to port 53, and raise the socket buffer limits to what Unbound asks for

    ```bash
    ./common-ansible-run-playbook.sh --playbook networking/adblocking/configure-dnsserver-host.yaml --no-check
    ```

2. Install with the provided script

    ```bash
    ./common-ansible-run-playbook.sh --playbook networking/adblocking/pihole/deploy-pihole-unbound.yaml --no-check
    ```

### Post deployment

1. To set up some local DNS entries, run this playbook too after; it also deletes the entries no longer in the inventory:

    ```bash
    ./common-ansible-run-playbook.sh --playbook networking/adblocking/pihole/configure-pihole.yaml --no-check
    ```

2. To block single domains exactly, list them in `pihole.denylist`, then run this playbook on the primary Pi-hole; nebula-sync copies them to the secondary. It also deletes the entries it added that are no longer in the inventory:

    ```bash
    ./common-ansible-run-playbook.sh --playbook networking/adblocking/pihole/configure-pihole-denylist.yaml --no-check
    ```

3. To subscribe to blocklists, list their URLs in `pihole.adlists`, then run this playbook on the primary Pi-hole, which rebuilds its gravity when something changed; nebula-sync copies them to the secondary. It also deletes the lists it added that are no longer in the inventory:

    ```bash
    ./common-ansible-run-playbook.sh --playbook networking/adblocking/pihole/configure-pihole-adlists.yaml --no-check
    ```

## Metrics, Alerts, Notifications

## Commands

## Notable comments

- Some features had to be switched off as it caused major instability:
  - DNSSEC validation
  - IPv6
- `pihole` has no healthcheck in its compose file, as its image defines one
- Pi-hole's NTP server and client are off: the hosts keep their clocks with their own time sync, the container may not set the clock, and port 123 isn't published
- `pihole` gets the `SYS_NICE` capability, as Pi-hole recommends, so it can raise its own process priority (`misc.nice`) and keep answering DNS fast while the host is busy
- `pihole.apikey` (the app password) stays a manual step. Pi-hole does take an app password's hash from `FTLCONF_webserver_api_app_pwhash`, but:
  - only Pi-hole's own BALLOON hashing makes a hash that is safe to use, and it is salted, so setting it at deploy time needs extra logic to keep the deploy idempotent;
  - a legacy double-SHA256 hash, which a playbook could compute, makes the first app-password login overwrite the admin password's hash, so the admin password stops working.
- `configure-pihole.yaml` owns the local DNS entries and all the CNAMEs, those of the services exposed through Caddy included, and deletes the ones no longer in the inventory:
  - entries wanted by hand go into `localdns.extra_entries` or `localdns.extra_cname_entries`, or they are deleted on the next run;
  - it leaves alone the entries under `kubernetes.internal_domain`, which external-dns writes.

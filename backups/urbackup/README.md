# UrBackup

UrBackup is an easy to setup Open Source client/server backup system, that through a combination of image and file backups accomplishes both data safety and a fast restoration time.

- [Official site](https://www.urbackup.org/)
- ~~Source repository~~
- [Documentation](https://www.urbackup.org/documentation.html)
- Image repo:
  - [Client](https://github.com/uroni/urbackup-client-docker)
  - [Server](https://github.com/uroni/urbackup-server-docker)
- ~~Other sites~~

## The setup

One Server on the Synology NAS hosts the repository to back up towards, and all the clients require the client application. Both of them have docker images. According to the documentation, there are multiple ways to connect those clients: There is Auto-discovery using UDP broadcast, but that requires either host-network or docker-free installation. I found that this is not so great as even with host-networking the broadcast is not easily controllable and happens on all interfaces, if you happen to have docker on the server too you will have many interfaces there as well.

Then there is manual setup, which I have chosen as the UDP auto-discovery only would ever work in the same network domain anyway, leaving out external hosts like the VPS I have.

## Prerequisites

If you have a Synology and the backup server is going to be there, these items have to be performed manually on the Synology DSM UI beforehand:

- Required Packages
  - Docker
- Create a backup volume, created to host all backups.

## Usage

### Ansible inventory setup

Variables that are shared by several Apps are not listed here, but in the more generic README files higher up in the folder structure, that cover all Apps or a whole group of Apps. Only the variables specific to this App are listed below.

1. Add the following variables to the inventory, usually where the Level column says: `all` into `group_vars/all`, a group's name into that group's `group_vars` file, `host` into the host's own entry. Any of them can be set at another level where needed:

    |Name|Level|Mandatory/Optional|Details|
    |----|-----|------------------|-------|
    |urbackup.port_client_commands|all|M|The host port of the UrBackup client commands channel (UDP)|
    |urbackup.port_client_discovery|all|M|The host port of the UrBackup client discovery (UDP)|
    |urbackup.port_client_fileserver|all|M|The host port of the UrBackup client file server (UDP)|
    |urbackup.port_server_fastcgi|all|M|The host port of the UrBackup server FastCGI interface|
    |urbackup.port_server_http|all|M|The host port of the UrBackup server web UI and API|
    |urbackup.port_server_internet_clients|all|M|The host port of the UrBackup server for internet clients|
    |urbackup.password|all|M|The password of that UrBackup Server user|
    |urbackup.username|all|M|A UrBackup Server web UI username|
    |urbackup.authkey|host|M|The client's auth key on the UrBackup server, unique per client and chosen by you: 10 letters and digits, e.g. from the generator in the root README's secrets section. `configure-urbackup-clients.yaml` registers the client on the server with it|
    |urbackup.docker_ipv6_ipam_subnet_client|host|O|An IPv6 subnet ending in `::` for the UrBackup client docker network (e.g. `fd00:12::/64`), its gateway will be the `::1` address. If not set, the network is IPv4 only|
    |urbackup.docker_ipv6_ipam_subnet_server|host|O|The same, for the UrBackup server docker network|

### Deploy the server

```bash
./common-ansible-run-playbook.sh --playbook backups/urbackup/server/deploy-urbackup-server.yaml --no-check
```

### Deploy the clients

1. Choose an auth key for each client and set it as the host's `urbackup.authkey` (see the table above)
2. Register the clients on the server: this adds the missing ones, named by their `id`, and sets each one's auth key from the inventory

    ```bash
    ./common-ansible-run-playbook.sh --playbook backups/urbackup/server/configure-urbackup-clients.yaml --no-check
    ```

3. Deploy UrBackup client on each backup client host

    ```bash
    ./common-ansible-run-playbook.sh --playbook backups/urbackup/client/deploy-urbackup-client.yaml --no-check
    ```

### Manual client setup

For Windows clients or for clients not capable to be in automations, do the following:

1. Go into the UrBackup Server and Add a new client to get a new auth key
2. Install the client UI application manually (prefer the pre-configured one that you can download from the Add-new-client page)
3. In the client App select the folders you want to include in the backup
4. Right click on the icon to get into the Settings, and configure an Internet backup Server, be sure to set the auth key also.
5. Wait a few minutes, it shall start working

### Post deployment

## Metrics, Alerts, Notifications

Use [urbackup-exporter](https://github.com/ngosang/urbackup-exporter).

## Commands

This solution seems entirely UI based, which makes it very simple to handle.

## Notable comments

- `configure-urbackup-clients.yaml` logs in to the web API the way the web UI does (a salted, PBKDF2-strengthened password hash, computed by the filter plugin next to it). When it saves a client's auth key, it sends all the client's other settings back unchanged, as UrBackup's own Python API wrapper does
- If you ever need to migrate the server's backup-folder, here is what I have used, between two Synology devices:

    ```bash
    sudo rsync -ahH --numeric-ids --hard-links --progress --inplace -e "ssh -p 22222" --rsync-path="/bin/rsync" /volume1/backups/urbackup/ <USER>@<TARGET>:/volume1/backups/urbackup/
    ```

- `urbackup-client` has no healthcheck in its compose file, as its image defines one

# Kopia

Cross-platform backup tool for Windows, macOS & Linux with fast, incremental backups, client-side end-to-end encryption, compression and data deduplication. CLI and GUI included.

- [Official site](https://kopia.io/)
- [Source repository](https://github.com/kopia/kopia/)
- [Documentation](https://kopia.io/docs/)
- [Image repo](https://hub.docker.com/r/kopia/kopia)
- ~~Other sites~~

## The setup

I wanted a central management webUI, so I have placed the Kopia Repository Server onto my Synology NAS.

All other client machines also will have a Kopia Server, but they will connect to this remote Repository.

All of the Servers can have a webUI, and fortunately the Repository Server's webUI shows every host's snapshots (these are the backups themselves) and policies (these control what to back up, skip, on what schedule and many-many more).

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
    |kopia.client_password|all|M|The password on the client side|
    |kopia.repo_password|all|M|The Repository password|
    |kopia.server_username|all|M|The Kopia central server username, also acts as the control-server username|
    |kopia.server_password|all|M|The above user's password|
    |kopia.port|all|M|The Kopia Server port any Server will listen on|
    |kopia.docker_ipv6_ipam_subnet|host|O|An IPv6 subnet ending in `::` for the Kopia docker network (e.g. `fd00:11::/64`), its gateway will be the `::1` address. If not set, the network is IPv4 only|

### Deploy Kopia Server and clients

```bash
./common-ansible-run-playbook.sh --playbook backups/kopia/deploy-kopia.yaml --no-check
```

This will do the following:

1. Check if the self-generated SSL certs are already there
   1. If not, deploy Kopia to generate them
   2. Wait until the certs are generated
2. Deploy Kopia on the repository server and wait until it is healthy
3. Deploy Kopia on the clients, so they don't start before the server answers

### Configure the Server and the clients

```bash
./common-ansible-run-playbook.sh --playbook backups/kopia/configure-kopia.yaml --no-check
```

This will do the following:

1. Initialize the repository server
2. Connect the Repository server to the local filesystem
3. Ensure all of the clients are granted permission (with user@hostname)
4. Acquire the server certificate fingerprint and save it for the client registration
5. Configure Policies for each client host
   1. Register exclude patterns
   2. Register the cron schedule
6. Refresh the server when its users or policies changed, so it knows the new users before their clients connect
7. Connect all of the clients with the server and its fingerprint

Now attach into the client UIs one by one and initiate a snapshot of the folder `/sources` which maps all of the requested ones.

For Windows clients or for clients not capable to be in automations, do the following:

1. Install the client UI application manually
2. Create a user@host user in the Repository Server to be able to connect: `docker exec -ti kopia kopia server users add <username>@<host> --ask-password` (it asks for the password, which keeps it out of the process list and the shell history)
3. Restart the server docker container (`docker compose down; docker compose up -d`) or reload the config (or wait 5-10 minutes)
4. Connect on the client UI to the Repository Server (using the URL, the fingerprint and the client password). Do not forget to set the same username@host that was created before.

### Post deployment

## Metrics, Alerts, Notifications

## Commands

[Command line reference](https://kopia.io/docs/reference/command-line/common/)

## Notable comments

- Remote clients can only connect after the Server has established connection to its own filesystem
- The same ENV variable means different things in the Repository Server and on a client (like the SERVER_PASSWORD), so watch out for this
- Policy updates or any notable change require either a Server restart or a CLI server refresh
- The Repository Server runs the repository maintenance itself, but only as the repository's maintenance owner: `configure-kopia.yaml` makes the owner the server's identity (`<ansible_user>@<id>`, as the repository is created with) and keeps the quick and full cycles on. An owner left from another identity, such as an old container hostname, stops all maintenance without an error.
- `configure-kopia.yaml` keeps the server users and per-host policies in sync with the `backupclient` and `backupmanualclient` groups: it creates the missing ones, and deletes the users of hosts in neither group, with the policies of the hosts left without any user. Their snapshots are only reported, never deleted
- The server's credentials reach Kopia through `KOPIA_SERVER_USERNAME`, `KOPIA_SERVER_PASSWORD` and `KOPIA_SERVER_CONTROL_PASSWORD`, not its command line, so they don't show in `ps`; `kopia server refresh` inside the container reads the same variables. Only `kopia server users add --user-password` in `configure-kopia.yaml` still passes a password as an argument, briefly, since Kopia has no other non-interactive input for it (its task sets `no_log`)
- If you ever need to migrate the server's backup-folder, here is what I have used, between two Synology devices:

    ```bash
    rsync -ahH --numeric-ids --hard-links --progress --inplace -e "ssh -p 22222" --rsync-path="/bin/rsync" /volume1/backups/kopia/ <USER>@<HOST>:/volume1/backups/kopia/
    ```

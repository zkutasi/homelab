# Borg

Deduplicating archiver with compression and authenticated encryption.

- [Official site](https://www.borgbackup.org/)
- [Source repository](https://github.com/borgbackup/borg)
- [Documentation](https://borgbackup.readthedocs.io/en/stable/)
- ~~Image repo~~
- ~~Other sites~~

Borgmatic - Simple, configuration-driven backup software for servers and workstations

- [Official site](https://torsion.org/borgmatic/)
- [Source repository](https://github.com/borgmatic-collective/borgmatic)
- [Documentation](https://torsion.org/borgmatic/)
- [Image repo](https://github.com/borgmatic-collective/docker-borgmatic)
- ~~Other sites~~

Borgwarehouse - A fast and modern WebUI for a BorgBackup's central repository server.

- [Official site](https://borgwarehouse.com/)
- [Source repository](https://github.com/ravinou/borgwarehouse)
- [Documentation](https://borgwarehouse.com/docs/prologue/introduction/)
- [Image repo](https://hub.docker.com/r/borgwarehouse/borgwarehouse)
- ~~Other sites~~

## The setup

I really wanted a unified UI, so I have placed Borgwarehouse on the backupserver host, in a docker container. Borgwarehouse also contains the Borg server in it, so that part is done.

Then all client hosts need a Borgmatic docker container as well, even the backup server too. The Borgmatic container will also contain Borg itself. All clients will back up to the remote backupserver only, not locally.

## Prerequisites

## Usage

### Ansible inventory setup

Variables that are shared by several Apps are not listed here, but in the more generic README files higher up in the folder structure, that cover all Apps or a whole group of Apps. Only the variables specific to this App are listed below.

1. Add the following variables to the inventory, usually where the Level column says: `all` into `group_vars/all`, a group's name into that group's `group_vars` file, `host` into the host's own entry. Any of them can be set at another level where needed:

    |Name|Level|Mandatory/Optional|Details|
    |----|-----|------------------|-------|
    |borgwarehouse.cronjob_key|all|M|A secret key, 44 letters and digits, e.g. from the generator in the root README's secrets section|
    |borgwarehouse.port_ssh|all|M|The SSH port the borg server will listen on, on the backupserver host|
    |borgmatic.encryption_passphrase|all|M|The encryption passphrase of the Borg repositories|
    |borgwarehouse.admin_password|all|M|The password of BorgWarehouse's admin account, which `configure-borgwarehouse-admin.yaml` sets on the first-run setup, or in place of an old default `admin` password, 16 letters and digits, e.g. from the generator in the root README's secrets section|
    |borgwarehouse.admin_username|all|O|The username of BorgWarehouse's admin account, which `configure-borgwarehouse-admin.yaml` sets with the password (`admin` by default)|
    |borgwarehouse.api_key|all|M|An API token generated on the BorgWarehouse UI, to access its REST API|
    |borgwarehouse.port|all|M|The host port of the BorgWarehouse web UI and API|
    |borgwarehouse.alert|host|O|The amount of seconds borgwarehouse shall alert after the last backup. Default is 604800 (7 days).|
    |borgwarehouse.storage_size|host|O|The size of the storage quota. Default is 10 GB.|
    |borgmatic.docker_ipv6_ipam_subnet|host|O|An IPv6 subnet ending in `::` for the Borgmatic docker network (e.g. `fd00:10::/64`), its gateway will be the `::1` address. If not set, the network is IPv4 only|
    |borgwarehouse.docker_ipv6_ipam_subnet|host|O|The same, for the Borgwarehouse docker network|

### Deploy Borgwarehouse (GUI)

Deploy Borgwarehouse, because we need to create an API token for the REST API usage on the GUI:

```bash
./common-ansible-run-playbook.sh --playbook backups/borg/borgwarehouse/deploy-borgwarehouse.yaml --no-check
```

This will do the following

1. Deploy borgwarehouse to the backupserver host
   1. Deploy the docker compose file, folders and start the container
   2. Edit the auto-generated sshd_conf file, and replace the SSH port from 22 to the desired one, then restart

When finished, set the admin login from the inventory right away: a fresh install opens a setup page where the first visitor creates the admin, and an install from before BorgWarehouse 3.6 keeps `admin/admin`

```bash
./common-ansible-run-playbook.sh --playbook backups/borg/borgwarehouse/configure-borgwarehouse-admin.yaml --no-check
```

Then go to the Borgwarehouse UI and

1. Log in with `borgwarehouse.admin_username` (`admin` by default) and `borgwarehouse.admin_password`
2. Go to the Admin page (top right corner) -> Account -> Integrations -> Generate token. Be sure to set the proper rights to the token
3. Place the generated token into your inventory as `borgwarehouse.api_key` into the `all` group_vars file

### Configure Borgwarehouse

```bash
./common-ansible-run-playbook.sh --playbook backups/borg/borgwarehouse/configure-borgwarehouse.yaml --no-check
```

1. Using the Borgwarehouse REST API, list all the repos and their IDs
2. Make sure all clients have an SSH key, if not generate one (will be required for registering the repo for the client)
3. Register in non-existing repos from the `backupclient` group
4. Report the repos of hosts no longer in the `backupclient` group: their backups are never deleted by the playbook, delete such a repo on the UI once its backups are no longer needed

### Deploy Borgmatic clients

```bash
./common-ansible-run-playbook.sh --playbook backups/borg/borgmatic/deploy-borgmatic.yaml --no-check
```

1. Gather from the borgwarehouse REST API all the repos
2. Deploy the borgmatic docker container on all clients and template the borgmatic config properly with the info about the server and the proper repo ID

### Configure Borgmatic clients

```bash
./common-ansible-run-playbook.sh --playbook backups/borg/borgmatic/configure-borgmatic.yaml --no-check
```

1. Add the backupserver's SSH key to each client's known_host file
2. Init the borg repo from the client side, which requires proper SSH connection to the server

### Post deployment

## Metrics, Alerts, Notifications

For exporting metrics, there are several ways:

  |Project|How|Metrics|Multi-repo support|Other|
  |-------|---|-------|------------------|-----|
  |[borg-exporter by mmakowski](https://codeberg.org/mmakowski/borg-exporter)|Borg repo based|Only exposes the last-backup-timestamp metric|Yes||
  |[borgmatic-exporter by fishgrimsby](https://github.com/fishgrimsby/borgmatic-exporter)|Borgmatic based|Exposes many metrics|Yes|Configured via Borgmatic config file(s)|
  |[borg-exporter by Dani Hodovic](https://github.com/danihodovic/borg-exporter)|Borgmatic based|Exports two metrics: backups-total & last-backup-timestamp|No?|Non-dockerized, single binary, intended to be used as a systemd service|
  |[prometheus-borg-exporter by Tim Trense](https://gitlab.timtrense.com/tim/prometheus-borg-exporter)|Borg based|Exposes many metrics|Yes|Also supports remote borg repos via SSH|
  |[borg-exporter by k0ral](https://codeberg.org/k0ral/borg-exporter)|Borg based|Exposes many metrics|Single repo only|Also supports remote borg repos via SSH|
  |[borgmatic-exporter by Maxim Mityutko](https://github.com/maxim-mityutko/borgmatic-exporter)|Borgmatic based|Exposes many metrics|Yes|Extends Dani Hodovic's version|

One distinction is whether the exporter shall be placed on the client or next to the Borg repo (One or Many deployments). Another is the method used: borg directly or borgmatic or something else. Multi-repo support is also required if placed next to a Borg repo, but not if placed on the client.

Or just use Borg-UI, that exposes the required metrics itself.

## Commands

Dry-run a test backup exposing the filenames that would be backed up, tests the used filters:

```bash
docker exec -ti borgmatic borgmatic --dry-run --verbosity 2 --log-file - --files
```

Do a backup, useful to check how big a backup is:

```bash
docker exec -ti borgmatic borgmatic --verbosity 1 --stats --log-file -
```

Delete a backup (XXX is the backup's name):

```bash
docker exec -ti borgmatic borgmatic delete --archive XXX
docker exec -ti borgmatic borgmatic compact --progress
```

## Notable comments

- Borgwarehouse
  - The default port 22 for the SSH cannot work as it would require privilege. This is handled by the playbooks.
  - On Synology, there is a weird issue: SSHd will log this `Fatal glibc error: cannot get entropy for arc4random`. Which means that the built in SSHd wants to use a kernel feature not present on this particular host. The solution was to rebuild the docker image using the Bullseye version of Debian instead of the Bookworm. This rolls back the `glibc` version to one that still has the old ways of generating random numbers.
  - If IPv6 is required, one needs to set the `HOSTNAME=::` environment variable, this will bind to the IPv6 address on the NextJS UI app. This is handled by the playbooks.
  - `configure-borgwarehouse-admin.yaml` changes an old `admin/admin` login only while that login still works, so a password changed later in the inventory doesn't reach BorgWarehouse.
  - `borgwarehouse.api_key` stays a manual step: BorgWarehouse's API generates a token and returns it only once, so a playbook couldn't create it idempotently without keeping it outside the inventory.
- Borgmatic
  - It is mandatory to have at least 1GB of RAM on the hosts, otherwise even the repo init will be potentially OOMKilled
  - It is required for each client to have its own public key in the backupserver's `authorized_keys` and also the backupserver's host key in its own `known_hosts` file. This is handled by the playbooks
  - No healthcheck: the container only runs crond, which has no endpoint or status command, and the image's s6 supervisor restarts it if it dies.
  - Borg's exit code 107 (a file vanished while it was being backed up, e.g. a SQLite `-wal` file) counts as a warning, not an error: otherwise borgmatic stops before creating the archive, and one churning file fails every nightly backup.
  - The scheduled run logs at verbosity 1 (`CRON_COMMAND`), so the container log names the files that borg warns about; the image's default of 0 hides them.
  - The hooks that refresh BorgWarehouse after each run read the API key from `etc-borgmatic/borgwarehouse-auth.header` (mode 0600) with `curl -H @file`, so the key stays out of `ps`; borgmatic only loads the `.yaml` files of that folder.
- If you ever need to migrate the server's backup-folder, here is what I have used, between two Synology devices:

    ```bash
    rsync -ahH --numeric-ids --hard-links --progress --inplace -e "ssh -p 22222" --rsync-path="/bin/rsync" /volume1/backups/borg/ <USER>@<HOST>:/volume1/backups/borg/
    ```

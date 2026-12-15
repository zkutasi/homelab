# Backup solutions

A collection of backup solutions I investigated or even tried out.

In the network, there are Linux VMs, Linux Baremetal Hosts and 1-2 Windows Host.

## Requirements

- Incremental backups
- Deduplication, possibly across hosts as well
- Encryption
- Support for Linux as well as Windows
- Centralized management with web GUI (Native UI is not OK)
- Preferably agent-based (SSH would not be on Windows)
- Server is dockerized, agents could be dockerized or single-binary
- Free and Open source, preferably 0$ cost
- Local, remote and cloud support (possibly with RClone) for repositories

### What to back up (non-exhaustive list)

- Git repo untracked files
  - Inventories
  - Helm chart custom values.yaml files
- Docker Volumes
- Knowledgebase txt and Obsidian Markdown files
- Linux/Windows Server home folders
  - Configuration files
  - Browser profiles with bookmarks, passwords (It might be better to use Firefox Sync)
- Important documents (shall be moved into a Document repository like Paperless NGX)
- Family Photos/Videos (they are stored on Google Photos though or on a NAS)
- Kubernetes Databases

## Prerequisites

If you have a Synology and the backup server is going to be there, these items have to be performed manually on the Synology DSM UI beforehand:

- Required Packages
  - Docker
  - SynoCli Network Tools (ssh-keyscan tool)
- Create a backup volume, created to host all backups.
- Create a backup user group, access granted to the backup volume. This is required to provide adequate permissions to both the backup group users (the Synology admin and the borgwarehouse user in the containers). A specific GID cannot be created on Synology, but in my case the DSM UI created the GID of `65537`.

## Contenders

### Honorable mentions

- [RClone](https://rclone.org/) - This is the final step of the process to ship backups to any cloud provider, but is not a backup software in itself. This is a popular pattern: do the backup with any tool (borg, restic, etc...) and then rclone to your favourite cloud provider storage.
- [Syncthing](https://syncthing.net/) - Just synchronizes files/folders, does not do backups. So if the change happening on the file is wrong/destructive, it will still be synced.
- [Minarca](https://minarca.org) - No encryption at rest, only at transport
- [Nakivo](https://www.nakivo.com/) - Not free
- Synology Active Backup for Business - If someone has a Synology NAS, this is a pretty good alternative. It seems to support many things required. Vendor lock-in though is a thing here.
- [Proxmox Backup Server (PBS)](https://www.proxmox.com/en/products/proxmox-backup-server/overview) - No Windows support. Primarily intended for VM and LXC backups, so file-based backups are rudimentary at best
- [Veeam](https://www.veeam.com/) - Since Veeam requires a central Windows machine, it completely falls short. Also it is not dockerized.
- [Duplicity](https://duplicity.us/) - No GUI. No deduplication. No native support for Windows (WSL or cygwin only). Not agent based. Generally very old
  - [Duplicati](https://duplicati.com/) - A C# reimplementation of Duplicity. Official docker images are available: there is duplicati and duplicati-agent. Supports all kinds of cloud providers too. However numerous angry customers due to backup & database corruption. Also no built in centralized management, webUI is per Host on the free tier... though there is a Duplicati Console which is intended as the centralized management. Though not so many info can be found about it.

### Borg

[Official Site](https://www.borgbackup.org/)

Other things to consider:

- [Community Resources](https://github.com/borgbackup/community)
- [BorgMatic](https://github.com/borgmatic-collective/borgmatic) - A wrapper that makes things easier
- [BorgWarehouse](https://borgwarehouse.com/) - Centralized webUI for the Server-handling (so does not handle the client Hosts). Runs its own SSH server so it can be separated from the default SSH access. Creates repos with a random hash-ID, and uses a proprietary alias to name them properly. Limited statistics.
- [BorgBase](https://www.borgbase.com/) - Cloud Repo solution
- Docker
  - [Docker image for Borgmatic clients](https://github.com/borgmatic-collective/docker-borgmatic)
  - [Docker image & Helm Chart for the Backup Server](https://github.com/AnotherStranger/docker-borg-backup/)

Alternative user interfaces:

- [Borgitory](https://github.com/mlapaglia/Borgitory) - Web UI for managing BorgBackup repositories with scheduling, monitoring, and cloud sync
- [Borg UI](https://github.com/karanhudia/borg-ui) - Replace complex Borg Backup terminal commands with a beautiful web UI. Create, schedule, and restore backups with just a few clicks.
- [Borg Backup Server](https://www.borgbackupserver.com/) - A fully fledged Server-Agents based solution supporting multiple hosts. Agents are lightweight and poll the server for instructions, and hold the Borg app itself to make those backups and ship them remotely. The BBS part handles the repositories. Quite an infant project, but already quite feature-rich (S3 support, DB backups, etc...). Agents are not dockerized though.

There is really no need to have a UI for the client hosts, as one backup per day scheduled is perfect, but a UI for the repositories to check them is preferred.

A Borg Repository Server acts as storage of backups and multiple clients can write into this, into different folders per Host. Clients can initialize themselves to write remotely via SSH into the Repository Server into their own folders. How to setup all of this is instructed [in this blogpost](https://borgbackup.readthedocs.io/en/1.4-maint/deployment/central-backup-server.html).

The Borgwarehouse GUI has to be deployed next to the Repository Server (or even it could act as a repository Server?), so it is not an option for Cloud Storage. But if clients would set up themselves to back up both into Cloud and into a local Borg Repo, then things would be simpler a bit, though would require local storage too to store the backups.

Cons:

- No native Windows support (WSL/Cygwin only)
- Non-Agent based, Works over SSH
- Central management with BorgWarehouse is only for repositories, not actual backups/restores

### Bacula/Bareos

[Bacula](https://www.bacula.org/)

[Bareos](https://www.bareos.com/) - Bareos is a FOSS fork of Bacula. Seems more promising.

The director, storage daemon, web-ui and api components together with a postgresql/mysql database has to be on the Server Host. Client component is needed on the Server Host (due to backing up things there) and on Client Hosts too; practically wherever backing up is required. All of them have separate docker images. One can find some latest images on DockerHub to be used, but it would maybe be wise to build one locally as there is no official images built.

Cons:

- Very complex setup, steep learning curve

### Restic

[Official Site](https://restic.net/)

Other things to consider

- [AutoRestic](https://autorestic.vercel.app/) - Make the CLI configurable via YAML
- [Backrest](https://github.com/garethgeorge/backrest) - a WebUI for Restic

Official docker container exists with the restic binary, which has to be installed on the Hosts that requires backups to do. The Backrest GUI is also a single binary, the docker image most probably contains both of them in one. Therefore there is no central management of Hosts (yet).

Cons:

- No central management possible, the webUI (backrest) is local to the host (this is incoming, see [this issue](https://github.com/garethgeorge/backrest/issues/68), proposed to be ready in 1.9.0+)
- Non-Agent based, Works over SSH, remote hosts must be mounted

### Kopia

[Official Site](https://kopia.io/)

Kopia natively supports many local or remote repos, being it a remote Host, NAS or Cloud provider, though only one can be selected at once, so not possible to do a local and a cloud backup at the same time with one instance. The developers provide docker images and there is also a helm chart available too.

In server mode, the webUI is going to be active, managing multiple machines with it is possible. All of the managed client Hosts have to install Kopia somehow in non-server mode (docker or binary).

Also can act as a Repository server, where multiple clients can write snapshots into.

Cons:

- The webUI is only able to connect to one repository at once ?
- Does not natively support Archive storage classes (Amazon Glacier), but doable via RClone probably
- Documentation is not so great, confusing with many settings. Also the dockerization is kind of weird, not nice to automation

### Duplicacy

[Official Site](https://duplicacy.com)

Duplicacy can back up folders on the local host only. Therefore it must be installed on all of the Hosts. A multi-host feature was planned, but it seems it was ditched (see [this forum post](https://forum.duplicacy.com/t/allow-a-single-web-ui-to-manage-multiple-workstations/8425)). No official docker container exists, but there are people who create them and publish them on DockerHub. It is imperative to know, that there are two binaries: duplicacy and duplicacy-web, so the latter is needed for the WebUI. Chose a docker image that contains this one too.

Cons:

- Not free (CLI is, GUI seems not)
- No central management, webUI is per Host
- Not agent-based therefore

### UrBackup

[Official Site](https://www.urbackup.org/)

Client-Server architecture, there is an official Server docker image present, and for clients, single binaries for all kinds of OSes.

Cons:

- No cross-host deduplication
- No direct cloud support, needs RClone or similar

## Offsite cloud providers

- [Hetzner Storage Box](https://www.hetzner.com/storage/storage-box/) - 3euro/1TB/month
- [Backblaze B2](https://www.backblaze.com/cloud-storage/pricing) - 6$/1TB/month
- [iDrive E2](https://www.idrive.com/s3-storage-e2/pricing#monthly-plans) - 5$/1TB/month
- [Wasabi](https://wasabi.com/pricing) - 7$/1TB/month, no egress cost
- [rsync.net](https://rsync.net/pricing.html) - 1.2cent/GB/month (9.6$/1TB/month)
- [Amazon S3 Glacier](https://aws.amazon.com/s3/pricing/?nc=sn&loc=4) - 4$/1TB/month
- [Google Cloud Storage Archive](https://cloud.google.com/storage/pricing#europe) - 1.2$/1TB/month
- [DigitalOcean Spaces S3](https://www.digitalocean.com/pricing/spaces-object-storage) - 5$/250GB/month
- [Jottacloud](https://jottacloud.com/en/pricing?category=jottacloud-personal) - 6.9euro/1TB/month, also have unlimited for 12euro/month
- [Cloudflare R2](https://www.cloudflare.com/developer-platform/products/r2/) - 15$/1TB/month, no egress cost
- [Scaleway Glacier S3](https://www.scaleway.com/en/pricing/storage/#scaleway-glacier) - 2euro/1TB/month

## Usage

### Ansible inventory setup

Variables that are shared more widely than this group of Apps are not listed here, but in the more generic README files higher up in the folder structure. Only the variables shared by the Apps of this group are listed below.

1. Create a group called `backupserver`, and include your host to act as a backup server, hosting the backups and the server UI
2. Create a group called `backupclient` and list all the hosts you want to take backup from, these will host the client agents
3. Optionally, create a group called `backupmanualclient` and list the hosts whose backup client is installed by hand (e.g. Windows desktops, where Ansible doesn't connect): only the server side is set up for them (Kopia's server user and policies), with their `id` and `ansible_user`
4. Add the following variables to the inventory, usually where the Level column says: `all` into `group_vars/all`, a group's name into that group's `group_vars` file, `host` into the host's own entry. Any of them can be set at another level where needed:

    |Name|Level|Mandatory/Optional|Details|
    |----|-----|------------------|-------|
    |backup.backupserver_backups_folder|backupserver|M|The volume created on the backup server to store backups in|
    |backup.backupserver_backups_gid|backupserver|M|The Group ID Synology created for the backup group|
    |backup.backupserver_hostname|host|M|The hostname or IP address of the backupserver from the point of client. This can be different if the backupserver is on your LAN or external, from the point of the corresponding client|
    |backup.backupfolders|host|M|A list containing the folders to back up on the client. Each will be mounted under a single root folder that will be backed up|
    |backup.cron|host|O|The cron pattern when to execute the backups (Borgmatic and Kopia). If not set, neither backs up on a schedule|
    |backup.exclude_patterns|host|O|A list of things to exclude from the backup. Default is *.log.|

## Update the backed up folders

When `backup.backupfolders` changes on a host, the clients have to be redeployed to mount the new folders. This convenience playbook redeploys the Borgmatic, Kopia and UrBackup clients in one go:

```bash
./common-ansible-run-playbook.sh --playbook backups/update-backup-folders.yaml --no-check
```

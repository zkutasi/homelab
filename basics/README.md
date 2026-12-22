# Basic linux setup of the hosts

This folder contains fundamental settings applied to hosts, including

- `docker/setup-docker.yaml` - Set up Docker and Docker Compose on the hosts
- `git/setup-git.yaml` - Set up git and some common best practices
- `hardware/` - Hardware related settings, like alerts
- `scripts/setup-scripts.yaml` - Some hosts have developed bash scripts. Distribute them.
- `setup-bash.yaml` - Set up the shell environment of the login user
- `setup-dns.yaml` - Make the hosts resolve the local network domain through the home DNS servers, and point the main interface's own DNS servers (netplan/systemd-networkd hosts that set `network.interface`) at them instead of what cloud-init or a static netplan set
- `setup-fastfetch.yaml` - Install fastfetch, a system information tool
- `setup-fstab.yaml` - Mount the network shares the hosts need
- `setup-hosts.yaml` - Add static name resolution for the services some hosts need to reach, listed in each host's `hosts_entries`; only needed where no home DNS server is in place, as `setup-dns.yaml` covers name resolution otherwise
- `setup-locale.yaml` - Install the locales
- `setup-mail.yaml` - Enable sending emails from the hosts that need it
- `setup-notifications.yaml` - Enable sending push notifications from the hosts
- `setup-ntp.yaml` - Set up the timezone for all of the hosts and enable automatic time sync
- `setup-packages.yaml` - Install some basic useful packages everywhere
- `setup-python.yaml` - Set up the python environment on each host
- `setup-snmp.yaml` - Set up SNMP for monitoring
- `setup-ssh.yaml` - Set up an SSH key pair for the login user
- `setup-starship.yaml` - Set up the [starship](https://starship.rs/) command prompt module
- `setup-sudoers.yaml` - Allow some commands to run with sudo but without password
- `setup-sysctl.yaml` - Raise the system resource limits where the default ones are too low
- `setup-vim.yaml` - Install & configure vim with defaults

## Usage

### Ansible inventory setup

Variables that are shared by several Apps are not listed here, but in the more generic README files higher up in the folder structure, that cover all Apps or a whole group of Apps. Only the variables specific to this App are listed below.

1. Add the following variables to the inventory, usually where the Level column says: `all` into `group_vars/all`, a group's name into that group's `group_vars` file, `host` into the host's own entry. Any of them can be set at another level where needed:

    |Name|Level|Mandatory/Optional|Details|
    |----|-----|------------------|-------|
    |mailrise.port|all|M|The port of the Mailrise SMTP server|
    |autopulse.url|all|M|The URL the app is reached on through the reverse proxy, without a trailing slash. The OMV hosts' `torrent_completed.sh` triggers Autopulse's manual scan there|
    |autopulse.username|all|M|The username of the Autopulse login, for the API and the Admin UI. The login `torrent_completed.sh` triggers Autopulse with|
    |autopulse.password|all|M|The password of the Autopulse login, for the API and the Admin UI, 48 letters and digits (the torrent script passes it to `curl -u` unquoted), e.g. from the generator in the root README's secrets section|
    |omv.input_disks|host|M (the host has scripts in `scripts/templates/omv/`)|The disks to configure, keyed by disk label. Disks with other labels are left alone. The OMV host's scripts (hasher, media, subtitles, fix_ownership) work on its disks in the SnapRAID `data` role|
    |omv.input_disks.\<label\>.snapraid_role||M|The role of the disk in the SnapRAID array: `data` or `parity`|
    |omv.input_disks.\<label\>.shared_folders||O|A list of the shared folders on the disk|
    |omv.input_disks.\<label\>.shared_folders.name||M|The name of the shared folder in OMV, unique across all disks and pools|
    |omv.input_disks.\<label\>.shared_folders.path||M|The folder, relative to the root of the disk|
    |omv.input_disks.\<label\>.shared_folders.privileges||O|A list of `user:<name>:ro`, `user:<name>:rw`, `group:<name>:ro` or `group:<name>:rw`. Without it, the privileges already in OMV are kept|
    |omv.input_disks.\<label\>.shared_folders.share_as_nfs||O|Whether the folder is exported read-only over NFS. Default is `omv.shared_folders_as_nfs_shares` (false)|
    |omv.input_disks.\<label\>.shared_folders.share_as_samba||O|Whether the folder is shared over Samba. Default is `omv.shared_folders_as_samba_shares` (true)|
    |apprise.url|all|M|The URL of the Apprise API, without a trailing slash; the hosts' `send_notification.sh` and Apprise's configuration generator call it. The hosts' `send_notification.sh` posts there|
    |apprise.target_key|all|M|The apprise endpoint that identifies the configuration to use for the whole notification pipeline|
    |fstab_entries|host|O|A list of network shares to mount on the host|
    |fstab_entries.src||M|The source of the share (e.g. `nas.home:/export/media`)|
    |fstab_entries.path||M|The local mount point|
    |fstab_entries.fstype||O|The filesystem type. Default is nfs|
    |fstab_entries.opts||O|The mount options. Default is a set of NFS options that mount the share read-only, wait for the network and do not block the boot|
    |hosts_entries|host|O|The names to resolve through the home DNS server and pin in the host's /etc/hosts. Only needed where the host can't use the home DNS server; if empty, the lines with names under `kubernetes.internal_domain` or `reverseproxy.internal_domain` are removed from /etc/hosts|

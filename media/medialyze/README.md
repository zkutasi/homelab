# Medialyze

Self-hosted media library analysis for large media collections

- [Official site](https://www.medialyze.app/)
- [Source repository](https://github.com/frederikemmer/MediaLyze)
- ~~Documentation~~
- [Image repo](https://github.com/frederikemmer/medialyze/pkgs/container/medialyze)
- ~~Other sites~~

## The setup

## Prerequisites

## Usage

### Ansible inventory setup

Variables that are shared by several Apps are not listed here, but in the more generic README files higher up in the folder structure, that cover all Apps or a whole group of Apps. Only the variables specific to this App are listed below.

1. Add the following variables to the inventory, usually where the Level column says: `all` into `group_vars/all`, a group's name into that group's `group_vars` file, `host` into the host's own entry. Any of them can be set at another level where needed:

    |Name|Level|Mandatory/Optional|Details|
    |----|-----|------------------|-------|
    |port_medialyze|all|M|The host port of the Medialyze web UI|
    |fstab_entries|host|O|A list of network shares to mount on the host. Medialyze sees each network share read-only under `/media`|
    |fstab_entries.src||M|The source of the share (e.g. `nas.home:/export/media`)|
    |fstab_entries.path||M|The local mount point|
    |fstab_entries.fstype||O|The filesystem type. Default is nfs|
    |fstab_entries.opts||O|The mount options. Default is a set of NFS options that mount the share read-only, wait for the network and do not block the boot|

### Deploy the app

```bash
./common-ansible-run-playbook.sh --playbook media/medialyze/deploy-medialyze.yaml --no-check
```

### Post deployment

## Metrics, Alerts, Notifications

## Commands

## Notable comments

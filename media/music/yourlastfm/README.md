# YourLastFM

Turn your Last.fm scrobbles into a complete, private dashboard.

- ~~Official site~~
- [Source repository](https://github.com/Gomaink/your_lastfm)
- ~~Documentation~~
- [Image repo](https://hub.docker.com/r/gomaink/your-lastfm)
- ~~Other sites~~

## The setup

## Prerequisites

## Usage

### Ansible inventory setup

Variables that are shared by several Apps are not listed here, but in the more generic README files higher up in the folder structure, that cover all Apps or a whole group of Apps. Only the variables specific to this App are listed below.

1. Add the following variables to the inventory, usually where the Level column says: `all` into `group_vars/all`, a group's name into that group's `group_vars` file, `host` into the host's own entry. Any of them can be set at another level where needed:

    |Name|Level|Mandatory/Optional|Details|
    |----|-----|------------------|-------|
    |yourlastfm.port|all|M|The host port of the YourLastFM web UI|
    |yourlastfm.lastfm_api_key|all|M|A read-only last.fm API account key|
    |lastfm.username|all|M|The user's Last.fm username|

### Deploy the app

```bash
./common-ansible-run-playbook.sh --playbook media/music/yourlastfm/deploy-yourlastfm.yaml --no-check
```

### Post deployment

## Metrics, Alerts, Notifications

## Commands

## Notable comments

- It runs as root, which the convention allows here:
  - the image has no non-root user and ignores `PUID`/`PGID` (still in v1.3.0);
  - its pm2 process manager keeps its state in the user's home folder, which a `user:` without a home doesn't have, so upstream doesn't support running as another user.

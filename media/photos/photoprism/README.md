# PhotoPrism

AI-Powered Photos App

- [Official site](https://www.photoprism.app/)
- [Source repository](https://github.com/photoprism/photoprism)
- [Documentation](https://docs.photoprism.app/)
- [Image repo](https://hub.docker.com/r/photoprism/photoprism)
- ~~Other sites~~

## The setup

## Prerequisites

## Usage

### Ansible inventory setup

Variables that are shared by several Apps are not listed here, but in the more generic README files higher up in the folder structure, that cover all Apps or a whole group of Apps. Only the variables specific to this App are listed below.

1. Add the following variables to the inventory, usually where the Level column says: `all` into `group_vars/all`, a group's name into that group's `group_vars` file, `host` into the host's own entry. Any of them can be set at another level where needed:

    |Name|Level|Mandatory/Optional|Details|
    |----|-----|------------------|-------|
    |photoprism.db_password|all|M|The password for the MariaDB, 12 letters and digits, e.g. from the generator in the root README's secrets section|
    |photoprism.db_root_password|all|M|The root password for the MariaDB, 12 letters and digits, e.g. from the generator in the root README's secrets section|
    |photoprism.admin_password|all|M|The initial Admin password for the app|
    |photoprism.port|all|M|The host port of the PhotoPrism web UI|

### Deploy the app

```bash
./common-ansible-run-playbook.sh --playbook media/photos/photoprism/deploy-photoprism.yaml --no-check
```

### Post deployment

## Metrics, Alerts, Notifications

## Commands

## Notable comments

- With the default settings, every Original picture will have 10-11 thumbnails, different sizes for different purposes. This is just how the App works: it creates multiple thumbs for indexing, AI, and sharing. One could dial it down if needed though, but only to a certain point:

    ```bash
    PHOTOPRISM_THUMB_UNCACHED: true
    PHOTOPRISM_THUMB_FILTER: linear
    PHOTOPRISM_THUMB_SIZE: 720
    PHOTOPRISM_THUMB_SIZE_UNCACHED: 720
    PHOTOPRISM_JPEG_SIZE: 720
    PHOTOPRISM_PNG_SIZE: 720
    PHOTOPRISM_JPEG_QUALITY: 80
    ```

- PhotoPrism has no self-registration: only the admin adds users. OIDC sign-ins would create users only with `PHOTOPRISM_OIDC_REGISTER=true` (default false, as guests), and OIDC is not configured

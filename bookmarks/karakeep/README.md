# Karakeep

A self-hostable bookmark-everything app (links, notes and images) with AI-based automatic tagging and full text search

- [Official site](https://karakeep.app/)
- [Source repository](https://github.com/karakeep-app/karakeep)
- [Documentation](https://docs.karakeep.app/)
- ~~Image repo~~
- ~~Other sites~~

## The setup

## Prerequisites

- For Searching, MeiliSearch is required as a separate container.
- For proper web-crawling, a Chrome container is also required (for example to accept the EU cookie consents)
- For AI tagging, Ollama or a public AI API is required.

## Usage

### Ansible inventory setup

Variables that are shared by several Apps are not listed here, but in the more generic README files higher up in the folder structure, that cover all Apps or a whole group of Apps. Only the variables specific to this App are listed below.

1. Add the following variables to the inventory, usually where the Level column says: `all` into `group_vars/all`, a group's name into that group's `group_vars` file, `host` into the host's own entry. Any of them can be set at another level where needed:

    |Name|Level|Mandatory/Optional|Details|
    |----|-----|------------------|-------|
    |karakeep.nextauth_secret|all|M|A random secret, 64 letters and digits, e.g. from the generator in the root README's secrets section|
    |karakeep.nextauth_url|all|M|The URL the app is reached on, used by NextAuth for login callbacks and redirects and for the links in emails|

### Deploy the app

1. Generate configuration from the Ansible inventory

    ```bash
    ./common-ansible-run-playbook.sh --playbook bookmarks/karakeep/generate-configuration.yaml --no-check
    ```

2. Install with the provided script

    ```bash
    ./deploy-k8s.sh
    ```

### Post deployment

## Metrics, Alerts, Notifications

## Commands

## Notable comments

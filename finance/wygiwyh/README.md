# What You Get is What You Have (WYGIWYH)

A simple but powerful self-hosted finance tracker

- [Official site](https://wygiwyh-demo.herculino.com/)
- [Source repository](https://github.com/eitchtee/WYGIWYH)
- ~~Documentation~~
- [Image repo](https://hub.docker.com/r/eitchtee/wygiwyh)
- ~~Other sites~~

## The setup

## Prerequisites

## Usage

### Ansible inventory setup

Variables that are shared by several Apps are not listed here, but in the more generic README files higher up in the folder structure, that cover all Apps or a whole group of Apps. Only the variables specific to this App are listed below.

1. Add the following variables to the inventory, usually where the Level column says: `all` into `group_vars/all`, a group's name into that group's `group_vars` file, `host` into the host's own entry. Any of them can be set at another level where needed:

    |Name|Level|Mandatory/Optional|Details|
    |----|-----|------------------|-------|
    |wygiwyh.admin_email|all|M|The email of the first WYGIWYH admin, which is also its login, created on the first start|
    |wygiwyh.admin_password|all|M|The password of that admin|
    |wygiwyh.database_password|all|M|The Postgres database password, 12 letters and digits, e.g. from the generator in the root README's secrets section|
    |wygiwyh.secret_key|all|M|A random secret, 64 letters and digits, e.g. from the generator in the root README's secrets section|
    |wygiwyh.url|all|M|The full used URL in the browser, for CSRF protection, hostname part only|

### Deploy the app

1. Generate configuration from the Ansible inventory

    ```bash
    ./common-ansible-run-playbook.sh --playbook finance/wygiwyh/generate-configuration.yaml --no-check
    ```

2. Install with the provided script

    ```bash
    ./deploy-k8s.sh
    ```

### Post deployment

1. On the UI, create some things before any Import could happen:

    1. Categories to put transactions into
    2. Currencies for the Accounts
    3. Accounts for the Transactions
    4. Rules for the Transactions
    5. Import profile for the CSV imports

## Metrics, Alerts, Notifications

## Commands

## Notable comments

- WYGIWYH creates its first admin on start from `ADMIN_EMAIL` and `ADMIN_PASSWORD`, set from the inventory's `wygiwyh.admin_email` and `wygiwyh.admin_password`. An admin with that email that already exists is left alone, so a changed password in the inventory doesn't reach it, and a changed email adds a second admin.
- WYGIWYH has no self-registration: only a superuser adds users. OIDC sign-ins would create users (`OIDC_ALLOW_SIGNUP` defaults to `true`), and OIDC is not configured
- This is my import profile:

    ```yaml
    settings:
      file_type: csv
      delimiter: ","
      encoding: utf-16
      skip_lines: 0
      importing: transactions
      trigger_transaction_rules: true
      skip_errors: false
    mapping:
      account:
        target: account
        source: "Felhasználónév"
        required: true
        transformations:
          - type: replace
            pattern: "Erste FőSzámla"
            replacement: "Erste Main Account"
          - type: replace
            pattern: "KUTASI ZOLTÁN"
            replacement: "Erste Credit Card"
      type:
        target: type
        source: "Összeg"
        detection_method: sign
      is_paid:
        target: is_paid
        detection_method: always_paid
      date:
        target: date
        required: true
        format:
          - "%Y.%m.%d"
          - "%Y.%m.%d %H:%M:%S"
        transformations:
          - type: merge
            fields:
              - "Tranzakció dátuma és ideje"
              - "Könyvelés dátuma"
            separator: "____"
          - type: regex
            pattern: "(?<=^\\d{4}\\.\\d{2}\\.\\d{2} \\d{2}:\\d{2}:\\d{2})____.*|^____"
            replacement: ""
            exclusive: false
      reference_date:
        target: reference_date
        required: true
        format:
          - "%Y.%m.%d"
          - "%Y.%m.%d %H:%M:%S"
        transformations:
          - type: merge
            fields:
              - "Tranzakció dátuma és ideje"
              - "Könyvelés dátuma"
            separator: "____"
          - type: regex
            pattern: "(?<=^\\d{4}\\.\\d{2}\\.\\d{2} \\d{2}:\\d{2}:\\d{2})____.*|^____"
            replacement: ""
            exclusive: false
      amount:
        target: amount
        source: "Összeg"
        required: true
        transformations:
          - type: replace
            pattern: " "
            replacement: ""
      description:
        target: description
        source: "Könyvelési információk"
        default:
        required: false
      entities:
        target: entities
        source: "Partner név"
        required: false
        create: true
        type: name
      internal_id:
        target: internal_id
        transformations:
          - type: hash
            fields:
              - "Könyvelés dátuma"
              - "Összeg"
              - "Partner név"
              - "Könyvelési információk"
              - "Tranzakcióazonosító"
              - "Tranzakció dátuma és ideje"
    deduplication:
      - type: compare
        fields:
          - internal_id
        match_type: strict

    ```

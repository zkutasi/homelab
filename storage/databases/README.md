# Database tools

Backup handling, queries, traversal, remote connectivity and much more.

## Requirements

- Free and Open source, preferably 0$ cost

## Contenders

- [Adminer](https://www.adminer.org/) - Database management in a single PHP file
- [dbgate](https://www.dbgate.io/) - Database manager for MySQL, PostgreSQL, SQL Server, MongoDB, SQLite and others. Runs under Windows, Linux, Mac or as web application
- [Databasus](https://databasus.com/) - PostgreSQL backup tool with Point-In-Time-Recovery and restore verification
- [Portabase](https://portabase.io/) - Database backup & restore tool for PostgreSQL, MySQL, MsSQL, MariaDB, Firebird SQL, SQLite, MongoDB, Redis, Files and Docker Volume

## Usage

### Ansible inventory setup

Variables that are shared more widely than this group of Apps are not listed here, but in the more generic README files higher up in the folder structure. Only the variables shared by the Apps of this group are listed below.

1. Add the following variables to the inventory, usually where the Level column says: `all` into `group_vars/all`, a group's name into that group's `group_vars` file, `host` into the host's own entry. Any of them can be set at another level where needed:

    |Name|Level|Mandatory/Optional|Details|
    |----|-----|------------------|-------|

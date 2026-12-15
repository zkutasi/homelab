# Git

Git is the most popular source/version controlling software of our time.

- [Official site](https://git-scm.com/)
- ~~Source repository~~
- ~~Documentation~~
- ~~Image repo~~
- ~~Other sites~~

## The setup

The control server hosts the git repo and work is done through a remote VSCode instance using the SSH plugin.

All the homelab code is done in Infrastructure-as-Code (IaC) fashion: Ansible, Terraform and other automation tools are used, configuration is split into public (versioning, useful settings, env variables) and private (passwords, keys, inventories). Everything private goes through [SOPS](https://github.com/getsops/sops) via [age](https://github.com/FiloSottile/age) encryption to also keep all the pieces in the same git repo and facilitate gitOps later on.

There are a handful of useful stuff set up:

- Some shortened aliases
- Some pre-commit hooks ([Check for more](https://pre-commit.com/hooks.html)):
  - SOPS up-to-date (local) - Ensures the SOPS-encrypted secrets are in sync with their decrypted counterparts, see [age-sops](../../security/secret-mgmt/age-sops/README.md)
  - [Common ones](https://github.com/pre-commit/pre-commit-hooks) - Like trailing whitespaces, newline at end of file, merge conflict markers, broken or destroyed symlinks, case conflicts, JSON and TOML syntax, new submodules, etc...
  - [YAMLLint](https://github.com/adrienverge/yamllint)- Since most of the config is YAML, might as well lint them; it also forbids unquoted octal values such as file modes
  - [Typos](https://github.com/crate-ci/typos) - Accidental typos happen, avoid them even in code
  - [CodeSpell](https://github.com/codespell-project/codespell) - Another one for typos and spelling
  - [MarkdownLint](https://github.com/DavidAnson/markdownlint-cli2) - Lints those md files too. This one seems more up-to-date.
  - [GitLeaks](https://github.com/gitleaks/gitleaks) - For avoiding to commit secrets in plaintext
  - [BetterLeaks](https://github.com/betterleaks/betterleaks) - A more modern and flexible secret scanner
  - [ShellCheck](https://github.com/shellcheck-py/shellcheck-py) - Static analysis of the shell scripts, at warning level
  - Bats tests (local) - Runs the shell script tests when shell files or tests change, see `_tests/run.sh`
  - Renovate extraction check (local) - Checks that Renovate still finds every pinned version, when its config or fixtures change
  - [Ansible-Lint](https://github.com/ansible/ansible-lint) (local, manual) - Lints the playbooks and roles in the execution environment, run by hand as it takes minutes

Not every hook in this list has to be in use: some are only candidates. `.pre-commit-config.yaml` holds the ones that actually run.

Also, if you maybe want a more modern git-hook alternative, here are a few:

- [Lefthook](https://lefthook.dev/)
- [HK](https://hk.jdx.dev/)
- [Prek](https://prek.j178.dev/)
- [Husky](https://typicode.github.io/husky/)

## Prerequisites

## Usage

### Ansible inventory setup

Variables that are shared by several Apps are not listed here, but in the more generic README files higher up in the folder structure, that cover all Apps or a whole group of Apps. Only the variables specific to this App are listed below.

1. Add the following variables to the inventory, usually where the Level column says: `all` into `group_vars/all`, a group's name into that group's `group_vars` file, `host` into the host's own entry. Any of them can be set at another level where needed:

    |Name|Level|Mandatory/Optional|Details|
    |----|-----|------------------|-------|
    |git.email|all|M|The email address to commit with|
    |git.name|all|M|The name to commit with|

### Deploy the app

1. Install and configure git on the control server with the provided script

    ```bash
    ./common-ansible-run-playbook.sh --playbook basics/git/setup-git.yaml --no-check
    ```

### Post deployment

## Metrics, Alerts, Notifications

## Commands

## Notable comments

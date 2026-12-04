# Rustdesk

An open-source remote desktop application designed for self-hosting, as an alternative to TeamViewer.

- [Official site](https://rustdesk.com/)
- [Source repository](https://github.com/rustdesk/rustdesk)
- [Documentation](https://rustdesk.com/docs/en/)
- [Image repo](https://hub.docker.com/r/rustdesk/rustdesk-server)
- ~~Other sites~~

## The setup

Each remote controllable machine needs the RustDesk client as well as the machine that is going to remote control. Then a Relay/Rendezvous server has to be installed on somewhere that has direct connection over the internet (like a small VPS).

## Prerequisites

## Usage

### Ansible inventory setup

Variables that are shared by several Apps are not listed here, but in the more generic README files higher up in the folder structure, that cover all Apps or a whole group of Apps. Only the variables specific to this App are listed below.

1. Add the following variables to the inventory, usually where the Level column says: `all` into `group_vars/all`, a group's name into that group's `group_vars` file, `host` into the host's own entry. Any of them can be set at another level where needed:

    |Name|Level|Mandatory/Optional|Details|
    |----|-----|------------------|-------|
    |rustdesk_server_address|all|M|To generate the config, this has to be set|
    |rustdesk_password|host|M|The host's password to login remotely after|

### Deploy the server

1. Deploy the Relay server:

    ```bash
    ./common-ansible-run-playbook.sh --playbook remoting/rustdesk/server/deploy-rustdesk.yaml --no-check
    ```

2. Get the relay Server's Public Key: `cat data/id_ed25519.pub`

### Deploy the clients manually

1. Deploy the clients manually.
   1. Note the client's unique ID, this is needed to connect to
   2. Set the password to a fixed one in Settings->Security->Password->Use permanent password. This way you do not need the assistance of the remote party... do it only if you want this of course

2. On each client, set the Settings->Network->ID/Relay Server
   1. ID Server shall be your IP/FQDN of the Relay server if you use any
   2. Relay Server shall be empty
   3. API Server shall be empty
   4. Key shall be filled only if this client will control others, and it shall be the Relay Server's Public Key, obtained before

3. Connect one client to the other
   1. You need the client ID you want to control, write it into the "Control Remote Desktop" field and press Connect
   2. Enter the credentials required

### Deploy the clients with Ansible

1. Install with the provided script. The client IDs will be printed to the output, for the setup of the controlling client.

    ```bash
    ./common-ansible-run-playbook.sh --playbook remoting/rustdesk/client/deploy-rustdesk.yaml --no-check
    ```

2. Disable Wayland on the HTPC, as it is not supported on the controlled host. Takes effect after a reboot.

    ```bash
    ./common-ansible-run-playbook.sh --playbook remoting/rustdesk/configure-rustdesk.yaml --no-check
    ```

### Post deployment

## Metrics, Alerts, Notifications

## Commands

Get the ID of a client from the CLI:

```bash
rustdesk --get-id
```

## Notable comments

- On Linux, Wayland is not supported on the controlled Host. One needs to switch back to the legacy system.
- The server has no healthcheck: its image has only the hbbs/hbbr binaries, no shell or tools, and they have no health command. hbbs therefore waits only for hbbr to start.

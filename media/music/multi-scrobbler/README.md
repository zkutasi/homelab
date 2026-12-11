# Multi-Scrobbler

Scrobble plays from multiple sources to multiple clients

- [Official site](https://docs.multi-scrobbler.app/)
- [Source repository](https://github.com/foxxmd/multi-scrobbler)
- [Documentation](https://docs.multi-scrobbler.app/)
- [Image repo](https://hub.docker.com/r/foxxmd/multi-scrobbler)
- ~~Other sites~~

## The setup

## Prerequisites

## Usage

### Ansible inventory setup

Variables that are shared by several Apps are not listed here, but in the more generic README files higher up in the folder structure, that cover all Apps or a whole group of Apps. Only the variables specific to this App are listed below.

1. Add the following variables to the inventory, usually where the Level column says: `all` into `group_vars/all`, a group's name into that group's `group_vars` file, `host` into the host's own entry. Any of them can be set at another level where needed:

    |Name|Level|Mandatory/Optional|Details|
    |----|-----|------------------|-------|
    |multiscrobbler.baseurl|all|M|The Callback URL used by interactive login sites|
    |multiscrobbler.lastfm_api_key|all|M|The LastFM API KEY for MultiScrobbler; a free account's key is enough to scrobble to Last.fm|
    |multiscrobbler.lastfm_secret|all|M|The LastFM API secret for MultiScrobbler|
    |koito.endpoint_url|all|O|The Koito endpoint URL, needed together with `koito.apikey`|
    |koito.apikey|all|O|A Koito API key, generated on the Koito UI. If not set, scrobbling to Koito is disabled|
    |multiscrobbler.port|all|M|The host port of the Multi-Scrobbler web UI|
    |listenbrainz.token|all|M|The user's ListenBrainz token|
    |listenbrainz.username|all|M|The user's ListenBrainz username|

### Deploy the app

```bash
./common-ansible-run-playbook.sh --playbook media/music/multi-scrobbler/deploy-multi-scrobbler.yaml --no-check
```

### Post deployment

## Metrics, Alerts, Notifications

## Commands

## Notable comments

- Plays are read from ListenBrainz (a ListenBrainz Source) and scrobbled to Last.fm, libre.fm and, when set up, Koito. Last.fm is only a Client: since 2026-12-01, Last.fm API keys of free accounts can no longer read a user's scrobble history, so a Last.fm Source would need Last.fm Pro, while scrobbling *to* Last.fm works with a free key.
- The Last.fm Client needs a one-time authorization after the first deploy: open the Multi-Scrobbler dashboard and use the Last.fm Client's authorize link, which returns to `multiscrobbler.baseurl`.
- The dashboard login introduced in 0.21.0 is turned off with `AUTH_MODE=disabled`, so the App works as before 0.21.0.
- The image ignores `PUID`/`PGID` since 0.21.0, so the container runs as the Ansible user through `user:`.
- An instance older than 0.21.0 must be upgraded to 0.21.0 first, which migrates its data, before going to a newer version. A new install can start at any version.

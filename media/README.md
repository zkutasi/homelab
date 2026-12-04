# Media Managers

Manage Movies, TVShows, Music, Books and more. Metadata collection and tracking, Trailers, vast search capabilities, posters, actors, and more.

## Requirements

- Free and Open source, preferably 0$ cost
- Metadata building from online sources
- Scrobbling support
- Extensive filtering capabilities

## Contenders

### All in one solutions

- [Plex](https://www.plex.tv/) - Don’t just store your movies and music—experience it like never before. Plex personal media server magically scans and organizes your files, sorting your media intuitively and beautifully.
  - Plex Dash - A mobile application, available for iOS and Android, designed for Plex Media Server administrators to monitor and manage their servers in real-time. It requires an active Plex Pass subscription to function, offering insights into active playbacks, bandwidth usage, server resources, and DVR activity.
  - [PlexAmp](https://www.plex.tv/plexamp/) - A new way to rediscover your music library. It is a Desktop app, or there is a Headless version to control an external Amplifier/DAC.
  - [Kometa](https://github.com/Kometa-Team/Kometa) - Elevate your library with beautifully crafted metadata - customize artwork, titles, summaries, and more to create a stunning library.
  - [Plezy](https://plezy.app/) - A beautiful client for Plex & Jellyfin. Stream your media library with HDR, Dolby Vision, offline downloads, and an experience built for every screen.
- [Emby](https://emby.media/) - Bringing all of your home videos, music, and photos together into one place has never been easier. Your personal Emby Server automatically converts and streams your media on-the-fly to play on any device.
  - [EmbyCon](https://emby.media/emby-for-kodi.html) - EmbyCon lets you easily browse and play your Emby library using Kodi.
  - [Emby Music Player (EMU)](https://emby.media/community/index.php?/topic/139893-emu-emby-music-player/) - In development now.
  - [Symfonium](https://symfonium.app/) - A beautiful Android music player to stream music from many backends (Emby included)
- [Kodi](https://kodi.tv/) - An award-winning free and open source software media player and entertainment hub for digital media. More like a platform than an App.
  - [Kore](https://github.com/xbmc/Kore) - An official remote app for Android
  - [Yatse](https://yatse.tv/) - The Original Kodi Remote app. It is more mature and has many more features.
- [Jellyfin](https://jellyfin.org/) - The Free Software Media System - Server Backend & API
  - [Awesome Jellyfin](https://github.com/awesome-jellyfin/awesome-jellyfin) - A curated list of Jellyfin Plugins and Apps (many even compatible with Emby too)
  - [Jellywatch](https://jellywatch.app/) - The ultimate Android app for managing your Jellyfin media server
  - [JellyCon](https://github.com/jellyfin/jellycon) - Same as for Emby
  - [Jellify](https://github.com/Jellify-Music/App) - Jellify is a free and open source music player for the Jellyfin Media Server on Android/iOS.
  - [Streamyfin](https://streamyfin.app/) - Streamyfin is a user-friendly Jellyfin video streaming client built with Expo. Designed as an alternative to other Jellyfin clients, it aims to offer a smooth and reliable streaming experience.
  - [Fladder](https://github.com/DonutWare/Fladder) - A cross-platform Jellyfin Frontend built on top of Flutter.

### Video Only

- [Kyoo](https://kyoo.zoriya.dev/) - Focused only on Video content. It aims to have a low amount of maintenance needed (no folder structure required nor manual metadata edits). Media not being scanned correctly (even with weird names) is considered a bug.

### Music Only

- [Navidrome](https://www.navidrome.org/) - An open source web-based music collection server and streamer. It gives you freedom to listen to your music collection from any browser or mobile device. It's like your personal Spotify!
- [Koel](https://koel.dev/) - A simple web-based personal audio streaming service written in Vue on the client side and Laravel on the server side. Targeting web developers, Koel embraces some of the more modern web technologies to do its job.
- [Swing Music](https://swingmx.com/) - A fast and beautiful, self-hosted music player for your local audio files. Like a cooler Spotify ... but bring your own music. Just run the app and enjoy your music library in a web browser.
- [Lightweight Music Server (LMS)](https://github.com/epoupon/lms) - A self-hosted music streaming software: access your music collection from anywhere using a web interface!
- [Gonic](https://github.com/sentriz/gonic) - Free-software subsonic server API implementation, supporting its many clients
- [Ampache](https://ampache.org/) - A web based audio/video streaming application and file manager allowing you to access your music & videos from anywhere, using almost any internet enabled device.
- *Sonic - A free, web-based media streamer platform with a specific API. [SubSonic](https://www.subsonic.org) was the original (this went closed source), then LibreSonic was forked, after that [Airsonic](https://github.com/airsonic/airsonic) (abandoned since 2020) and [Airsonic-advanced](https://github.com/airsonic-advanced/airsonic-advanced) (again abandoned since 2020)

### Companion apps

- [Tautulli](https://tautulli.com/) - Tautulli is the best web application to monitor, view analytics, and receive notifications about your Plex Media Server.
- [Tracearr](https://www.tracearr.com/) - Real-time monitoring for Plex, Jellyfin, and Emby servers. Track streams, analyze playback, and detect account sharing from a single dashboard.
- [Autopulse](https://autopulse.dancodes.online/autopulse/) - automated lightweight service that updates media servers like Plex and Jellyfin based on notifications from media organizers like Sonarr and Radarr
- [Medialyze](https://www.medialyze.app/) - Self-hosted media library analysis for large media collections
- [Beets](https://beets.io) - Music library manager and MusicBrainz tagger. Useful to retag files so the media servers show Albums and Compilations right.

### Scrobblers

It is sometimes beneficial to have your listening taste analyzed, by forwarding what music you listen to. This is called scrobbling. The process can be set up in each of the music listening apps/servers. Then the online scrobbler website can list your favourites, lets you explore their catalog, or even recommend to you new similar artists.

If a piece of software only supports the most popular scrobbler, you should use a tool that cross-scrobbles, below are some examples.

#### Music

- [Last.fm](https://www.last.fm/) - The original that started it all, for music
  - [YourLastFM](https://github.com/Gomaink/your_lastfm) - Turn your Last.fm scrobbles into a complete, private dashboard.
- [ListenBrainz](https://listenbrainz.org) - Part of the *Brainz family
- [Libre.fm](https://libre.fm/) - A more private last.fm alternative
- [Koito](https://koito.io/) - A modern, themeable scrobbler that you can use with any program that scrobbles to a custom ListenBrainz URL
- [Maloja](https://github.com/krateng/maloja) - Simple self-hosted music scrobble database to create personal listening statistics. No commits since early 2025, seems abandoned.
- [MultiScrobbler](https://github.com/FoxxMD/multi-scrobbler) - Scrobble plays from multiple sources to multiple clients

#### Movies and TV

- [Trakt](https://trakt.tv) - Track Movies, TVShows watched state back and forth from Apps.
- [SIMKL](https://simkl.com/) - Track TV, Movies, Anime. Supports all services and platforms. A more modern, better alternative.
- [Crosswatch](https://github.com/cenodude/CrossWatch) - Synchronize your data across media servers, media agents and trackers. Keep your movies and shows in sync, no matter where you watch.

## Usage

### Ansible inventory setup

Variables that are shared more widely than this group of Apps are not listed here, but in the more generic README files higher up in the folder structure. Only the variables shared by the Apps of this group are listed below.

1. Add the following variables to the inventory, usually where the Level column says: `all` into `group_vars/all`, a group's name into that group's `group_vars` file, `host` into the host's own entry. Any of them can be set at another level where needed:

    |Name|Level|Mandatory/Optional|Details|
    |----|-----|------------------|-------|

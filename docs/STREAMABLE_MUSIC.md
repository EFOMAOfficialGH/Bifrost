# Owner-curated streamable music

Bifrost streams the app owner's fixed playlist from a separate online host. Tracks are not packaged in the app, and users cannot enter or replace the playlist URL. The owner can update the hosted `playlist.json` and audio files without changing the app, as long as the manifest URL stays the same.

## Important: use music you can share

Only upload original music or audio that you own or are licensed to distribute to Bifrost users. Do not download or extract tracks from YouTube, YouTube Music, Spotify, or other services. A public GitHub Pages site means anyone can access and download the files.

## Free hosting with a separate GitHub Pages repository

For a small hobby playlist with no payment card or extra hosting account, use a separate **public** repository for the playlist and audio. This keeps the music separate from Bifrost's app files. GitHub Pages has a 1 GB published-site limit and a soft 100 GB/month bandwidth limit. It is not an unlimited media CDN; if the app's audience or listening traffic grows, move the files to a host designed for public media delivery.

GitHub Pages is GitHub's static-site hosting: it publishes repository files at a public web address. Pages is **not required by the player itself**; Bifrost needs a public HTTPS URL for the JSON manifest and direct audio files. Raw GitHub file URLs can work technically, but GitHub repositories are not intended to be audio CDNs and can have bandwidth or abuse limits. Also, a public repository's files can already be viewed and downloaded directly from GitHub even when Pages is disabled. Use public hosting only for audio you are permitted to make available to Bifrost users.

### 1. Use the music repository

The public repository for this Bifrost setup is [EFOMAOfficialGH/BifrostMusic](https://github.com/EFOMAOfficialGH/BifrostMusic). It contains the audio under `tracks/` and a root `playlist.json`. For a different app or a fresh setup, create a separate **public** repository; public visibility is needed for free Pages access without user sign-in. Use this structure:

```text
BifrostMusic/
├── playlist.json
└── tracks/
    ├── first-song.mp3
    └── second-song.mp3
```

Use small MP3 files for compatibility. Avoid Git LFS for these files because the Pages site must contain the actual audio objects. Keep the published site below 1 GB and each Git file below GitHub's file-size limit.

### 2. Create the playlist manifest

Start from `hosting/github-pages-music/playlist.example.json` and add only the tracks you have permission to distribute:

```json
{
  "tracks": [
    {
      "title": "First song",
      "artist": "Artist name",
      "url": "tracks/first-song.mp3"
    },
    {
      "title": "Second song",
      "url": "tracks/second-song.mp3"
    }
  ]
}
```

The `url` can be a relative path from the playlist file. Bifrost resolves it against the playlist host. Each track needs a title and URL; artist is optional. There can be up to 250 tracks, and `playlist.json` must be no larger than 1 MB. The app uses direct audio-file URLs, not YouTube or other streaming-service page links.

### 3. Publish with GitHub Pages

GitHub Pages is already enabled for `BifrostMusic` from `main` and the repository root. For another repository, open **Settings → Pages**. Under **Build and deployment**, choose **Deploy from a branch**, select `main` and the repository root, then save. Wait for GitHub Pages to publish the site.

Verify these links open publicly without sign-in:

```text
https://EFOMAOfficialGH.github.io/BifrostMusic/playlist.json
https://EFOMAOfficialGH.github.io/BifrostMusic/tracks/first-song.mp3
```

The exact URL uses the account name and repository name, including the chosen casing. Confirm that the first link returns JSON and that the second plays/downloads the audio file.

### 4. Configure the Bifrost build once

The Bifrost repository already has the GitHub Actions **repository variable** `BIFROST_MUSIC_PLAYLIST_URL` set to the manifest URL below. In another repository or fork, add this variable with the full manifest URL, for example:

```text
https://EFOMAOfficialGH.github.io/BifrostMusic/playlist.json
```

Find this under Bifrost's **Settings → Secrets and variables → Actions → Variables**. It is a public URL, not a secret. Release workflows compile this fixed URL into Android and Windows builds. End users cannot replace it in Settings.

For a local build, pass the URL at build time:

```sh
flutter build apk --release --dart-define=BIFROST_MUSIC_PLAYLIST_URL=https://EFOMAOfficialGH.github.io/BifrostMusic/playlist.json
```

If the build has no valid playlist URL configured, Bifrost disables music playback and shows that the curated playlist is not configured.

### 5. Update music later

To change the curated list, add or remove files in the music repository and update `playlist.json`. Keep the manifest URL unchanged. Bifrost fetches the latest manifest whenever playback starts. Use a new filename when replacing a track so browser/CDN caches do not retain the old file.

## Playback behavior

On Android, the player uses a foreground media service and exposes playback controls through the notification/lock screen and compatible headset controls. Playback can continue while Bifrost is backgrounded, subject to Android notification and battery settings. On Windows, playback continues while the app is minimized or hidden, but ends if the app process exits. In Settings, users retain Play/Pause, Stop, Previous, Next, and Repeat.

## Troubleshooting

- If the playlist does not load, verify Pages is published and the build has the correct `BIFROST_MUSIC_PLAYLIST_URL`.
- If a track fails, open its direct audio URL in a browser and confirm it does not ask for sign-in or return a webpage/HTML error.
- Keep manifest paths and filenames exact, including capitalization.
- If GitHub Pages returns a rate-limit response or the site approaches its bandwidth limit, use a dedicated media host instead.
- On Android 13 and later, allow Bifrost notifications if you want lock-screen/notification controls to appear. Battery restrictions can also affect background playback.

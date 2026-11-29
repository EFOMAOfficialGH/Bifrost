# Streamable music

Bifrost can stream audio from a public playlist URL. The playlist and audio files stay on your hosting service; Bifrost stores only the playlist URL and does not package tracks into the app.

## Prepare the playlist

Host each audio file at a direct, publicly reachable HTTPS URL. A direct link should return the audio file itself, not a web page or a link to a Spotify, YouTube, or similar service. MP3 is a practical format for compatibility across Android and Windows.

Create a UTF-8 JSON file named `playlist.json` in this format:

```json
{
  "tracks": [
    {
      "title": "First song",
      "artist": "Artist name",
      "url": "https://music.example.com/tracks/first-song.mp3"
    },
    {
      "title": "Second song",
      "url": "https://music.example.com/tracks/second-song.mp3"
    }
  ]
}
```

Each track needs a `title` and an absolute HTTP or HTTPS `url`. `artist` is optional. The playlist can contain up to 250 tracks and its JSON file must be 1 MB or smaller. Use URLs that do not require a sign-in, cookies, or secret headers. Anyone who can access a public track URL may be able to listen to or download that track, so only publish music you have the right to share.

## Simple hosting with GitHub Pages

For a small personal playlist, you can use a separate public GitHub repository to keep the music independent from Bifrost's app files:

1. Create a public repository, for example `my-bifrost-music`.
2. Add your audio files under a folder such as `tracks/`, and add `playlist.json` at the repository root. In the JSON, use the GitHub Pages URL for each track, such as `https://YOUR-NAME.github.io/my-bifrost-music/tracks/first-song.mp3`.
3. In that repository, open **Settings → Pages**. Choose deployment from the `main` branch and the repository root, then save. Wait for GitHub Pages to publish the site.
4. Open the published playlist URL in a browser to confirm it shows the JSON, and open one track URL to confirm it returns or plays the audio file.

For larger libraries or frequent streaming, use a storage/static-hosting provider that is designed for serving audio files. Configure it to provide public HTTPS object URLs and put those URLs in the same JSON format. The host needs to allow unauthenticated direct requests; URLs that expire or require browser-only cookies will stop working.

## Connect it in Bifrost

1. Open **Settings → Streamable music**.
2. Paste the direct HTTPS URL for `playlist.json` into **Playlist JSON URL**, then choose **Save playlist**.
3. Switch on **Play playlist**. Bifrost fetches the current JSON playlist and starts the first track.
4. Use the previous, play/pause, stop, and next controls. Turn on **Repeat playlist** to loop the full playlist.

The URL and repeat preference are saved. If music was playing when Bifrost closed, the app tries to resume the playlist at the next launch. Bifrost reloads the playlist when you switch playback on, so edits to the hosted JSON are picked up when you start it again. Playback continues while moving between Bifrost screens. This feature does not add lock-screen/media-notification controls.

## Troubleshooting

- If playback does not start, check that the playlist URL opens without a login and returns valid JSON with a non-empty `tracks` array.
- Make sure every track URL points directly to an audio file. A webpage URL, a private cloud-share page, or a YouTube/Spotify page is not a playable audio stream.
- Try an MP3 file over HTTPS. Hosts should serve the file with an audio content type and support normal streaming requests.
- After changing `playlist.json`, switch playback off and on again in Bifrost to reload it.

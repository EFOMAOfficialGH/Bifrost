import 'package:flutter_test/flutter_test.dart';
import 'package:bifrost/features/music/streamable_music_playlist.dart';

void main() {
  final playlistUri = Uri.parse('https://music.example/playlist.json');

  test('parses absolute tracks and optional artist metadata', () {
    final tracks = StreamMusicTrack.decode('''
      {"tracks":[
        {"title":"First song","artist":"Example artist","url":"https://cdn.example/first.mp3"},
        {"title":"Second song","url":"https://cdn.example/second.mp3"}
      ]}
    ''', baseUri: playlistUri);

    expect(tracks, hasLength(2));
    expect(tracks.first.title, 'First song');
    expect(tracks.first.artist, 'Example artist');
    expect(tracks.first.url.toString(), 'https://cdn.example/first.mp3');
    expect(tracks.last.artist, isNull);
  });

  test('resolves relative track paths against the hosted playlist', () {
    final tracks = StreamMusicTrack.decode('''
      {"tracks":[
      {"title":"Relative song","url":"tracks/relative.mp3"},
      {"title":"Root-relative song","url":"/tracks/root.mp3"},
      {"title":"Space song","url":"tracks/Fullmetal Alchemist Brotherhood - Opening 1.mp3"}
      ]}
    ''', baseUri: playlistUri);

    expect(tracks.map((track) => track.url.toString()), [
      'https://music.example/tracks/relative.mp3',
      'https://music.example/tracks/root.mp3',
      'https://music.example/tracks/Fullmetal%20Alchemist%20Brotherhood%20-%20Opening%201.mp3',
    ]);
  });

  test('rejects empty playlists and non-HTTP audio URLs', () {
    expect(
      () => StreamMusicTrack.decode('{"tracks":[]}', baseUri: playlistUri),
      throwsFormatException,
    );
    expect(
      () => StreamMusicTrack.decode(
        '{"tracks":[{"title":"Track","url":"file:///song.mp3"}]}',
        baseUri: playlistUri,
      ),
      throwsFormatException,
    );
    expect(
      () => StreamMusicTrack.decode(
        '{"tracks":[{"title":"Track","url":"https://user:pass@cdn.example/song.mp3"}]}',
        baseUri: playlistUri,
      ),
      throwsFormatException,
    );
  });
}

import 'package:flutter_test/flutter_test.dart';
import 'package:bifrost/features/music/streamable_music_playlist.dart';

void main() {
  test('parses tracks and optional artist metadata', () {
    final tracks = StreamMusicTrack.decode('''
      {"tracks":[
        {"title":"First song","artist":"Example artist","url":"https://cdn.example/first.mp3"},
        {"title":"Second song","url":"https://cdn.example/second.mp3"}
      ]}
    ''');

    expect(tracks, hasLength(2));
    expect(tracks.first.title, 'First song');
    expect(tracks.first.artist, 'Example artist');
    expect(tracks.first.url.toString(), 'https://cdn.example/first.mp3');
    expect(tracks.last.artist, isNull);
  });

  test('rejects empty playlists and non-HTTP audio URLs', () {
    expect(
      () => StreamMusicTrack.decode('{"tracks":[]}'),
      throwsFormatException,
    );
    expect(
      () => StreamMusicTrack.decode(
        '{"tracks":[{"title":"Track","url":"file:///song.mp3"}]}',
      ),
      throwsFormatException,
    );
  });
}

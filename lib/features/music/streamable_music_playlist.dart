import 'dart:convert';

class StreamMusicTrack {
  const StreamMusicTrack({
    required this.title,
    required this.url,
    this.artist,
  });

  final String title;
  final Uri url;
  final String? artist;

  static List<StreamMusicTrack> decode(String source) {
    final decoded = jsonDecode(source);
    if (decoded is! Map<String, dynamic>) {
      throw const FormatException('Playlist must be a JSON object.');
    }
    final rawTracks = decoded['tracks'];
    if (rawTracks is! List || rawTracks.isEmpty) {
      throw const FormatException('Playlist must contain a non-empty tracks list.');
    }
    if (rawTracks.length > 250) {
      throw const FormatException('Playlist cannot contain more than 250 tracks.');
    }

    return rawTracks.map((value) {
      if (value is! Map<String, dynamic>) {
        throw const FormatException('Each playlist track must be an object.');
      }
      final title = (value['title'] as String?)?.trim() ?? '';
      final rawUrl = (value['url'] as String?)?.trim() ?? '';
      final artist = (value['artist'] as String?)?.trim();
      final url = Uri.tryParse(rawUrl);
      if (title.isEmpty || url == null || !url.hasAuthority ||
          !const {'http', 'https'}.contains(url.scheme.toLowerCase()) ||
          url.userInfo.isNotEmpty) {
        throw const FormatException(
          'Each track needs a title and a public HTTP or HTTPS audio URL.',
        );
      }
      return StreamMusicTrack(
        title: title,
        url: url,
        artist: artist == null || artist.isEmpty ? null : artist,
      );
    }).toList(growable: false);
  }
}

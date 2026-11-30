import 'dart:async';
import 'dart:convert';
import 'dart:io';
import 'dart:typed_data';

import 'package:audio_service/audio_service.dart' show MediaItem;
import 'package:flutter/foundation.dart';
import 'package:just_audio/just_audio.dart';

import '../../core/storage/app_storage.dart';
import 'streamable_music_config.dart';
import 'streamable_music_playlist.dart';

class StreamableMusicService extends ChangeNotifier {
  StreamableMusicService._() {
    _player.playerStateStream.listen((_) => notifyListeners());
    _player.currentIndexStream.listen((_) => notifyListeners());
    _player.loopModeStream.listen((_) => notifyListeners());
    _player.errorStream.listen((error) {
      _error = 'Audio playback failed: ${error.message}';
      notifyListeners();
    });
  }

  static final instance = StreamableMusicService._();
  static const _maximumPlaylistBytes = 1024 * 1024;
  final AudioPlayer _player = AudioPlayer();
  final HttpClient _httpClient = HttpClient()
    ..connectionTimeout = const Duration(seconds: 15)
    ..userAgent = streamMusicUserAgent;
  List<StreamMusicTrack> _tracks = const [];
  String? _error;
  bool _enabled = false;
  bool _repeatAll = false;
  bool _loading = false;
  bool _initialized = false;

  AudioPlayer get player => _player;
  List<StreamMusicTrack> get tracks => List.unmodifiable(_tracks);
  String? get error => _error;
  bool get enabled => _enabled;
  bool get repeatAll => _repeatAll;
  bool get loading => _loading;
  Uri? get playlistUri {
    final uri = Uri.tryParse(ownerMusicPlaylistUrl.trim());
    if (uri == null ||
        !uri.hasAuthority ||
        !const {'http', 'https'}.contains(uri.scheme.toLowerCase()) ||
        uri.userInfo.isNotEmpty) {
      return null;
    }
    return uri;
  }

  bool get playlistConfigured => playlistUri != null;

  StreamMusicTrack? get currentTrack {
    final index = _player.currentIndex;
    if (index == null || index < 0 || index >= _tracks.length) return null;
    return _tracks[index];
  }

  Future<void> initialize() async {
    if (_initialized) return;
    _initialized = true;
    _enabled = await AppStorage.instance.streamMusicEnabled();
    _repeatAll = await AppStorage.instance.streamMusicRepeatAll();
    await _player.setLoopMode(_repeatAll ? LoopMode.all : LoopMode.off);
    if (_enabled && playlistConfigured) {
      try {
        await _loadAndPlay(persistEnabled: false);
      } catch (_) {
        _enabled = false;
        await AppStorage.instance.setStreamMusicEnabled(false);
      }
    } else if (_enabled) {
      _enabled = false;
      await AppStorage.instance.setStreamMusicEnabled(false);
    }
    notifyListeners();
  }

  Future<void> setEnabled(bool enabled) async {
    _error = null;
    if (!enabled) {
      _enabled = false;
      await AppStorage.instance.setStreamMusicEnabled(false);
      try {
        await _player.stop();
      } finally {
        notifyListeners();
      }
      return;
    }
    if (!playlistConfigured) {
      throw StateError(
        'The curated playlist is not configured for this build.',
      );
    }
    await _loadAndPlay(persistEnabled: true);
  }

  Future<void> _loadAndPlay({required bool persistEnabled}) async {
    final sourceUri = playlistUri;
    if (sourceUri == null) {
      throw StateError(
        'The curated playlist is not configured for this build.',
      );
    }
    _loading = true;
    _error = null;
    notifyListeners();
    try {
      final request = await _httpClient
          .getUrl(sourceUri)
          .timeout(const Duration(seconds: 20));
      request.headers
        ..set(HttpHeaders.acceptHeader, 'application/json')
        ..set(HttpHeaders.userAgentHeader, streamMusicUserAgent);
      final response = await request.close().timeout(
        const Duration(seconds: 20),
      );
      if (response.statusCode < 200 || response.statusCode >= 300) {
        throw HttpException(
          'Playlist server returned HTTP ${response.statusCode}.',
          uri: sourceUri,
        );
      }
      final bytes = BytesBuilder(copy: false);
      var byteCount = 0;
      await for (final chunk in response) {
        byteCount += chunk.length;
        if (byteCount > _maximumPlaylistBytes) {
          throw const FormatException('Playlist JSON must be 1 MB or smaller.');
        }
        bytes.add(chunk);
      }
      final tracks = StreamMusicTrack.decode(
        utf8.decode(bytes.takeBytes()),
        baseUri: sourceUri,
      );
      await _player.setLoopMode(_repeatAll ? LoopMode.all : LoopMode.off);
      await _player.setAudioSources(
        tracks
            .map(
              (track) => AudioSource.uri(
                track.url,
                headers: const {'User-Agent': streamMusicUserAgent},
                tag: MediaItem(
                  id: track.url.toString(),
                  title: track.title,
                  artist: track.artist,
                  album: 'Bifrost curated playlist',
                ),
              ),
            )
            .toList(growable: false),
        initialIndex: 0,
        initialPosition: Duration.zero,
      );
      _tracks = tracks;
      _enabled = true;
      _error = null;
      if (persistEnabled) {
        await AppStorage.instance.setStreamMusicEnabled(true);
      }
      notifyListeners();
      _startPlayback();
    } catch (error) {
      _enabled = false;
      _error = error.toString().replaceFirst('Exception: ', '');
      if (persistEnabled) {
        await AppStorage.instance.setStreamMusicEnabled(false);
      }
      notifyListeners();
      rethrow;
    } finally {
      _loading = false;
      notifyListeners();
    }
  }

  Future<void> togglePlayPause() async {
    if (_player.playing) {
      await _player.pause();
    } else if (_tracks.isEmpty) {
      await setEnabled(true);
    } else {
      _enabled = true;
      await AppStorage.instance.setStreamMusicEnabled(true);
      notifyListeners();
      _startPlayback();
    }
  }

  void _startPlayback() {
    unawaited(
      _player.play().catchError((Object error) {
        _error = 'Audio playback failed: $error';
        notifyListeners();
      }),
    );
  }

  Future<void> stop() => setEnabled(false);

  Future<void> skipNext() async {
    final index = _player.currentIndex;
    if (index == null || _tracks.length < 2) return;
    final next = index + 1;
    if (next < _tracks.length) {
      await _player.seek(Duration.zero, index: next);
    } else if (_repeatAll) {
      await _player.seek(Duration.zero, index: 0);
    }
  }

  Future<void> skipPrevious() async {
    final index = _player.currentIndex;
    if (index == null || _tracks.length < 2) return;
    if (_player.position > const Duration(seconds: 3)) {
      await _player.seek(Duration.zero);
    } else if (index > 0) {
      await _player.seek(Duration.zero, index: index - 1);
    } else if (_repeatAll) {
      await _player.seek(Duration.zero, index: _tracks.length - 1);
    } else {
      await _player.seek(Duration.zero);
    }
  }

  Future<void> setRepeatAll(bool enabled) async {
    _repeatAll = enabled;
    await AppStorage.instance.setStreamMusicRepeatAll(enabled);
    await _player.setLoopMode(enabled ? LoopMode.all : LoopMode.off);
    notifyListeners();
  }
}

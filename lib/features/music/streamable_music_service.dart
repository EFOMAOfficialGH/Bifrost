import 'dart:async';
import 'dart:convert';
import 'dart:io';

import 'package:flutter/foundation.dart';
import 'package:just_audio/just_audio.dart';

import '../../core/storage/app_storage.dart';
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
    ..connectionTimeout = const Duration(seconds: 15);
  List<StreamMusicTrack> _tracks = const [];
  String _playlistUrl = '';
  String? _error;
  bool _enabled = false;
  bool _repeatAll = false;
  bool _loading = false;
  bool _initialized = false;

  AudioPlayer get player => _player;
  List<StreamMusicTrack> get tracks => List.unmodifiable(_tracks);
  String get playlistUrl => _playlistUrl;
  String? get error => _error;
  bool get enabled => _enabled;
  bool get repeatAll => _repeatAll;
  bool get loading => _loading;
  StreamMusicTrack? get currentTrack {
    final index = _player.currentIndex;
    if (index == null || index < 0 || index >= _tracks.length) return null;
    return _tracks[index];
  }

  Future<void> initialize() async {
    if (_initialized) return;
    _initialized = true;
    _playlistUrl = await AppStorage.instance.streamMusicPlaylistUrl();
    _enabled = await AppStorage.instance.streamMusicEnabled();
    _repeatAll = await AppStorage.instance.streamMusicRepeatAll();
    await _player.setLoopMode(_repeatAll ? LoopMode.all : LoopMode.off);
    notifyListeners();
    if (_enabled && _playlistUrl.isNotEmpty) {
      try {
        await _loadAndPlay(persistEnabled: false);
      } catch (_) {
        _enabled = false;
        await AppStorage.instance.setStreamMusicEnabled(false);
        notifyListeners();
      }
    } else if (_enabled) {
      _enabled = false;
      await AppStorage.instance.setStreamMusicEnabled(false);
      notifyListeners();
    }
  }

  Future<void> savePlaylistUrl(String value) async {
    final normalized = value.trim();
    if (normalized.isNotEmpty) {
      final uri = Uri.tryParse(normalized);
      if (uri == null || !uri.hasAuthority ||
          !const {'http', 'https'}.contains(uri.scheme.toLowerCase()) ||
          uri.userInfo.isNotEmpty) {
        throw const FormatException(
          'Playlist URL must be a valid HTTP or HTTPS URL.',
        );
      }
    }
    if (_enabled) await setEnabled(false);
    _playlistUrl = normalized;
    _error = null;
    await AppStorage.instance.setStreamMusicPlaylistUrl(normalized);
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
    if (_playlistUrl.trim().isEmpty) {
      throw StateError('Save a playlist URL first.');
    }
    await _loadAndPlay(persistEnabled: true);
  }

  Future<void> _loadAndPlay({required bool persistEnabled}) async {
    _loading = true;
    _error = null;
    notifyListeners();
    try {
      final playlistUri = Uri.parse(_playlistUrl);
      final request = await _httpClient.getUrl(playlistUri).timeout(
        const Duration(seconds: 20),
      );
      request.headers.set(HttpHeaders.acceptHeader, 'application/json');
      final response = await request.close().timeout(
        const Duration(seconds: 20),
      );
      if (response.statusCode < 200 || response.statusCode >= 300) {
        throw HttpException(
          'Playlist server returned HTTP ${response.statusCode}.',
          uri: playlistUri,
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
      final tracks = StreamMusicTrack.decode(utf8.decode(bytes.takeBytes()));
      await _player.setLoopMode(_repeatAll ? LoopMode.all : LoopMode.off);
      await _player.setAudioSources(
        tracks
            .map((track) => AudioSource.uri(track.url))
            .toList(growable: false),
        initialIndex: 0,
        initialPosition: Duration.zero,
        useLazyPreparation: true,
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

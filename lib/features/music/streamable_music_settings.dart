import 'package:flutter/material.dart' hide Text;

import '../../core/localization/app_localizations.dart';
import '../../core/localization/localized_text.dart';
import 'streamable_music_service.dart';

class StreamableMusicSettingsCard extends StatefulWidget {
  const StreamableMusicSettingsCard({super.key});

  @override
  State<StreamableMusicSettingsCard> createState() =>
      _StreamableMusicSettingsCardState();
}

class _StreamableMusicSettingsCardState
    extends State<StreamableMusicSettingsCard> {
  final StreamableMusicService _music = StreamableMusicService.instance;

  @override
  void initState() {
    super.initState();
    _music.addListener(_onMusicChanged);
  }

  @override
  void dispose() {
    _music.removeListener(_onMusicChanged);
    super.dispose();
  }

  void _onMusicChanged() {
    if (mounted) setState(() {});
  }

  Future<void> _setPlayback(bool enabled) async {
    try {
      await _music.setEnabled(enabled);
    } catch (error) {
      _showError(error);
    }
  }

  Future<void> _togglePlayback() async {
    try {
      await _music.togglePlayPause();
    } catch (error) {
      _showError(error);
    }
  }

  Future<void> _setRepeat(bool enabled) async {
    try {
      await _music.setRepeatAll(enabled);
    } catch (error) {
      _showError(error);
    }
  }

  void _showError(Object error) {
    if (!mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text(error.toString().replaceFirst('Bad state: ', ''))),
    );
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final currentTrack = _music.currentTrack;
    final hasPlaylist = _music.tracks.isNotEmpty;
    final state = _music.player.playerState;
    final canSkip = _music.tracks.length > 1 && !_music.loading;
    final trackLabel = currentTrack == null
        ? AppLocalizations.translate(context, 'No track playing')
        : currentTrack.artist == null
        ? currentTrack.title
        : '${currentTrack.title} — ${currentTrack.artist}';
    final playbackSubtitle = _music.loading
        ? AppLocalizations.translate(context, 'Loading playlist…')
        : !_music.playlistConfigured
        ? AppLocalizations.translate(
            context,
            'The curated playlist is not configured in this build.',
          )
        : _music.enabled
        ? AppLocalizations.translate(context, 'Streaming')
        : AppLocalizations.translate(context, 'Off');

    return Card(
      child: Padding(
        padding: const EdgeInsets.fromLTRB(16, 8, 16, 16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const ListTile(
              contentPadding: EdgeInsets.zero,
              leading: Icon(Icons.graphic_eq_outlined),
              title: Text('Streamable music'),
              subtitle: Text(
                'Play the app-curated playlist. Audio streams online and is not bundled with Bifrost.',
              ),
            ),
            SwitchListTile.adaptive(
              contentPadding: EdgeInsets.zero,
              value: _music.enabled,
              onChanged: _music.loading || !_music.playlistConfigured
                  ? null
                  : _setPlayback,
              title: const Text('Play playlist'),
              subtitle: Text(playbackSubtitle),
              secondary: _music.loading
                  ? const SizedBox(
                      width: 22,
                      height: 22,
                      child: CircularProgressIndicator(strokeWidth: 2),
                    )
                  : const Icon(Icons.music_note_outlined),
            ),
            SwitchListTile.adaptive(
              contentPadding: EdgeInsets.zero,
              value: _music.repeatAll,
              onChanged: _setRepeat,
              title: const Text('Repeat playlist'),
              secondary: const Icon(Icons.repeat),
            ),
            const SizedBox(height: 4),
            Row(
              children: [
                Expanded(
                  child: Text(
                    trackLabel,
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                    style: theme.textTheme.titleSmall,
                  ),
                ),
                IconButton(
                  tooltip: AppLocalizations.translate(
                    context,
                    'Previous track',
                  ),
                  onPressed: canSkip ? _music.skipPrevious : null,
                  icon: const Icon(Icons.skip_previous),
                ),
                IconButton.filledTonal(
                  tooltip: AppLocalizations.translate(
                    context,
                    state.playing ? 'Pause' : 'Play',
                  ),
                  onPressed: _music.loading || !_music.playlistConfigured
                      ? null
                      : _togglePlayback,
                  icon: Icon(state.playing ? Icons.pause : Icons.play_arrow),
                ),
                IconButton(
                  tooltip: AppLocalizations.translate(context, 'Stop'),
                  onPressed: _music.enabled || hasPlaylist ? _music.stop : null,
                  icon: const Icon(Icons.stop),
                ),
                IconButton(
                  tooltip: AppLocalizations.translate(context, 'Next track'),
                  onPressed: canSkip ? _music.skipNext : null,
                  icon: const Icon(Icons.skip_next),
                ),
              ],
            ),
            if (_music.error != null) ...[
              const SizedBox(height: 4),
              Text(
                _music.error!,
                style: theme.textTheme.bodySmall?.copyWith(
                  color: theme.colorScheme.error,
                ),
              ),
            ],
          ],
        ),
      ),
    );
  }
}

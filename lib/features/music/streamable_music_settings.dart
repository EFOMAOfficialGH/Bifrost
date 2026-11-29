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
  late final TextEditingController _playlistController;
  bool _urlEdited = false;

  @override
  void initState() {
    super.initState();
    _playlistController = TextEditingController(text: _music.playlistUrl);
    _music.addListener(_onMusicChanged);
  }

  @override
  void dispose() {
    _music.removeListener(_onMusicChanged);
    _playlistController.dispose();
    super.dispose();
  }

  void _onMusicChanged() {
    if (!mounted) return;
    if (!_urlEdited && _playlistController.text != _music.playlistUrl) {
      _playlistController.text = _music.playlistUrl;
    }
    setState(() {});
  }

  Future<void> _savePlaylist() async {
    try {
      await _music.savePlaylistUrl(_playlistController.text);
      _urlEdited = false;
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Playlist saved.')),
      );
    } catch (error) {
      _showError(error);
    }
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
        ? 'No track playing'
        : currentTrack.artist == null
        ? currentTrack.title
        : '${currentTrack.title} — ${currentTrack.artist}';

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
                'Play a playlist hosted online. Music is not bundled with the app.',
              ),
            ),
            TextField(
              controller: _playlistController,
              keyboardType: TextInputType.url,
              textDirection: TextDirection.ltr,
              textInputAction: TextInputAction.done,
              onSubmitted: (_) => _savePlaylist(),
              onChanged: (_) => _urlEdited = true,
              decoration: InputDecoration(
                labelText: AppLocalizations.translate(context, 'Playlist JSON URL'),
                hintText: AppLocalizations.translate(
                  context,
                  'Paste the public HTTPS link to your playlist.json',
                ),
                prefixIcon: const Icon(Icons.link),
                border: OutlineInputBorder(),
              ),
            ),
            const SizedBox(height: 8),
            Align(
              alignment: AlignmentDirectional.centerEnd,
              child: OutlinedButton.icon(
                onPressed: _music.loading ? null : _savePlaylist,
                icon: const Icon(Icons.save_outlined),
                label: const Text('Save playlist'),
              ),
            ),
            const Divider(height: 24),
            SwitchListTile.adaptive(
              contentPadding: EdgeInsets.zero,
              value: _music.enabled,
              onChanged: _music.loading ? null : _setPlayback,
              title: const Text('Play playlist'),
              subtitle: Text(
                _music.loading
                    ? 'Loading playlist…'
                    : _music.enabled
                    ? 'Streaming'
                    : 'Off',
              ),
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
                  tooltip: AppLocalizations.translate(context, 'Previous track'),
                  onPressed: canSkip ? _music.skipPrevious : null,
                  icon: const Icon(Icons.skip_previous),
                ),
                IconButton.filledTonal(
                  tooltip: AppLocalizations.translate(
                    context,
                    state.playing ? 'Pause' : 'Play',
                  ),
                  onPressed: _music.loading ? null : _togglePlayback,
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

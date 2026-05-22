import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../provider/app_provider.dart';

class NowPlayingBar extends StatelessWidget {
  const NowPlayingBar({super.key});

  @override
  Widget build(BuildContext context) {
    return Consumer<AppProvider>(
      builder: (context, provider, _) {
        final song = provider.currentSong;
        final video = provider.currentVideo;

        if (song == null && video == null) return const SizedBox.shrink();

        final title = song?.title ?? video?.title ?? '';
        final artist = song?.artistName ?? video?.artistName ?? '';
        final isAudio = song != null;

        return GestureDetector(
          onTap: () {
            if (isAudio) {
              _showAudioPlayer(context, provider);
            }
          },
          child: Container(
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
            decoration: BoxDecoration(
              color: Theme.of(context).colorScheme.surface,
              boxShadow: [
                BoxShadow(
                  color: Colors.black.withValues(alpha: 0.1),
                  blurRadius: 4,
                  offset: const Offset(0, -2),
                ),
              ],
            ),
            child: SafeArea(
              top: false,
              child: Row(
                children: [
                  Container(
                    width: 40,
                    height: 40,
                    decoration: BoxDecoration(
                      borderRadius: BorderRadius.circular(8),
                      color: Theme.of(context).colorScheme.primary.withValues(alpha: 0.2),
                    ),
                    child: Icon(
                      isAudio ? Icons.music_note : Icons.videocam,
                      color: Theme.of(context).colorScheme.primary,
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Text(
                          title,
                          style: Theme.of(context).textTheme.titleSmall,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                        ),
                        Text(
                          artist,
                          style: Theme.of(context).textTheme.bodySmall,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                        ),
                      ],
                    ),
                  ),
                  IconButton(
                    icon: Icon(
                      isAudio
                          ? (provider.audioEngine.isPlaying
                              ? Icons.pause
                              : Icons.play_arrow)
                          : Icons.stop,
                    ),
                    onPressed: () {
                      if (isAudio) {
                        if (provider.audioEngine.isPlaying) {
                          provider.audioEngine.pause();
                        } else {
                          provider.audioEngine.play();
                        }
                      } else {
                        provider.stopCurrentPlayback();
                      }
                    },
                  ),
                  if (isAudio)
                    IconButton(
                      icon: const Icon(Icons.close),
                      onPressed: () => provider.stopCurrentPlayback(),
                    ),
                ],
              ),
            ),
          ),
        );
      },
    );
  }

  void _showAudioPlayer(BuildContext context, AppProvider provider) {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      builder: (_) => _AudioPlayerSheet(provider: provider),
    );
  }
}

class _AudioPlayerSheet extends StatefulWidget {
  final AppProvider provider;
  const _AudioPlayerSheet({required this.provider});

  @override
  State<_AudioPlayerSheet> createState() => _AudioPlayerSheetState();
}

class _AudioPlayerSheetState extends State<_AudioPlayerSheet> {
  @override
  void initState() {
    super.initState();
    widget.provider.audioEngine.positionStream.listen((_) {
      if (mounted) setState(() {});
    });
    widget.provider.audioEngine.durationStream.listen((_) {
      if (mounted) setState(() {});
    });
  }

  @override
  Widget build(BuildContext context) {
    final song = widget.provider.currentSong;
    if (song == null) return const SizedBox.shrink();

    final duration = widget.provider.audioEngine.duration;
    final position = widget.provider.audioEngine.position;
    final progress = duration.inMilliseconds > 0
        ? position.inMilliseconds / duration.inMilliseconds
        : 0.0;

    return Container(
      padding: const EdgeInsets.all(24),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Container(
            width: 40,
            height: 4,
            decoration: BoxDecoration(
              color: Colors.grey[300],
              borderRadius: BorderRadius.circular(2),
            ),
          ),
          const SizedBox(height: 24),
          Container(
            width: 200,
            height: 200,
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(16),
              color: Theme.of(context).colorScheme.primary.withValues(alpha: 0.1),
            ),
            child: Icon(Icons.music_note, size: 80, color: Theme.of(context).colorScheme.primary),
          ),
          const SizedBox(height: 24),
          Text(song.title, style: Theme.of(context).textTheme.headlineSmall),
          const SizedBox(height: 8),
          Text(song.artistName, style: Theme.of(context).textTheme.bodyLarge),
          const SizedBox(height: 24),
          Slider(
            value: progress.clamp(0.0, 1.0),
            onChanged: (value) {
              final pos = Duration(milliseconds: (value * duration.inMilliseconds).round());
              widget.provider.audioEngine.seek(pos);
            },
          ),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(_formatDuration(position)),
              Text(_formatDuration(duration)),
            ],
          ),
          const SizedBox(height: 16),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceEvenly,
            children: [
              IconButton(
                icon: const Icon(Icons.skip_previous, size: 36),
                onPressed: widget.provider.audioEngine.hasPrevious
                    ? () => widget.provider.audioEngine.previous()
                    : null,
              ),
              IconButton(
                icon: Icon(
                  widget.provider.audioEngine.isPlaying ? Icons.pause_circle_filled : Icons.play_circle_filled,
                  size: 64,
                  color: Theme.of(context).colorScheme.primary,
                ),
                onPressed: () {
                  if (widget.provider.audioEngine.isPlaying) {
                    widget.provider.audioEngine.pause();
                  } else {
                    widget.provider.audioEngine.play();
                  }
                },
              ),
              IconButton(
                icon: const Icon(Icons.skip_next, size: 36),
                onPressed: widget.provider.audioEngine.hasNext
                    ? () => widget.provider.audioEngine.next()
                    : null,
              ),
            ],
          ),
          const SizedBox(height: 16),
        ],
      ),
    );
  }

  String _formatDuration(Duration d) {
    final min = d.inMinutes.remainder(60).toString().padLeft(2, '0');
    final sec = d.inSeconds.remainder(60).toString().padLeft(2, '0');
    return '$min:$sec';
  }
}

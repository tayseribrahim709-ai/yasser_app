import 'dart:io' as io;
import 'package:flutter/material.dart';
import 'package:cached_network_image/cached_network_image.dart';
import '../../data/models/song.dart';

class SongTile extends StatelessWidget {
  final Song song;
  final VoidCallback? onTap;
  final VoidCallback? onPlay;
  final bool isPlaying;
  final Widget? trailing;

  const SongTile({
    super.key,
    required this.song,
    this.onTap,
    this.onPlay,
    this.isPlaying = false,
    this.trailing,
  });

  @override
  Widget build(BuildContext context) {
    return ListTile(
      leading: ClipRRect(
        borderRadius: BorderRadius.circular(8),
        child: _buildAlbumArt(context),
      ),
      title: Text(
        song.title,
        style: TextStyle(
          fontWeight: isPlaying ? FontWeight.bold : FontWeight.normal,
          color: isPlaying ? Theme.of(context).colorScheme.primary : null,
        ),
        maxLines: 1,
        overflow: TextOverflow.ellipsis,
      ),
      subtitle: Text(
        song.artistName,
        maxLines: 1,
        overflow: TextOverflow.ellipsis,
      ),
      trailing: trailing ?? IconButton(
        icon: Icon(isPlaying ? Icons.equalizer : Icons.play_arrow),
        color: isPlaying ? Theme.of(context).colorScheme.primary : null,
        onPressed: onPlay,
      ),
      onTap: onTap,
    );
  }

  Widget _buildAlbumArt(BuildContext context) {
    if (song.albumArt != null && song.albumArt!.startsWith('http')) {
      return CachedNetworkImage(
        imageUrl: song.albumArt!,
        width: 48,
        height: 48,
        fit: BoxFit.cover,
        placeholder: (_, __) => _placeholderIcon(),
        errorWidget: (_, __, ___) => _placeholderIcon(),
      );
    }
    if (song.albumArt != null) {
      return Image.file(
        io.File(song.albumArt!),
        width: 48,
        height: 48,
        fit: BoxFit.cover,
        errorBuilder: (_, __, ___) => _placeholderIcon(),
      );
    }
    return _placeholderIcon();
  }

  Widget _placeholderIcon() {
    return Container(
      width: 48,
      height: 48,
      color: Colors.grey[300],
      child: const Icon(Icons.music_note, color: Colors.grey),
    );
  }
}

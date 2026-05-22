import 'dart:io' as io;
import 'package:audio_metadata_reader/audio_metadata_reader.dart';

class MetadataResult {
  final String title;
  final String? artist;
  final String? album;
  final String? genre;
  final int durationMs;
  final String? albumArtPath;

  MetadataResult({
    required this.title,
    this.artist,
    this.album,
    this.genre,
    this.durationMs = 0,
    this.albumArtPath,
  });
}

class MetadataReader {
  Future<MetadataResult?> readAudioMetadata(String filePath) async {
    try {
      final file = io.File(filePath);
      if (!await file.exists()) return null;

      final metadata = readMetadata(file, getImage: true);

      String title = metadata.title ?? file.path.split(io.Platform.pathSeparator).last;
      if (title.contains('.')) {
        title = title.substring(0, title.lastIndexOf('.'));
      }

      String? albumArtPath;
      if (metadata.pictures.isNotEmpty) {
        final pic = metadata.pictures.first;
        final tempDir = io.Directory.systemTemp;
        final artFile = io.File('${tempDir.path}/album_art_${DateTime.now().millisecondsSinceEpoch}.jpg');
        await artFile.writeAsBytes(pic.bytes);
        albumArtPath = artFile.path;
      }

      return MetadataResult(
        title: title,
        artist: metadata.artist,
        album: metadata.album,
        genre: metadata.genres.isNotEmpty ? metadata.genres.first : null,
        durationMs: metadata.duration?.inMilliseconds ?? 0,
        albumArtPath: albumArtPath,
      );
    } catch (_) {
      return null;
    }
  }

  Future<String?> extractAlbumArt(String filePath) async {
    try {
      final file = io.File(filePath);
      if (!await file.exists()) return null;

      final metadata = readMetadata(file, getImage: true);

      if (metadata.pictures.isNotEmpty) {
        final pic = metadata.pictures.first;
        final tempDir = io.Directory.systemTemp;
        final artFile = io.File('${tempDir.path}/album_art_${DateTime.now().millisecondsSinceEpoch}.jpg');
        await artFile.writeAsBytes(pic.bytes);
        return artFile.path;
      }
      return null;
    } catch (_) {
      return null;
    }
  }

  Future<Map<String, dynamic>> readVideoMetadata(String filePath) async {
    final file = io.File(filePath);
    final size = await file.length();
    final name = file.path.split(io.Platform.pathSeparator).last;

    String title = name;
    if (title.contains('.')) {
      title = title.substring(0, title.lastIndexOf('.'));
    }

    return {
      'title': title,
      'sizeBytes': size,
      'filePath': filePath,
    };
  }
}

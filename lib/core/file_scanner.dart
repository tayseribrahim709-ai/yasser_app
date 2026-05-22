import 'dart:io' as io;
import 'package:path_provider/path_provider.dart';

class FileScannerResult {
  final List<io.FileSystemEntity> audioFiles;
  final List<io.FileSystemEntity> videoFiles;

  FileScannerResult({
    required this.audioFiles,
    required this.videoFiles,
  });
}

class FileScanner {
  static const List<String> audioExtensions = ['.mp3', '.wav', '.flac', '.aac', '.ogg', '.m4a', '.wma'];
  static const List<String> videoExtensions = ['.mp4', '.mkv', '.avi', '.mov', '.wmv', '.flv', '.webm'];

  Future<FileScannerResult> scanDevice() async {
    final List<io.FileSystemEntity> audioFiles = [];
    final List<io.FileSystemEntity> videoFiles = [];

    final directories = await _getSearchDirectories();

    for (final dir in directories) {
      if (await dir.exists()) {
        await _scanDirectory(dir, audioFiles, videoFiles);
      }
    }

    return FileScannerResult(audioFiles: audioFiles, videoFiles: videoFiles);
  }

  Future<List<io.Directory>> _getSearchDirectories() async {
    final List<io.Directory> dirs = [];

    final appDocDir = await getApplicationDocumentsDirectory();
    dirs.add(appDocDir);

    final tempDir = await getTemporaryDirectory();
    dirs.add(tempDir);

    if (io.Platform.isAndroid) {
      dirs.add(io.Directory('/storage/emulated/0/Music'));
      dirs.add(io.Directory('/storage/emulated/0/Download'));
      dirs.add(io.Directory('/storage/emulated/0/Video'));
      dirs.add(io.Directory('/storage/emulated/0/Movies'));
    }

    if (io.Platform.isWindows) {
      final music = io.Directory('${io.Platform.environment['USERPROFILE']}\\Music');
      final videos = io.Directory('${io.Platform.environment['USERPROFILE']}\\Videos');
      final downloads = io.Directory('${io.Platform.environment['USERPROFILE']}\\Downloads');
      if (await music.exists()) dirs.add(music);
      if (await videos.exists()) dirs.add(videos);
      if (await downloads.exists()) dirs.add(downloads);
    }

    return dirs;
  }

  Future<void> _scanDirectory(
    io.Directory dir,
    List<io.FileSystemEntity> audioFiles,
    List<io.FileSystemEntity> videoFiles,
  ) async {
    try {
      await for (final entity in dir.list(recursive: true, followLinks: false)) {
        if (entity is io.File) {
          final ext = entity.path.toLowerCase().split('.').last;
          final dotExt = '.$ext';

          if (audioExtensions.contains(dotExt)) {
            audioFiles.add(entity);
          } else if (videoExtensions.contains(dotExt)) {
            videoFiles.add(entity);
          }
        }
      }
    } catch (_) {}
  }

  Future<List<io.FileSystemEntity>> scanAudioFiles() async {
    final result = await scanDevice();
    return result.audioFiles;
  }

  Future<List<io.FileSystemEntity>> scanVideoFiles() async {
    final result = await scanDevice();
    return result.videoFiles;
  }
}

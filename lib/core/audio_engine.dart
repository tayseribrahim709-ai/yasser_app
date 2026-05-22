import 'package:just_audio/just_audio.dart';

class AudioEngine {
  final AudioPlayer _player = AudioPlayer();
  Duration _duration = Duration.zero;
  Duration _position = Duration.zero;

  AudioPlayer get player => _player;
  Duration get duration => _duration;
  Duration get position => _position;

  Stream<Duration> get positionStream => _player.positionStream;
  Stream<Duration?> get durationStream => _player.durationStream;
  Stream<PlayerState> get playerStateStream => _player.playerStateStream;
  Stream<SequenceState?> get sequenceStream => _player.sequenceStateStream;

  Future<void> play() async => await _player.play();
  Future<void> pause() async => await _player.pause();
  Future<void> stop() async {
    await _player.stop();
    _position = Duration.zero;
  }

  Future<void> seek(Duration position) async {
    await _player.seek(position);
  }

  Future<Duration> getDuration() async {
    _duration = _player.duration ?? Duration.zero;
    return _duration;
  }

  Future<Duration> getPosition() async {
    _position = _player.position;
    return _position;
  }

  Future<void> playLocalFile(String filePath) async {
    await _player.setFilePath(filePath);
    await _player.play();
  }

  Future<void> playUrl(String url) async {
    await _player.setUrl(url);
    await _player.play();
  }

  Future<void> playFromPlatform(String url, {String? platform}) async {
    if (platform == 'youtube' || platform == 'soundcloud') {
      await _player.setUrl(url);
    } else {
      await _player.setUrl(url);
    }
    await _player.play();
  }

  Future<void> setVolume(double volume) async {
    await _player.setVolume(volume);
  }

  Future<void> setSpeed(double speed) async {
    await _player.setSpeed(speed);
  }

  Future<void> setPlaylist(List<String> urls, int initialIndex) async {
    final sources = urls.map((url) => AudioSource.uri(Uri.parse(url))).toList();
    await _player.setAudioSource(
      ConcatenatingAudioSource(children: sources),
      initialIndex: initialIndex,
    );
  }

  Future<void> next() async {
    if (_player.hasNext) await _player.seekToNext();
  }

  Future<void> previous() async {
    if (_player.hasPrevious) await _player.seekToPrevious();
  }

  bool get isPlaying => _player.playing;
  bool get hasNext => _player.hasNext;
  bool get hasPrevious => _player.hasPrevious;

  Future<void> dispose() async {
    await _player.dispose();
  }
}

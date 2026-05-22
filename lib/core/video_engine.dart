import 'package:flutter/services.dart';
import 'package:video_player/video_player.dart';
import 'dart:io' as io;

class VideoEngine {
  VideoPlayerController? _controller;
  bool _isInitialized = false;
  bool _isPlaying = false;
  bool _isFullScreen = false;

  VideoPlayerController? get controller => _controller;
  bool get isInitialized => _isInitialized;
  bool get isPlaying => _isPlaying;
  bool get isFullScreen => _isFullScreen;

  Future<void> playLocalVideo(String filePath) async {
    _controller?.dispose();
    _controller = VideoPlayerController.file(io.File(filePath));
    await _initialize();
  }

  Future<void> playNetworkVideo(String url) async {
    _controller?.dispose();
    _controller = VideoPlayerController.networkUrl(Uri.parse(url));
    await _initialize();
  }

  Future<void> playYouTubeVideo(String videoId) async {
    final url = 'https://www.youtube.com/watch?v=$videoId';
    _controller?.dispose();
    _controller = VideoPlayerController.networkUrl(Uri.parse(url));
    await _initialize();
  }

  Future<void> _initialize() async {
    if (_controller == null) return;
    await _controller!.initialize();
    _isInitialized = true;
    await _controller!.play();
    _isPlaying = true;
  }

  Future<void> play() async {
    if (_controller == null || !_isInitialized) return;
    await _controller!.play();
    _isPlaying = true;
  }

  Future<void> pause() async {
    if (_controller == null || !_isInitialized) return;
    await _controller!.pause();
    _isPlaying = false;
  }

  Future<void> stop() async {
    if (_controller == null || !_isInitialized) return;
    await _controller!.pause();
    await _controller!.seekTo(Duration.zero);
    _isPlaying = false;
  }

  Future<void> seekTo(Duration position) async {
    if (_controller == null || !_isInitialized) return;
    await _controller!.seekTo(position);
  }

  Future<void> setVolume(double volume) async {
    if (_controller == null || !_isInitialized) return;
    await _controller!.setVolume(volume);
  }

  Future<void> setPlaybackSpeed(double speed) async {
    if (_controller == null || !_isInitialized) return;
    await _controller!.setPlaybackSpeed(speed);
  }

  Future<void> toggleFullScreen() async {
    if (_isFullScreen) {
      SystemChrome.setEnabledSystemUIMode(SystemUiMode.edgeToEdge);
      _isFullScreen = false;
    } else {
      SystemChrome.setEnabledSystemUIMode(SystemUiMode.immersiveSticky);
      _isFullScreen = true;
    }
  }

  Future<void> exitFullScreen() async {
    SystemChrome.setEnabledSystemUIMode(SystemUiMode.edgeToEdge);
    _isFullScreen = false;
  }

  Future<bool> enablePictureInPicture() async {
    return true;
  }

  Duration get duration => _controller?.value.duration ?? Duration.zero;
  Duration get position => _controller?.value.position ?? Duration.zero;
  bool get isBuffering => _controller?.value.isBuffering ?? false;

  void addListener(VoidCallback listener) {
    _controller?.addListener(listener);
  }

  void removeListener(VoidCallback listener) {
    _controller?.removeListener(listener);
  }

  Future<void> dispose() async {
    await exitFullScreen();
    await _controller?.dispose();
    _controller = null;
    _isInitialized = false;
    _isPlaying = false;
  }
}

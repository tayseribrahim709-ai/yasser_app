import 'package:flutter/material.dart';
import '../core/audio_engine.dart';
import '../core/video_engine.dart';
import '../data/models/artist.dart';
import '../data/models/song.dart';
import '../data/models/video.dart';
import '../data/models/playlist.dart';
import '../data/repositories/artist_repository.dart';
import '../data/repositories/song_repository.dart';
import '../data/repositories/video_repository.dart';
import '../data/repositories/playlist_repository.dart';

class AppProvider extends ChangeNotifier {
  final AudioEngine audioEngine = AudioEngine();
  final VideoEngine videoEngine = VideoEngine();
  final ArtistRepository artistRepo = ArtistRepository();
  final SongRepository songRepo = SongRepository();
  final VideoRepository videoRepo = VideoRepository();
  final PlaylistRepository playlistRepo = PlaylistRepository();

  List<Artist> _artists = [];
  List<Song> _songs = [];
  List<Video> _videos = [];
  List<Playlist> _playlists = [];
  Song? _currentSong;
  Video? _currentVideo;
  bool _isLoading = false;
  bool _isDarkMode = false;
  String _searchQuery = '';

  List<Artist> get artists => _artists;
  List<Song> get songs => _songs;
  List<Video> get videos => _videos;
  List<Playlist> get playlists => _playlists;
  Song? get currentSong => _currentSong;
  Video? get currentVideo => _currentVideo;
  bool get isLoading => _isLoading;
  bool get isDarkMode => _isDarkMode;
  String get searchQuery => _searchQuery;

  Future<void> loadAll() async {
    _isLoading = true;
    notifyListeners();

    _artists = await artistRepo.getAll();
    _songs = await songRepo.getAll();
    _videos = await videoRepo.getAll();
    _playlists = await playlistRepo.getAll();

    _isLoading = false;
    notifyListeners();
  }

  Future<void> addArtist(Artist artist) async {
    await artistRepo.insert(artist);
    _artists = await artistRepo.getAll();
    notifyListeners();
  }

  Future<void> updateArtist(Artist artist) async {
    await artistRepo.update(artist);
    _artists = await artistRepo.getAll();
    notifyListeners();
  }

  Future<void> deleteArtist(int id) async {
    await artistRepo.delete(id);
    _artists = await artistRepo.getAll();
    notifyListeners();
  }

  Future<void> addSong(Song song) async {
    await songRepo.insert(song);
    _songs = await songRepo.getAll();
    notifyListeners();
  }

  Future<void> deleteSong(int id) async {
    await songRepo.delete(id);
    _songs = await songRepo.getAll();
    notifyListeners();
  }

  Future<void> addVideo(Video video) async {
    await videoRepo.insert(video);
    _videos = await videoRepo.getAll();
    notifyListeners();
  }

  Future<void> deleteVideo(int id) async {
    await videoRepo.delete(id);
    _videos = await videoRepo.getAll();
    notifyListeners();
  }

  Future<void> createPlaylist(String name, String? description) async {
    final playlist = Playlist(name: name, description: description);
    await playlistRepo.insert(playlist);
    _playlists = await playlistRepo.getAll();
    notifyListeners();
  }

  Future<void> deletePlaylist(int id) async {
    await playlistRepo.delete(id);
    _playlists = await playlistRepo.getAll();
    notifyListeners();
  }

  void playSong(Song song) {
    _currentVideo = null;
    _currentSong = song;
    notifyListeners();

    if (song.localPath != null) {
      audioEngine.playLocalFile(song.localPath!);
    } else if (song.externalUrl != null) {
      audioEngine.playUrl(song.externalUrl!);
    }
    songRepo.incrementPlayCount(song.id!);
  }

  void playVideo(Video video) {
    _currentSong = null;
    _currentVideo = video;
    notifyListeners();

    if (video.localPath != null) {
      videoEngine.playLocalVideo(video.localPath!);
    } else if (video.externalUrl != null) {
      videoEngine.playNetworkVideo(video.externalUrl!);
    }
    videoRepo.incrementPlayCount(video.id!);
  }

  void stopCurrentPlayback() {
    if (_currentSong != null) {
      audioEngine.stop();
      _currentSong = null;
    }
    if (_currentVideo != null) {
      videoEngine.stop();
      _currentVideo = null;
    }
    notifyListeners();
  }

  void setSearchQuery(String query) {
    _searchQuery = query;
    notifyListeners();
  }

  Future<List<Song>> searchSongs(String query) async {
    return await songRepo.search(query);
  }

  Future<List<Video>> searchVideos(String query) async {
    return await videoRepo.search(query);
  }

  void toggleDarkMode() {
    _isDarkMode = !_isDarkMode;
    notifyListeners();
  }

  Future<void> refresh() async {
    await loadAll();
  }
}

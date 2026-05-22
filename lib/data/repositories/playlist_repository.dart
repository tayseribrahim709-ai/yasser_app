import '../database/database_helper.dart';
import '../database/tables.dart';
import '../models/playlist.dart';
import '../models/playlist_item.dart';

class PlaylistRepository {
  final DatabaseHelper _db = DatabaseHelper();

  Future<int> insert(Playlist playlist) async {
    return await _db.insert(TableNames.playlists, playlist.toMap());
  }

  Future<int> update(Playlist playlist) async {
    return await _db.update(TableNames.playlists, playlist.toMap(), playlist.id!);
  }

  Future<int> delete(int id) async {
    return await _db.delete(TableNames.playlists, id);
  }

  Future<Playlist?> getById(int id) async {
    final results = await _db.query(TableNames.playlists, where: 'id = ?', whereArgs: [id]);
    if (results.isEmpty) return null;
    return Playlist.fromMap(results.first);
  }

  Future<List<Playlist>> getAll() async {
    final results = await _db.query(TableNames.playlists, orderBy: 'name ASC');
    return results.map((map) => Playlist.fromMap(map)).toList();
  }

  Future<int> addItem(PlaylistItem item) async {
    return await _db.insert(TableNames.playlistItems, item.toMap());
  }

  Future<int> removeItem(int itemId) async {
    return await _db.delete(TableNames.playlistItems, itemId);
  }

  Future<List<PlaylistItem>> getPlaylistItems(int playlistId) async {
    final results = await _db.query(
      TableNames.playlistItems,
      where: 'playlistId = ?',
      whereArgs: [playlistId],
      orderBy: 'sortOrder ASC',
    );
    return results.map((map) => PlaylistItem.fromMap(map)).toList();
  }

  Future<void> updateSongCount(int playlistId) async {
    final count = await _db.rawQuery(
      'SELECT COUNT(*) as count FROM playlist_items WHERE playlistId = $playlistId',
    );
    final cnt = count.isNotEmpty ? (count.first['count'] as int?) ?? 0 : 0;
    await _db.update(
      TableNames.playlists,
      {'songCount': cnt},
      playlistId,
    );
  }
}

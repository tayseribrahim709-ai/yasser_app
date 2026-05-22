import '../database/database_helper.dart';
import '../database/tables.dart';
import '../models/song.dart';

class SongRepository {
  final DatabaseHelper _db = DatabaseHelper();

  Future<int> insert(Song song) async {
    return await _db.insert(TableNames.songs, song.toMap());
  }

  Future<int> update(Song song) async {
    return await _db.update(TableNames.songs, song.toMap(), song.id!);
  }

  Future<int> delete(int id) async {
    return await _db.delete(TableNames.songs, id);
  }

  Future<Song?> getById(int id) async {
    final results = await _db.query(TableNames.songs, where: 'id = ?', whereArgs: [id]);
    if (results.isEmpty) return null;
    return Song.fromMap(results.first);
  }

  Future<List<Song>> getAll({String? orderBy = 'createdAt DESC'}) async {
    final results = await _db.query(TableNames.songs, orderBy: orderBy);
    return results.map((map) => Song.fromMap(map)).toList();
  }

  Future<List<Song>> getByArtistId(int artistId) async {
    final results = await _db.query(
      TableNames.songs,
      where: 'artistId = ?',
      whereArgs: [artistId],
      orderBy: 'title ASC',
    );
    return results.map((map) => Song.fromMap(map)).toList();
  }

  Future<List<Song>> getByPlatform(String platform) async {
    final results = await _db.query(
      TableNames.songs,
      where: 'platform = ?',
      whereArgs: [platform],
      orderBy: 'createdAt DESC',
    );
    return results.map((map) => Song.fromMap(map)).toList();
  }

  Future<List<Song>> search(String query) async {
    final results = await _db.rawQuery(
      'SELECT * FROM songs WHERE title LIKE ? OR artistName LIKE ? ORDER BY title ASC',
      ['%$query%', '%$query%'],
    );
    return results.map((map) => Song.fromMap(map)).toList();
  }

  Future<List<Song>> getFavorites() async {
    final results = await _db.query(
      TableNames.songs,
      where: 'isFavorite = ?',
      whereArgs: [1],
      orderBy: 'title ASC',
    );
    return results.map((map) => Song.fromMap(map)).toList();
  }

  Future<List<Song>> getLocalSongs() async {
    final results = await _db.query(
      TableNames.songs,
      where: 'localPath IS NOT NULL',
      orderBy: 'title ASC',
    );
    return results.map((map) => Song.fromMap(map)).toList();
  }

  Future<void> incrementPlayCount(int id) async {
    await _db.rawQuery('UPDATE songs SET playCount = playCount + 1 WHERE id = $id');
  }

  Future<int> getCount() async {
    return await _db.getCount(TableNames.songs);
  }
}

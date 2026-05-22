import '../database/database_helper.dart';
import '../database/tables.dart';
import '../models/video.dart';

class VideoRepository {
  final DatabaseHelper _db = DatabaseHelper();

  Future<int> insert(Video video) async {
    return await _db.insert(TableNames.videos, video.toMap());
  }

  Future<int> update(Video video) async {
    return await _db.update(TableNames.videos, video.toMap(), video.id!);
  }

  Future<int> delete(int id) async {
    return await _db.delete(TableNames.videos, id);
  }

  Future<Video?> getById(int id) async {
    final results = await _db.query(TableNames.videos, where: 'id = ?', whereArgs: [id]);
    if (results.isEmpty) return null;
    return Video.fromMap(results.first);
  }

  Future<List<Video>> getAll({String? orderBy = 'createdAt DESC'}) async {
    final results = await _db.query(TableNames.videos, orderBy: orderBy);
    return results.map((map) => Video.fromMap(map)).toList();
  }

  Future<List<Video>> getByArtistId(int artistId) async {
    final results = await _db.query(
      TableNames.videos,
      where: 'artistId = ?',
      whereArgs: [artistId],
      orderBy: 'title ASC',
    );
    return results.map((map) => Video.fromMap(map)).toList();
  }

  Future<List<Video>> getByPlatform(String platform) async {
    final results = await _db.query(
      TableNames.videos,
      where: 'platform = ?',
      whereArgs: [platform],
      orderBy: 'createdAt DESC',
    );
    return results.map((map) => Video.fromMap(map)).toList();
  }

  Future<List<Video>> search(String query) async {
    final results = await _db.rawQuery(
      'SELECT * FROM videos WHERE title LIKE ? OR artistName LIKE ? ORDER BY title ASC',
      ['%$query%', '%$query%'],
    );
    return results.map((map) => Video.fromMap(map)).toList();
  }

  Future<List<Video>> getFavorites() async {
    final results = await _db.query(
      TableNames.videos,
      where: 'isFavorite = ?',
      whereArgs: [1],
      orderBy: 'title ASC',
    );
    return results.map((map) => Video.fromMap(map)).toList();
  }

  Future<List<Video>> getLocalVideos() async {
    final results = await _db.query(
      TableNames.videos,
      where: 'localPath IS NOT NULL',
      orderBy: 'title ASC',
    );
    return results.map((map) => Video.fromMap(map)).toList();
  }

  Future<void> incrementPlayCount(int id) async {
    await _db.rawQuery('UPDATE videos SET playCount = playCount + 1 WHERE id = $id');
  }

  Future<int> getCount() async {
    return await _db.getCount(TableNames.videos);
  }
}

import '../database/database_helper.dart';
import '../database/tables.dart';
import '../models/artist.dart';

class ArtistRepository {
  final DatabaseHelper _db = DatabaseHelper();

  Future<int> insert(Artist artist) async {
    return await _db.insert(TableNames.artists, artist.toMap());
  }

  Future<int> update(Artist artist) async {
    return await _db.update(TableNames.artists, artist.toMap(), artist.id!);
  }

  Future<int> delete(int id) async {
    return await _db.delete(TableNames.artists, id);
  }

  Future<Artist?> getById(int id) async {
    final results = await _db.query(TableNames.artists, where: 'id = ?', whereArgs: [id]);
    if (results.isEmpty) return null;
    return Artist.fromMap(results.first);
  }

  Future<List<Artist>> getAll() async {
    final results = await _db.query(TableNames.artists, orderBy: 'name ASC');
    return results.map((map) => Artist.fromMap(map)).toList();
  }

  Future<Artist?> getByName(String name) async {
    final results = await _db.query(TableNames.artists, where: 'name = ?', whereArgs: [name]);
    if (results.isEmpty) return null;
    return Artist.fromMap(results.first);
  }

  Future<int> getCount() async {
    return await _db.getCount(TableNames.artists);
  }
}

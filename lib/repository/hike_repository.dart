import 'package:sqflite/sqflite.dart';
import '../database/Database_Helper.dart';
import '../models/hike.dart';

class HikeRepository {
  final DatabaseHelper _dbHelper = DatabaseHelper();

  Future<int> insertHike(Hike hike) async {
    final db = await _dbHelper.database;
    return await db.insert(
      DatabaseHelper.hikeTable,
      hike.toMap(),
      conflictAlgorithm: ConflictAlgorithm.replace,
    );
  }

  Future<List<Hike>> getAllHikes() async {
    final db = await _dbHelper.database;
    final maps = await db.query(
      DatabaseHelper.hikeTable,
      orderBy: '${DatabaseHelper.colHikeId} DESC',
    );
    return maps.map((e) => Hike.fromMap(e)).toList();
  }

  Future<Hike?> getHikeById(int id) async {
    final db = await _dbHelper.database;
    final maps = await db.query(
      DatabaseHelper.hikeTable,
      where: '${DatabaseHelper.colHikeId} = ?',
      whereArgs: [id],
    );
    return maps.isNotEmpty ? Hike.fromMap(maps.first) : null;
  }

  Future<int> updateHike(Hike hike) async {
    final db = await _dbHelper.database;
    return await db.update(
      DatabaseHelper.hikeTable,
      hike.toMap(),
      where: '${DatabaseHelper.colHikeId} = ?',
      whereArgs: [hike.id],
    );
  }

  Future<int> deleteHike(int id) async {
    final db = await _dbHelper.database;
    return await db.delete(
      DatabaseHelper.hikeTable,
      where: '${DatabaseHelper.colHikeId} = ?',
      whereArgs: [id],
    );
  }

  Future<List<Hike>> getWishlist() async {
    final db = await _dbHelper.database;
    final maps = await db.query(
      DatabaseHelper.hikeTable,
      where: '${DatabaseHelper.colHikeWishlist} = 1',
    );
    return maps.map((e) => Hike.fromMap(e)).toList();
  }

  Future<int> toggleWishlist(int id, bool wishlist) async {
    final db = await _dbHelper.database;
    return await db.update(
      DatabaseHelper.hikeTable,
      {DatabaseHelper.colHikeWishlist: wishlist ? 1 : 0},
      where: '${DatabaseHelper.colHikeId} = ?',
      whereArgs: [id],
    );
  }
  Future<void> resetDatabase() async {
    await _dbHelper.resetDatabase();
  }
  Future<List<Hike>> searchHikes({
    String? name,
    String? location,
    String? difficulty,
    bool? parking,
    double? minLength,
    double? maxLength,
    String? startDate,
    String? endDate,
    bool? wishlist,
  }) async {
    final db = await _dbHelper.database;

    String whereClause = '';
    List<dynamic> whereArgs = [];

    //search by name
    if (name != null && name.isNotEmpty) {
      whereClause += '${DatabaseHelper.colHikeName} LIKE ?';
      whereArgs.add('%$name%');
    }

    // query database
    final maps = await db.query(
      DatabaseHelper.hikeTable,
      where: whereClause.isNotEmpty ? whereClause : null,
      whereArgs: whereArgs.isNotEmpty ? whereArgs : null,
      orderBy: '${DatabaseHelper.colHikeId} DESC',
    );

    // Convert Map -> Object
    return maps.map((e) => Hike.fromMap(e)).toList();
  }
}

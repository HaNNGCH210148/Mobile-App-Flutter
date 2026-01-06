import 'package:sqflite/sqflite.dart';
import '../database/database_helper.dart';
import '../models/observation.dart';

class ObserRepository {
  final DatabaseHelper _dbHelper = DatabaseHelper();

  Future<int> insertObservation(Observation observation) async {
    final db = await _dbHelper.database;
    return await db.insert(
      DatabaseHelper.observationTable,
      observation.toMap(),
      conflictAlgorithm: ConflictAlgorithm.replace,
    );
  }

  Future<List<Observation>> getObservationsByHikeId(int hikeId) async {
    final db = await _dbHelper.database;
    final maps = await db.query(
      DatabaseHelper.observationTable,
      where: '${DatabaseHelper.colObservationHikeId} = ?',
      whereArgs: [hikeId],
      orderBy: '${DatabaseHelper.colObservationId} DESC',
    );

    return List.generate(maps.length, (i) {
      return Observation.fromMap(maps[i]);
    });
  }

  Future<Observation?> getObservationById(int id) async {
    final db = await _dbHelper.database;
    final maps = await db.query(
      DatabaseHelper.observationTable,
      where: '${DatabaseHelper.colObservationId} = ?',
      whereArgs: [id],
    );

    if (maps.isNotEmpty) {
      return Observation.fromMap(maps.first);
    }
    return null;
  }

  Future<int> updateObservation(Observation observation) async {
    final db = await _dbHelper.database;
    return await db.update(
      DatabaseHelper.observationTable,
      observation.toMap(),
      where: '${DatabaseHelper.colObservationId} = ?',
      whereArgs: [observation.id],
    );
  }

  Future<int> deleteObservation(int id) async {
    final db = await _dbHelper.database;
    return await db.delete(
      DatabaseHelper.observationTable,
      where: '${DatabaseHelper.colObservationId} = ?',
      whereArgs: [id],
    );
  }

  Future<int> deleteObservationsByHikeId(int hikeId) async {
    final db = await _dbHelper.database;
    return await db.delete(
      DatabaseHelper.observationTable,
      where: '${DatabaseHelper.colObservationHikeId} = ?',
      whereArgs: [hikeId],
    );
  }

  Future<int> deleteAllObservations() async {
    final db = await _dbHelper.database;
    return await db.delete(DatabaseHelper.observationTable);
  }
}

import 'package:sqflite/sqflite.dart';
import 'package:path/path.dart';

class DatabaseHelper {
  static const String databaseName = 'hike_1786_flutter';
  static const int databaseVersion = 2;

  static const String hikeTable = 'hike';
  static const String observationTable = 'observation';

  // Hike table columns
  static const String colHikeId = 'id';
  static const String colHikeName = 'name';
  static const String colHikeLocation = 'location';
  static const String colHikeDate = 'date';
  static const String colHikeParking = 'parking';
  static const String colHikeLength = 'length';
  static const String colHikeDifficulty = 'difficulty';
  static const String colHikeDescription = 'description';

  // Observation table columns
  static const String colObservationId = 'id';
  static const String colObservationHikeId = 'hike_id';
  static const String colObservationObservation = 'observation';
  static const String colObservationTime = 'time';
  static const String colObservationComment = 'comment';
  static const String colHikeWishlist = 'wishlist';


  static final DatabaseHelper _instance = DatabaseHelper._internal();

  factory DatabaseHelper() {
    return _instance;
  }

  DatabaseHelper._internal();

  static Database? _database;

  Future<Database> get database async {
    _database ??= await _initDatabase();
    return _database!;
  }

  Future<Database> _initDatabase() async {
    final dbPath = await getDatabasesPath();
    final path = join(dbPath, databaseName);

    return await openDatabase(
      path,
      version: databaseVersion,
      onCreate: _onCreate,
    );
  }

  Future<void> _onCreate(Database db, int version) async {
    // Create hike table
    await db.execute('''
      CREATE TABLE $hikeTable (
        $colHikeId INTEGER PRIMARY KEY AUTOINCREMENT,
        $colHikeName TEXT NOT NULL,
        $colHikeLocation TEXT NOT NULL,
        $colHikeDate TEXT NOT NULL,
        $colHikeParking INTEGER NOT NULL,
        $colHikeLength REAL NOT NULL,
        $colHikeDifficulty TEXT NOT NULL,
        $colHikeDescription TEXT,
        $colHikeWishlist INTEGER NOT NULL DEFAULT 0
      )
    ''');

    // Create observation table
    await db.execute('''
      CREATE TABLE $observationTable (
        $colObservationId INTEGER PRIMARY KEY AUTOINCREMENT,
        $colObservationHikeId INTEGER NOT NULL,
        $colObservationObservation TEXT NOT NULL,
        $colObservationTime TEXT NOT NULL,
        $colObservationComment TEXT,
        FOREIGN KEY($colObservationHikeId) REFERENCES $hikeTable($colHikeId)
      )
    ''');
  }


  // Close database
  Future<void> closeDatabase() async {
    final db = _database;
    if (db != null && db.isOpen) {
      await db.close();
      _database = null;
    }
  }

  // Reset database (delete all data)
  Future<void> resetDatabase() async {
    final db = await database;
    await db.delete(observationTable);
    await db.delete(hikeTable);
  }
}

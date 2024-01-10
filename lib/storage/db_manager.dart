import 'dart:io';
import 'package:robomate/helpers/app_common.dart';
import 'package:sqflite/sqflite.dart';
import 'package:path/path.dart';
import 'package:path_provider/path_provider.dart';

class DbManager {
  DbManager._privateConstructor();

  static final DbManager instance = DbManager._privateConstructor();

  // static final DbManager db = DbManager._();
  static late Database _database;

  static Future<DbManager> getInstance() async {
    return DbManager.instance;
  }

  static const _databaseVersion = 1;
  static const databaseName = "robomate.db";
  static const userBatchTable = 'UserBatchDetails';
  static const userProductTable = 'UserProductDetails';
  static const allLMSCategoryList = 'AllLMSCategoryList';

  static const String createUserBatchTableQuery =
      "CREATE TABLE IF NOT EXISTS $userBatchTable(UserCode TEXT, CenterCode TEXT, CenterName TEXT, BatchCode TEXT, BatchName TEXT, ProductCode TEXT, ClassRoomProductCode TEXT);";

  //
  Future<Database> get database async {
    // if _database is null we instantiate it
    _database = await initDB();
    return _database;
  }

  /// initialize DB
  initDB() async {
    Directory documentsDirectory = await getApplicationDocumentsDirectory();
    String path = join(documentsDirectory.path, databaseName);
    AppLogger.log("DBpath->$path");
    return await openDatabase(path, version: _databaseVersion, onOpen: (db) {},
        onCreate: (Database db, int version) async {
      await db.execute(createUserBatchTableQuery);
    });
  }

  Future<void> insertData(String table, List<dynamic> data) async {
    final db = await database;
    Batch batch = db.batch();
    for (var record in data) {
      batch.insert(table, record);
    }
    await batch.commit();
  }

  Future<int> insert(
      String table, Map<String, dynamic> row, bool isReplace) async {
    Database db = await database;
    AppLogger.log('insert into $table');
    return await db.insert(table, row,
        conflictAlgorithm: isReplace == true
            ? ConflictAlgorithm.replace
            : ConflictAlgorithm.ignore);
  }

  Future<List<Map<String, dynamic>>> queryAllRows(String table) async {
    Database db = await database;
    return await db.query(table);
  }

  Future<List<Map<String, dynamic>>?> queryRows(
      String table, String whereCondition, List<dynamic> arguments) async {
    try {
      Database db = await database;
      return await db.query(table, where: whereCondition, whereArgs: arguments);
    } catch (e) {
      print(e);
    }
    return null;
  }

  Future<int> update(String table, String whereCondition,
      List<dynamic> arguments, Map<String, dynamic> row) async {
    Database db = await database;
    final result = await db.update(table, row,
        where: whereCondition, whereArgs: arguments);
    AppLogger.log('update into $table $result');
    return result;
  }

  Future<int> delete(
      String table, String whereCondition, List<dynamic> arguments) async {
    Database db = await database;
    final result =
        await db.delete(table, where: whereCondition, whereArgs: arguments);
    return result;
  }

  Future<int> deleteAll(String table) async {
    Database db = await database;
    return await db.delete(table);
  }

  // Future<void> exportDatabase() async {
  //   Database db = await database;
  //
  //   // Get external storage directory
  //   Directory? externalDir = await getExternalStorageDirectory();
  //
  //   if (externalDir != null) {
  //     // Define the export path
  //     String exportPath = join(externalDir.path, 'exported_database.db');
  //
  //     // Copy the database file to the export path
  //     await File(exportPath).writeAsBytes(await File(db.path).readAsBytes());
  //
  //     print('Database exported to: $exportPath');
  //   } else {
  //     print('External storage directory not found.');
  //   }
  // }
}

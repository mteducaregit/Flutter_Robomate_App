import 'dart:io';
import 'package:robomate/helpers/app_common.dart';
import 'package:robomate/models/product_model.dart';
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
  static const allLMSCategoryListTable = 'AllLMSCategoryList';
  static const youtubeTbcntListTable = "YoutubeTbcntList";
  static const youtubeTblstListTable = "YoutubeTblstList";

  static const String createUserBatchTableQuery =
      "CREATE TABLE IF NOT EXISTS $userBatchTable(UserCode TEXT, CenterCode TEXT, CenterName TEXT, BatchCode TEXT, BatchName TEXT, ProductCode TEXT, ClassRoomProductCode TEXT);";

  static const String createUserProductTableQuery =
      "CREATE TABLE IF NOT EXISTS $userProductTable(CustomerCode TEXT, UserCode TEXT, ProductCode TEXT, ProductName TEXT,UserProductCode TEXT, ClassProductCode TEXT, ClassProductName TEXT, AssignedProductVersionId TEXT, ValidityStartDate TEXT, ValidityEndDate TEXT, ValidityEndDateInitial TEXT, InstallationMedia TEXT, ProductPlatformCode TEXT, IsOnline INTEGER , IsAssessment INTEGER, CourseCode TEXT, CourseName TEXT, CourseDisplayName TEXT, SubjectCodes TEXT, SubscriptionType INTEGER, IsSubScription INTEGER, lecture_schedule_type INTEGER, isGroupEnabled INTEGER, isStoreEnabled INTEGER, isDynamicTestEnabled INTEGER, isGroupNative INTEGER, isStoreNative INTEGER, isTestNative INTEGER, is_share_show INTEGER, is_video_slow_loading_show INTEGER, isBooksEnabled INTEGER, isPerformanceEnabled INTEGER, isSubjectivePaperUploadEnabled INTEGER, marketing_analytics_appsflyer_enabled INTEGER, isMessageEnabled INTEGER, is_download_contentstructure INTEGER, is_download_test INTEGER, is_download_lecture INTEGER, is_download_test_activation INTEGER, is_referal_show INTEGER, savedvideoplayedcount INTEGER, is_qr_scanner_show INTEGER)";

  static const String createYoutubeTbcntListTableQuery =
      "CREATE TABLE IF NOT EXISTS $youtubeTbcntListTable(id TEXT, cccode TEXT, ccname TEXT, ccode TEXT, path TEXT, desc TEXT, iconfont TEXT,displayname TEXT, graphics TEXT,colorcode TEXT, Boardcode TEXT,cccodeID TEXT);";

  static const String createYoutubeTblstListTableQuery =
      "CREATE TABLE IF NOT EXISTS $youtubeTblstListTable(code TEXT, name TEXT);";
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
      await db.execute(createUserProductTableQuery);
      await db.execute(createYoutubeTbcntListTableQuery);
      await db.execute(createYoutubeTblstListTableQuery);
    });
  }

  Future<void> insertData(String table, List<ProductModel> data) async {
    final db = await database;
    Batch batch = db.batch();
    for (var record in data) {
      batch.insert(table, record.toMap());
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

import 'dart:io';
import 'package:robomate/helpers/app_common.dart';
import 'package:robomate/models/product_model.dart';
import 'package:sqflite/sqflite.dart';
import 'package:path/path.dart';
import 'package:path_provider/path_provider.dart';

import '../utils/roboassess_db_table_column.dart';

class DbManager {
  DbManager._privateConstructor();

  static final DbManager instance = DbManager._privateConstructor();

  // static final DbManager db = DbManager._();
  static late Database _database;
  static late Database _schedulerDatabase;

  static Future<DbManager> getInstance() async {
    return DbManager.instance;
  }

  static const _databaseVersion = 1;
  static const databaseName = "robomate.db";

  static const allLMSCategoryListTable = 'AllLMSCategoryList';
  static const youtubeTbcntListTable = "YoutubeTbcntList";
  static const youtubeTblstListTable = "YoutubeTblstList";

  ///scheduler DB
  static const userBatchTable = 'UserBatchDetails';
  static const userProductTable = 'UserProductDetails';
  static const scheduleDatabaseName = "schedule.db";
  static const bookTable = 'book';
  static const bookCategoryTable = 'book_category';
  static const bookTocTable = 'book_toc';
  static const bookAnalyseTable = 'book_analyse';

  static const String createUserBatchTableQuery =
      "CREATE TABLE IF NOT EXISTS $userBatchTable(UserCode TEXT, CenterCode TEXT, CenterName TEXT, BatchCode TEXT, BatchName TEXT, ProductCode TEXT, ClassRoomProductCode TEXT);";

  static const String createUserProductTableQuery =
      "CREATE TABLE IF NOT EXISTS $userProductTable(CustomerCode TEXT, UserCode TEXT, ProductCode TEXT, ProductName TEXT,UserProductCode TEXT, ClassProductCode TEXT, ClassProductName TEXT, AssignedProductVersionId TEXT, ValidityStartDate TEXT, ValidityEndDate TEXT, ValidityEndDateInitial TEXT, InstallationMedia TEXT, ProductPlatformCode TEXT, IsOnline INTEGER , IsAssessment INTEGER, CourseCode TEXT, CourseName TEXT, CourseDisplayName TEXT, SubjectCodes TEXT, SubscriptionType INTEGER, IsSubScription INTEGER, lecture_schedule_type INTEGER, isGroupEnabled INTEGER, isStoreEnabled INTEGER, isDynamicTestEnabled INTEGER, isGroupNative INTEGER, isStoreNative INTEGER, isTestNative INTEGER, is_share_show INTEGER, is_video_slow_loading_show INTEGER, isBooksEnabled INTEGER, isPerformanceEnabled INTEGER, isSubjectivePaperUploadEnabled INTEGER, marketing_analytics_appsflyer_enabled INTEGER, isMessageEnabled INTEGER, is_download_contentstructure INTEGER, is_download_test INTEGER, is_download_lecture INTEGER, is_download_test_activation INTEGER, is_referal_show INTEGER, savedvideoplayedcount INTEGER, is_qr_scanner_show INTEGER)";

  static const String createYoutubeTbcntListTableQuery =
      "CREATE TABLE IF NOT EXISTS $youtubeTbcntListTable(id TEXT, cccode TEXT, ccname TEXT, ccode TEXT, path TEXT, desc TEXT, iconfont TEXT,displayname TEXT, graphics TEXT,colorcode TEXT, Boardcode TEXT,cccodeID TEXT);";

  static const String createYoutubeTblstListTableQuery =
      "CREATE TABLE IF NOT EXISTS $youtubeTblstListTable(code TEXT, name TEXT);";

  ///scheduler DB
  static const String createBookTableQuery =
      "CREATE TABLE IF NOT EXISTS $bookTable(id INTEGER PRIMARY KEY AUTOINCREMENT NOT NULL, categoryid INTEGER, bookwebid TEXT, bookname TEXT,metadata TEXT,totalpages TEXT, baseurl TEXT , thumbnail TEXT,dburl TEXT ,isbn TEXT,authorcount INTEGER ,courseid TEXT ,distatus INTEGER , displayname TEXT );";

  static const String createBookCategoryTableQuery =
      "CREATE TABLE IF NOT EXISTS $bookCategoryTable(id INTEGER PRIMARY KEY AUTOINCREMENT NOT NULL, code TEXT,name TEXT , bookcount INTEGER , categorycourseid TEXT);";

  static const String createBookTocTableQuery =
      "CREATE TABLE IF NOT EXISTS $bookTocTable(id INTEGER PRIMARY KEY AUTOINCREMENT NOT NULL, book_id INTEGER,pdf TEXT , toc_id TEXT , title TEXT, start_page_no TEXT, start_page_display TEXT , end_page_no TEXT, end_page_display TEXT , complete_status INTEGER);";

  static const String createBookAnalyseTableQuery =
      "CREATE TABLE IF NOT EXISTS $bookAnalyseTable(id INTEGER PRIMARY KEY AUTOINCREMENT NOT NULL, book_id TEXT, book_page_id TEXT, book_userid TEXT,book_tocid TEXT,book_time_spent INTEGER );";

  //
  Future<Database> get database async {
    // if _database is null we instantiate it
    _database = await initDB();
    return _database;
  }

  ///scheduler DB
  Future<Database> get schedulerDatabase async {
    // if _database is null we instantiate it
    _schedulerDatabase = await initSchedulerDB();
    return _schedulerDatabase;
  }

  /// initialize DB
  initDB() async {
    Directory documentsDirectory = await getApplicationDocumentsDirectory();
    String path = join(documentsDirectory.path, databaseName);
    AppLogger.log("DBpath->$path");
    return await openDatabase(path, version: _databaseVersion, onOpen: (db) {},
        onCreate: (Database db, int version) async {
      await db.execute(createYoutubeTbcntListTableQuery);
      await db.execute(createYoutubeTblstListTableQuery);
    });
  }

  initSchedulerDB() async {
    Directory documentsDirectory = await getApplicationDocumentsDirectory();
    String path = join(documentsDirectory.path, scheduleDatabaseName);
    AppLogger.log("Scheduler  DBpath->$path");
    return await openDatabase(path, version: _databaseVersion, onOpen: (db) {},
        onCreate: (Database db, int version) async {
      await db.execute(createUserBatchTableQuery);
      await db.execute(createUserProductTableQuery);
      await db.execute(createBookTableQuery);
      await db.execute(createBookCategoryTableQuery);
      await db.execute(createBookTocTableQuery);
      await db.execute(createBookAnalyseTableQuery);
    });
  }

  Future<void> insertData(
      String dBName, String table, List<ProductModel> data) async {
    Database db = await database;
    switch (dBName) {
      case databaseName:
        db = await database;
        break;
      case scheduleDatabaseName:
        db = await schedulerDatabase;
    }
    Batch batch = db.batch();
    for (var record in data) {
      batch.insert(table, record.toMap());
    }
    await batch.commit();
  }

  Future<int?> insert(String dBName, String table, Map<String, dynamic> row,
      bool isReplace) async {
    try {
      Database db = await database;
      switch (dBName) {
        case databaseName:
          db = await database;
          break;
        case scheduleDatabaseName:
          db = await schedulerDatabase;
      }
      AppLogger.log('insert into $table');
      return await db.insert(table, row,
          conflictAlgorithm: isReplace == true
              ? ConflictAlgorithm.replace
              : ConflictAlgorithm.fail);
    } catch (e) {
      AppLogger.log('fail insert into $e');
    }
    return null;
  }

  Future<List<Map<String, dynamic>>?> queryAllRows(
      String dBName, String table) async {
    try {
      Database db = await database;
      switch (dBName) {
        case databaseName:
          db = await database;
          break;
        case scheduleDatabaseName:
          db = await schedulerDatabase;
      }
      return await db.query(table);
    } catch (e) {
      print(e);
    }
    return null;
  }

  Future<List<Map<String, dynamic>>?> queryRows(String dBName, String table,
      String whereCondition, List<dynamic> arguments) async {
    try {
      Database db = await database;
      switch (dBName) {
        case databaseName:
          db = await database;
          break;
        case scheduleDatabaseName:
          db = await schedulerDatabase;
      }
      return await db.query(table, where: whereCondition, whereArgs: arguments);
    } catch (e) {
      print(e);
    }
    return null;
  }

  Future<int?> update(String dBName, String table, String whereCondition,
      List<dynamic> arguments, Map<String, dynamic> row) async {
    try {
      Database db = await database;
      switch (dBName) {
        case databaseName:
          db = await database;
          break;
        case scheduleDatabaseName:
          db = await schedulerDatabase;
      }
      final result = await db.update(table, row,
          where: whereCondition, whereArgs: arguments);
      AppLogger.log('update into $table $result');
      return result;
    } catch (e) {
      print(e);
    }
    return null;
  }

  Future<int?> delete(String dBName, String table, String whereCondition,
      List<dynamic> arguments) async {
    try {
      Database db = await database;
      switch (dBName) {
        case databaseName:
          db = await database;
          break;
        case scheduleDatabaseName:
          db = await schedulerDatabase;
      }
      final result =
          await db.delete(table, where: whereCondition, whereArgs: arguments);
      return result;
    } catch (e) {
      print(e);
    }
    return null;
  }

  Future<int?> insertWithConfig(
      String dBName, String table, Map<String, dynamic> row) async {
    try {
      Database db = await database;
      switch (dBName) {
        case databaseName:
          db = await database;
          break;
        case scheduleDatabaseName:
          db = await schedulerDatabase;
      }
      final result = await db.insert(table, row,
          conflictAlgorithm: ConflictAlgorithm.ignore);
      AppLogger.log('update into $table $result');
      return result;
    } catch (e) {
      print(e);
    }
    return null;
  }

  Future<int?> updateWithConfig(
    String dBName,
    String table,
    Map<String, dynamic> row,
    String whereCondition,
  ) async {
    try {
      Database db = await database;
      switch (dBName) {
        case databaseName:
          db = await database;
          break;
        case scheduleDatabaseName:
          db = await schedulerDatabase;
      }

      final result = await db.update(table, row,
          where: whereCondition, conflictAlgorithm: ConflictAlgorithm.ignore);
      AppLogger.log('update into $table $result');
      return result;
    } catch (e) {
      print(e);
    }
    return null;
  }

  Future<List<Map<String, dynamic>>?> rawQueryAllRows(
      String dBName, String query) async {
    try {
      Database db = await database;
      switch (dBName) {
        case databaseName:
          db = await database;
          break;
        case scheduleDatabaseName:
          db = await schedulerDatabase;
      }
      return await db.rawQuery(query);
    } catch (e) {
      print(e);
    }
    return null;
  }

  Future<int?> deleteAll(String dBName, String table) async {
    try {
      Database db = await database;
      switch (dBName) {
        case databaseName:
          db = await database;
          break;
        case scheduleDatabaseName:
          db = await schedulerDatabase;
      }
      return await db.delete(table);
    } catch (e) {
      print(e);
    }
    return null;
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

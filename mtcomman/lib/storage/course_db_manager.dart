import 'package:mtcomman/helpers/app_common.dart';
import 'package:mtcomman/utils/course_db_table_column.dart';
import 'package:sqflite/sqflite.dart';

import '../helpers/db_helper/course_db_helper.dart';

class CourseDBManager {
  CourseDBManager._privateConstructor();

  static final CourseDBManager instance = CourseDBManager._privateConstructor();

  static late Database _database;

  static const String createVNoteTableQuery = "${"create table if not exists ${CourseDBTableColumn.tableVNote}(${CourseDBTableColumn.columnVNoteId} TEXT ,${CourseDBTableColumn.columnVNoteProductContentCode} TEXT ,${CourseDBTableColumn.columnVNoteUserCode} TEXT ,${CourseDBTableColumn.columnVNotePosition} TEXT ,${CourseDBTableColumn.columnVNoteText} TEXT ,${CourseDBTableColumn.columnVNoteSeekBarProgress} TEXT ,${CourseDBTableColumn.columnVNoteTotalDuration} TEXT ,${CourseDBTableColumn.columnVNoteDatetime} TEXT ,${CourseDBTableColumn.columnVNoteMode} TEXT DEFAULT 'add',${CourseDBTableColumn.columnVNoteImportant} INTEGER  DEFAULT 0,${CourseDBTableColumn.columnVNoteIsSynced}"} INTEGER DEFAULT 0 )";

  static const String createVideoTimeTableQuery = "create table if not exists ${CourseDBTableColumn.tableVideoTime}(${CourseDBTableColumn.columnVideoTimeId} TEXT , ${CourseDBTableColumn.columnVideoUserCode} TEXT ,${CourseDBTableColumn.columnVideoStartDuration} INTEGER DEFAULT 0  ,${CourseDBTableColumn.columnVideoEndDuration} INTEGER DEFAULT 0  ,${CourseDBTableColumn.columnVideoPosition} INTEGER DEFAULT 0)";
  static const String createGamificationTableQuery = "create table if not exists ${CourseDBTableColumn.tableGamification}(${CourseDBTableColumn.columnGamificationProductCode} TEXT ,${CourseDBTableColumn.columnGamificationUserCode} TEXT ,${CourseDBTableColumn.columnGamificationSubjectCode} TEXT ,${CourseDBTableColumn.columnGamificationChapterCode} TEXT ,${CourseDBTableColumn.columnGamificationModuleCode} TEXT ,${CourseDBTableColumn.columnGamificationProductContentCode} TEXT ,${CourseDBTableColumn.columnGamificationSessionId} TEXT ,${CourseDBTableColumn.columnGamificationEventName} TEXT ,${CourseDBTableColumn.columnGamificationEventSeq} INTEGER ,${CourseDBTableColumn.columnGamificationCreatedDateTime} TEXT ,${CourseDBTableColumn.columnGamificationTestScore} TEXT ,${CourseDBTableColumn.columnGamificationRating} INTEGER ,${CourseDBTableColumn.columnGamificationSessionTimespent} INTEGER ,${CourseDBTableColumn.columnGamificationEventTimespent} INTEGER ,${CourseDBTableColumn.columnGamificationEventTotalTime} INTEGER ,${CourseDBTableColumn.columnGamificationIsSynced} INTEGER  DEFAULT 0 )";

  static const _databaseVersion = 1;
  static const String chapterActivationTable = "ChapterActivation";

  static const String createChapterActivationTableQuery =
      "CREATE TABLE IF NOT EXISTS $chapterActivationTable(UserCode TEXT, ProductCode TEXT, ChapterCode TEXT, BatchCode TEXT, Status INTEGER DEFAULT 0);";


  static const String createEOCSubAnswerSheetDetailsTableQuery= "CREATE TABLE IF NOT EXISTS EOCSubAnswersheetDetails (EOCSubjPaperCorrectionAnswersheetId INTEGER PRIMARY KEY AUTOINCREMENT, SubjAnswersheetServerId TEXT, SubjPaperCorrectionSummaryId TEXT, AnswersheetImagePath TEXT,AnswersheetImageName TEXT,CorrectionDetails TEXT,SheetSequenceNo TEXT, SheetSequenceName TEXT,CreatedOn TEXT,CreatedBy TEXT,ModifiedOn TEXT,ModifiedBy TEXT,IsDeleted INTEGER DEFAULT 0,IsSynced INTEGER DEFAULT 0,TestCode TEXT,TestTypeCode TEXT)";


  static Future<CourseDBManager> getInstance() async {
    return CourseDBManager.instance;
  }

// Initialize the database
  initDB() async {
        final path = await CourseDBHelper.getDatabasePath();
        return await openDatabase(
            path, version: _databaseVersion, onOpen: (db) {},
            onCreate: (Database db, int version) async {
              await db.execute(createEOCSubAnswerSheetDetailsTableQuery);
              await db.execute(createChapterActivationTableQuery);
              await db.execute(createVNoteTableQuery);
              await db.execute(createVideoTimeTableQuery);
              await db.execute(createGamificationTableQuery);
            });
  }

  //
  Future<Database> get database async {
    // if _database is null we instantiate it
    _database = await initDB();
    return _database;
  }

  Future<List<Map<String, dynamic>>?> queryAllRows(String table) async {
    try {
      Database db = await database;
      return await db.query(table);
    } catch (e) {
    }
    return null;
  }

  Future<List<Map<String, dynamic>>?>  rawQueryAllRows(String query) async {
    try {
      Database db = await database;
      return await db.rawQuery(query);
    } catch (e) {
      print(e);
    }
    return null;
  }

  Future<List<Map<String, dynamic>>?> rawQueryRows(
      String query1, String query2) async {
    try {
      Database db = await database;
      return await db.rawQuery(query1);
    } catch (e) {
      execute(query2);
    }
  }

  Future<List<Map<String, dynamic>>?> rawQueryRow(String query) async {
    try {
      Database db = await database;
      return await db.rawQuery(query);
    } catch (e) {
      AppLogger.log("error in rawQueryRows :$e");
    }
  }

  Future<void> execute(String query) async {
    try {
      Database db = await database;
      await db.execute(query);
    } catch (e) {
    }
  }

  Future<List<Map<String, dynamic>>?> queryRows(
      String table, String whereCondition, List<dynamic> arguments) async {
    try {
      Database db = await database;
      return await db.query(table, where: whereCondition, whereArgs: arguments);
    } catch (e) {
    }
    return null;
  }

  Future<int?> insertWithConfig(String table, Map<String, dynamic> row) async {
    try {
      Database db = await database;
      final result = await db.insert(table, row,
          conflictAlgorithm: ConflictAlgorithm.fail);
      return result;
    } catch (e) {
      AppLogger.log(" error in insertWithConfig : ${e}");
    }
    return null;
  }

  Future<int?> updateWithConfig(
    String table,
    Map<String, dynamic> row,
    String? whereCondition,
  ) async {
    try {
      Database db = await database;
      final result = await db.update(table, row,
          where: whereCondition, conflictAlgorithm: ConflictAlgorithm.fail);
      return result;
    } catch (e) {
      print(e);
    }
    return null;
  }

  Future<int?> delete(
    String table,
    String whereCondition,
  ) async {
    try {
      Database db = await database;

      final result = await db.delete(table, where: whereCondition);
      return result;
    } catch (e) {
      print(e);
    }
    return null;
  }
}

import 'dart:io';

import 'package:path/path.dart';
import 'package:path_provider/path_provider.dart';
import 'package:sqflite/sqflite.dart';

import '../helpers/app_logger.dart';
import '../utils/roboassess_db_table_column.dart';

class RoboAssessDBManager {
  RoboAssessDBManager._privateConstructor();

  static final RoboAssessDBManager instance =
      RoboAssessDBManager._privateConstructor();

  static Future<RoboAssessDBManager> getInstance() async {
    return RoboAssessDBManager.instance;
  }

  static late Database _roboAssessDatabase;

  static const _databaseVersion = 1;
  static const databaseName = "roboAssess.db";

  ///RoboAssess DB
  static const dynamicTestTable = "dynamic_test";

  String createDynamicTestTableQuery = '''
  CREATE TABLE IF NOT EXISTS $dynamicTestTable (
    ${RoboAssessDBTableColumn.colDynamicTestOnlineStudentAssignmentId} INTEGER,
    ${RoboAssessDBTableColumn.colDynamicTestTestId} TEXT,
    ${RoboAssessDBTableColumn.colDynamicTestOnlineAssignTestId} TEXT,
    ${RoboAssessDBTableColumn.colDynamicTestStudentUserCode} TEXT,
    ${RoboAssessDBTableColumn.colDynamicTestTestActualDuration} INTEGER,
    ${RoboAssessDBTableColumn.colDynamicTestTestAttemptedDuration}INTEGER,
    ${RoboAssessDBTableColumn.colDynamicTestTestTotalMarks} TEXT,
    ${RoboAssessDBTableColumn.colDynamicTestMarksObtained} TEXT,
    ${RoboAssessDBTableColumn.colDynamicTestTotalQuestion} TEXT,
    ${RoboAssessDBTableColumn.colDynamicTestSkipQuestionCount} TEXT,
    ${RoboAssessDBTableColumn.colDynamicTestRightAnswerCount} TEXT,
    ${RoboAssessDBTableColumn.colDynamicTestIncorrectAnswerCount} TEXT,
    ${RoboAssessDBTableColumn.colDynamicTestTestAttemptedDate} TEXT,
    ${RoboAssessDBTableColumn.colDynamicTestTestCompletedDate} TEXT,
    ${RoboAssessDBTableColumn.colDynamicTestTestCode} TEXT,
    ${RoboAssessDBTableColumn.colDynamicTestTestName} TEXT,
    ${RoboAssessDBTableColumn.colDynamicTestAssignTestDescription} TEXT,
    ${RoboAssessDBTableColumn.colDynamicTestSubjectCode} TEXT,
    ${RoboAssessDBTableColumn.colDynamicTestSubjectName} TEXT,
    ${RoboAssessDBTableColumn.colDynamicTestChapterCode} TEXT,
    ${RoboAssessDBTableColumn.colDynamicTestTestAssignStartDate} TEXT,
    ${RoboAssessDBTableColumn.colDynamicTestStartDate} TEXT,
    ${RoboAssessDBTableColumn.colDynamicTestStartTime} TEXT,
    ${RoboAssessDBTableColumn.colDynamicTestTestAssignEndDate} TEXT,
    ${RoboAssessDBTableColumn.colDynamicTestEndDate} TEXT,
    ${RoboAssessDBTableColumn.colDynamicTestEndTime} TEXT,
    ${RoboAssessDBTableColumn.colDynamicTestNoOfAttempt} TEXT,
    ${RoboAssessDBTableColumn.colDynamicTestTestPaperId} TEXT,
    ${RoboAssessDBTableColumn.colDynamicTestTestCategoryId} TEXT,
    ${RoboAssessDBTableColumn.colDynamicTestTestCategoryName} TEXT,
    ${RoboAssessDBTableColumn.colDynamicTestPaperId} TEXT,
    ${RoboAssessDBTableColumn.colDynamicTestProductCode} TEXT,
    ${RoboAssessDBTableColumn.colDynamicTestIsDemo} INTEGER DEFAULT 0,
    ${RoboAssessDBTableColumn.colDynamicTestIsShowFeedback} INTEGER DEFAULT 0,
    ${RoboAssessDBTableColumn.colDynamicTestIsShowSolutionImmediate} INTEGER DEFAULT 0,
    ${RoboAssessDBTableColumn.colDynamicTestAppliedTemplate} TEXT,
    ${RoboAssessDBTableColumn.colDynamicTestIsShowSolutionAfterTest} INTEGER DEFAULT 0,
    ${RoboAssessDBTableColumn.colDynamicTestIsTestResume} INTEGER DEFAULT 0,
    ${RoboAssessDBTableColumn.colDynamicTestOnlineStudentAssignmentPaperId} TEXT,
    ${RoboAssessDBTableColumn.colDynamicTestActive} INTEGER DEFAULT 0,
    ${RoboAssessDBTableColumn.colDynamicTestLastAttemptNumber} INTEGER DEFAULT 0,
    ${RoboAssessDBTableColumn.colDynamicTestSolutionActive} INTEGER DEFAULT 0,
    ${RoboAssessDBTableColumn.colDynamicTestFirstAttempt} TEXT,
    ${RoboAssessDBTableColumn.colDynamicTestLastAttempt} TEXT,
    ${RoboAssessDBTableColumn.colDynamicTestBestAttempt} TEXT,
    ${RoboAssessDBTableColumn.colDynamicTestSubjectivePaperHtml} TEXT,
    ${RoboAssessDBTableColumn.colDynamicTestSubjectiveSolutionHtml} TEXT,
    ${RoboAssessDBTableColumn.colDynamicIsViewSolution} INTEGER DEFAULT 0,
    ${RoboAssessDBTableColumn.colDynamicViewSolution} TEXT,
    ${RoboAssessDBTableColumn.colDynamicIsViewReport} INTEGER DEFAULT 0,
    ${RoboAssessDBTableColumn.colDynamicViewReport} TEXT,
    ${RoboAssessDBTableColumn.colDynamicIsViewDiagnostic} INTEGER DEFAULT 0,
    ${RoboAssessDBTableColumn.colDynamicViewDiagnostic} TEXT,
    ${RoboAssessDBTableColumn.colDynamicIsEmailDiagnostic} INTEGER DEFAULT 0,
    ${RoboAssessDBTableColumn.colDynamicEmailDiagnostic} TEXT,
    ${RoboAssessDBTableColumn.colDynamicIsDownloadDiagnostic} INTEGER DEFAULT 0,
    ${RoboAssessDBTableColumn.colDynamicDownloadDiagnostic} TEXT,
    ${RoboAssessDBTableColumn.colDynamicTestIsDeleted} INTEGER DEFAULT 0,
    ${RoboAssessDBTableColumn.colDynamicTestStatus} TEXT,
    ${RoboAssessDBTableColumn.colDynamicIsShowOmr} INTEGER DEFAULT 0,
    ${RoboAssessDBTableColumn.colDynamicIsShowQuestionSinglePage} INTEGER DEFAULT 0,
    ${RoboAssessDBTableColumn.colDynamicIsDownloadQuestions} INTEGER DEFAULT 0,
    ${RoboAssessDBTableColumn.colDynamicIsDownloadOmrPdf} INTEGER DEFAULT 0,
    ${RoboAssessDBTableColumn.colDynamicIsQuestionRandom} INTEGER DEFAULT 0,
    ${RoboAssessDBTableColumn.colDynamicHasOptionalQuestions} INTEGER DEFAULT 0,
    ${RoboAssessDBTableColumn.colDynamicMaxAnswerAllowed} INTEGER DEFAULT 0
  )
''';

  //
  Future<Database> get database async {
    // if _database is null we instantiate it
    _roboAssessDatabase = await initDB();
    return _roboAssessDatabase;
  }

  /// initialize DB
  initDB() async {
    Directory documentsDirectory = await getApplicationDocumentsDirectory();
    String path = join(documentsDirectory.path, databaseName);
    AppLogger.log("DBpath->$path");
    return await openDatabase(path, version: _databaseVersion, onOpen: (db) {},
        onCreate: (Database db, int version) async {
      await db.execute(createDynamicTestTableQuery);
    });
  }

  Future<int?> insert(String dBName, String table, Map<String, dynamic> row,
      bool isReplace) async {
    try {
      Database db = await database;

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

      return await db.query(table, where: whereCondition, whereArgs: arguments);
    } catch (e) {
      print(e);
    }
    return null;
  }

  Future<List<Map<String, dynamic>>?> rawQueryAllRows(String query) async {
    try {
      Database db = await database;
      return await db.rawQuery(query);
    } catch (e) {
      print(e);
    }
    return null;
  }

  Future<List<Map<String, dynamic>>?> rawQueryRows(String query) async {
    try {
      Database db = await database;
      return await db.rawQuery(query);
    } catch (e) {
      AppLogger.log("error in rawQueryRows :$e");
    }
  }

  Future<int?> update(String dBName, String table, String whereCondition,
      List<dynamic> arguments, Map<String, dynamic> row) async {
    try {
      Database db = await database;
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
      final result =
          await db.delete(table, where: whereCondition, whereArgs: arguments);
      return result;
    } catch (e) {
      print(e);
    }
    return null;
  }

  Future<int?> deleteAll(String dBName, String table) async {
    try {
      Database db = await database;

      return await db.delete(table);
    } catch (e) {
      print(e);
    }
    return null;
  }
}

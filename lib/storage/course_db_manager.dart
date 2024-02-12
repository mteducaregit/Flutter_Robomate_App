import 'package:sqflite/sqflite.dart';

import '../helpers/course_db_helper.dart';

class CourseDBManager {
  CourseDBManager._privateConstructor();

  static final CourseDBManager instance = CourseDBManager._privateConstructor();

  static late Database _database;

  static Future<CourseDBManager> getInstance() async {
    return CourseDBManager.instance;
  }

// Initialize the database
  initDB() async {
    final path = await CourseDBHelper.getDatabasePath();
    return _database = await openDatabase(path);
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
      print(e);
    }
    return null;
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
}

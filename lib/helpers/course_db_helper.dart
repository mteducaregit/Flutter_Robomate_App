import 'package:path/path.dart';
import 'package:robomate/models/book_list_model.dart';
import '../storage/course_db_manager.dart';

class CourseDBHelper {
  static String dbPath = '';
  static String dbName = '';

  //
  static const String tableSubject = 'Subject';

  // Dynamic database path
  static Future<String> getDatabasePath() async {
    return join(dbPath, dbName);
  }

  static Future<List<Subject>> getSubjectListForCourse(
      String? courseCode) async {
    CourseDBManager db = await CourseDBManager.getInstance();
    final listProductBatch = await db.queryAllRows(tableSubject);
    if (listProductBatch != null) {
      return List<Subject>.from(
          listProductBatch.map((x) => Subject.fromJson(x)));
    }
    return [];
  }
}

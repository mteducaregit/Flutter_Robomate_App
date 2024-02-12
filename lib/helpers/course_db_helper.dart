import 'package:path/path.dart';
import 'package:robomate/helpers/app_common.dart';
import 'package:robomate/models/book_list_model.dart';
import '../models/subject_list_model.dart';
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

  static Future<List<SubjectListModel>> getSubjectListForCourse(
      String? courseCode) async {
    CourseDBManager db = await CourseDBManager.getInstance();
    final listOfSubjects = await db.queryAllRows(tableSubject);
    AppLogger.log("listOfSubjects:$listOfSubjects");
    if (listOfSubjects != null) {
      return List<SubjectListModel>.from(
          listOfSubjects.map((x) => SubjectListModel.fromJson(x)));
    }
    return [];
  }
}

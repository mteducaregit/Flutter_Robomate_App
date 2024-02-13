import 'package:path/path.dart';
import 'package:robomate/helpers/app_common.dart';
import 'package:robomate/models/book_list_model.dart';
import '../models/subject_list_model.dart';
import '../models/topic_model.dart';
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
      String? productCode) async {
    CourseDBManager db = await CourseDBManager.getInstance();
    final listOfSubjects = await db.queryAllRows(tableSubject);
    AppLogger.log("listOfSubjects:$listOfSubjects");
    if (listOfSubjects != null) {
      return List<SubjectListModel>.from(
          listOfSubjects.map((x) => SubjectListModel.fromJson(x)));
    }
    return [];
  }

  static Future<List<TopicModel>> getTopicList(
      String chapterCode, String subjectCode, String userCode) async {
    CourseDBManager db = await CourseDBManager.getInstance();
    String query = '''
  SELECT DISTINCT c.TopicCode, c.TopicDisplayName
  FROM ContentStructure cs
  INNER JOIN Topic c ON cs.TopicCode = c.TopicCode
  WHERE (cs.TopicCode IS NOT NULL OR cs.TopicCode != '')
    AND cs.SubjectCode='$subjectCode'
    AND cs.ChapterCode='$chapterCode'
    AND c.IsDeleted ='0'
  ORDER BY c.TopicSequenceNo;
''';

    final topicList = await db.queryAllRows(query);
    AppLogger.log("topicList:$topicList");
    if (topicList != null) {
      return List<TopicModel>.from(
          topicList.map((x) => TopicModel.fromJson(x)));
    }
    return [];
  }
}

import 'package:path/path.dart';
import 'package:robomate/helpers/app_common.dart';
import 'package:robomate/models/book_list_model.dart';
import 'package:robomate/models/chapter_module_model.dart';
import 'package:robomate/models/product_content_details_model.dart';
import '../../models/chapter_model.dart';
import '../../models/subject_list_model.dart';
import '../../models/topic_model.dart';
import '../../storage/course_db_manager.dart';
import '../../utils/course_db_table_column.dart';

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

  static Future<List<ChapterModel>> getChapterList(
      {required String subjectCode, required String userCode}) async {
    CourseDBManager db = await CourseDBManager.getInstance();

    String query = '''
  SELECT DISTINCT c.ChapterCode, c.ChapterDisplayName, ca.Status
  FROM ContentStructure cs
  INNER JOIN Chapter c ON cs.ChapterCode = c.ChapterCode
  LEFT JOIN ChapterActivation ca ON ca.ChapterCode = c.ChapterCode AND ca.UserCode = '$userCode'
  WHERE (cs.ChapterCode IS NOT NULL OR cs.ChapterCode != '')
    AND cs.SubjectCode='$subjectCode'
    AND c.IsDeleted ='0'
  ORDER BY c.ChapterSequenceNo
''';
    AppLogger.log("query:$query");
    final chapterList = await db.rawQueryAllRows(query);
    AppLogger.log("chapterList:$chapterList");
    if (chapterList != null) {
      return List<ChapterModel>.from(
          chapterList.map((x) => ChapterModel.fromJson(x)));
    }
    return [];
  }

  static Future<List<ChapterModuleModel>> getChapterModuleList(
      String chapterCode,
      String topicCode,
      String subTopicCode,
      String type,
      String userCode) async {
    try {
      CourseDBManager db = await CourseDBManager.getInstance();
      String query = '';
      query = switch (type) {
        "subtopic" =>
          "select distinct CS.ChapterCode,cs.LessonPlanCode,CS.TopicCode,CS.SubTopicCode,CS.ModuleCode,CS.ProductContentAVChanged,CS.ProductContentDownloadState,CS.ProductContentVidPlayResumeWindow,CS.ProductContentVidPlayResumePos, M.ModuleDisplayName , CS.ContentTypeCode, sa.ContentAccessCount from ContentStructure CS inner join Module M  on CS.ModuleCode = M.ModuleCode and (CS.ModuleCode!=null or CS.ModuleCode != '') and CS.ChapterCode = '$chapterCode'  and TopicCode= '$topicCode' and CS.SubTopicCode = '$subTopicCode' and cs.IsDeleted =0 and CS.ContentTypeCode in ('01','09','10','11','12')  left join  StudentContentActivitySummaryDetails sa on sa.ProductContentCode = CS.ProductContentCode  and  sa.StudentUserCode = '$userCode'  group by CS.ChapterCode,CS.TopicCode,CS.SubTopicCode,CS.ModuleCode order by M.ModuleSequenceNo",
        "topic" =>
          "select distinct CS.ChapterCode,cs.LessonPlanCode,CS.TopicCode,CS.SubTopicCode,CS.ModuleCode,CS.ProductContentAVChanged,CS.ProductContentDownloadState,CS.ProductContentVidPlayResumeWindow,CS.ProductContentVidPlayResumePos, M.ModuleDisplayName , CS.ContentTypeCode, sa.ContentAccessCount from ContentStructure CS inner join Module M on CS.ModuleCode = M.ModuleCode and (CS.ModuleCode!=null or CS.ModuleCode!='')  and (CS.SubTopicCode=null or CS.SubTopicCode='') and CS.ChapterCode = '$chapterCode' and TopicCode= '$topicCode' and cs.IsDeleted ='0' and CS.ContentTypeCode in ('01','09','10','11','12')  left join  StudentContentActivitySummaryDetails sa on sa.ProductContentCode = CS.ProductContentCode  and  sa.StudentUserCode = '$userCode'  group by CS.ChapterCode,CS.TopicCode,CS.ModuleCode order by M.ModuleSequenceNo",
        "chapter" =>
          "select distinct CS.ChapterCode,cs.LessonPlanCode,CS.TopicCode,CS.SubTopicCode,CS.ModuleCode,CS.ProductContentAVChanged,CS.ProductContentDownloadState ,CS.ProductContentVidPlayResumeWindow,CS.ProductContentVidPlayResumePos, M.ModuleDisplayName , CS.ContentTypeCode, sa.ContentAccessCount from ContentStructure CS inner join Module M on CS.ModuleCode = M.ModuleCode and (CS.TopicCode=null or CS.TopicCode='') and (CS.ModuleCode!=null or CS.ModuleCode!='') and CS.ChapterCode = '$chapterCode' and cs.IsDeleted ='0' and CS.ContentTypeCode in ('01','09','10','11','12') left join  StudentContentActivitySummaryDetails sa on sa.ProductContentCode = CS.ProductContentCode and sa.StudentUserCode = '$userCode' group by CS.ChapterCode,CS.ModuleCode order by M.ModuleSequenceNo",
        _ =>
          "select distinct CS.ChapterCode,cs.LessonPlanCode,CS.TopicCode,CS.SubTopicCode,CS.ModuleCode,CS.ProductContentAVChanged,CS.ProductContentDownloadState ,CS.ProductContentVidPlayResumeWindow,CS.ProductContentVidPlayResumePos, M.ModuleDisplayName, CS.ContentTypeCode, sa.ContentAccessCount from ContentStructure CS inner join Module M on CS.ModuleCode = M.ModuleCode and (CS.ModuleCode!=null or CS.ModuleCode!='') and cs.IsDeleted ='0' and M.ModuleDisplayName like '%$chapterCode%'  and CS.SubjectCode ='$topicCode' and CS.ContentTypeCode in ('01','09','10','11','12')  left join  StudentContentActivitySummaryDetails sa on sa.ProductContentCode = CS.ProductContentCode  and  sa.StudentUserCode = '$userCode'  left join ChapterActivation ca on ca.ChapterCode = CS.ChapterCode where ca.ChapterCode is null or ca.Status = 0  group by CS.ChapterCode,CS.ModuleCode order by M.ModuleSequenceNo"
      };
      AppLogger.log("ChapterModule query:$query");

      final chapterModuleList = await db.rawQueryAllRows(query);
      AppLogger.log("ChapterModuleList:$chapterModuleList");
      if (chapterModuleList != null) {
        return List<ChapterModuleModel>.from(
            chapterModuleList.map((x) => ChapterModuleModel.fromJson(x)));
      }
    } catch (e) {
      AppLogger.log(" error in getModuleList query --> $e");
    }
    return [];
  }

  static Future<void> insertColumnIfNotAvailableInTable(
      String tableName, String columnName, String columnType) async {
    CourseDBManager db = await CourseDBManager.getInstance();
    String query = "";
    try {
      query = "SELECT $columnName FROM $tableName";
      db.rawQueryRows(
          query, "ALTER TABLE $tableName ADD COLUMN $columnName $columnType");
    } catch (e) {
      AppLogger.log("error in insertColumnIfNotAvailableInTable :$e");
      // db.execute("ALTER TABLE $tableName ADD COLUMN $columnName $columnType");
    }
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
    AppLogger.log("query:$query");

    final topicList = await db.rawQueryAllRows(query);
    AppLogger.log("topicList:$topicList");
    if (topicList != null) {
      return List<TopicModel>.from(
          topicList.map((x) => TopicModel.fromJson(x)));
    }
    return [];
  }

  static Future<List<ProductContentDetailModel>> getContentList(
      String modelCode, String contentTypeCode, String userCode) async {
    CourseDBManager db = await CourseDBManager.getInstance();
    String query =
        " SELECT distinct c.*, s.ContentAccessCount,s.Rating,s.VNotesData, t.TestStatus,t.SolutionStatus, te.PaperTotalMarks,t.TestAttemptedCount, te.IsTextSolution, te.IsAVSolution ,te.TestUpdateStatus, m.ModuleDisplayName  FROM ContentStructure c  inner join Module m on c.ModuleCode = m.ModuleCode  left outer join ( select ProductContentCode, sum(ContentAccessCount) 'ContentAccessCount', Rating, VNotesData from StudentContentActivitySummaryDetails where StudentuserCode = '$userCode' group by ProductContentCode) s on c.ProductContentCode = s.ProductContentCode left outer join (select  ProductContentCode,TestStatus, SolutionStatus, sum(TestAttemptedCount)  'TestAttemptedCount'  from TestScoreSummaryDetails  where  StudentuserCode = '$userCode' group by ProductContentCode  ) t on c.ProductContentCode =  t.ProductContentCode  left outer join Test te on te.TestCode = c.TestCode   WHERE c.ModuleCode='$modelCode' and c.ContentTypeCode='$contentTypeCode' and c.IsDeleted ='0'";
    AppLogger.log("query:$query");

    final contentList = await db.rawQueryAllRows(query);
    AppLogger.log("contentList:$contentList");
    if (contentList != null) {
      return List<ProductContentDetailModel>.from(
          contentList.map((x) => ProductContentDetailModel.fromMap(x)));
    }
    return [];
  }

  static Future<List<String>> getContentTypeCode(
    String modelCode,
  ) async {
    CourseDBManager db = await CourseDBManager.getInstance();
    String query =
        "SELECT DISTINCT ContentTypeCode FROM ${CourseDBTableColumn.tableContentStructure} WHERE ModuleCode = '$modelCode' ";
    AppLogger.log("query:$query");

    final contentTypeCode = await db.rawQueryAllRows(query);
    AppLogger.log("contentTypeCode:$contentTypeCode");
    if (contentTypeCode != null) {
      return List<String>.from(contentTypeCode
          .map((x) => ProductContentDetailModel.fromJson(x).contentTypeCode));
    }
    return [];
  }

  static Future<String> getHtmlData(String productContentCode) async {
    CourseDBManager db = await CourseDBManager.getInstance();
    String query =
        "SELECT * FROM ${CourseDBTableColumn.tableHTMLContent} WHERE ${CourseDBTableColumn.columnHTMLContentProductCode} = '$productContentCode' ;";
    AppLogger.log("query:$query");

    final content = await db.rawQueryAllRows(query);
    AppLogger.log("getHtmlData:$content");
    return content.toString();
  }
}

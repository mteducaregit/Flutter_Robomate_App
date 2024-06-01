import 'dart:convert';
import 'dart:ffi';

import 'package:path/path.dart';
import 'package:robomate/helpers/app_common.dart';
import 'package:robomate/models/activity_child_model.dart';
import 'package:robomate/models/attandance_summary_model.dart';
import 'package:robomate/models/book_list_model.dart';
import 'package:robomate/models/chapter_activation_model.dart';
import 'package:robomate/models/chapter_module_model.dart';
import 'package:robomate/models/graph_chapter_model.dart';
import 'package:robomate/models/lecture_model.dart';
import 'package:robomate/models/lms_model.dart';
import 'package:robomate/models/product_content_details_model.dart';
import 'package:robomate/models/revision_model.dart';
import 'package:robomate/models/sub_topic_model.dart';
import 'package:robomate/models/subject_test_summary_model.dart';
import 'package:robomate/models/test_model.dart';
import 'package:robomate/models/user_activity_test_details_model.dart';
import 'package:robomate/utils/session_manager.dart';
import 'package:robomate/utils/utils.dart';
import 'package:sprintf/sprintf.dart';
import 'package:sqflite/sqflite.dart';
import '../../models/VNoteModel.dart';
import '../../models/chapter_model.dart';
import '../../models/lesson_plan_model.dart';
import '../../models/question_model.dart';
import '../../models/subject_list_model.dart';
import '../../models/subjective_answer_sheet_model.dart';
import '../../models/topic_model.dart';
import '../../models/user_activity_content_details_model.dart';
import '../../models/user_activity_lecture_details_model.dart';
import '../../storage/course_db_manager.dart';
import '../../utils/course_db_table_column.dart';
import '../../utils/enums/content_location.dart';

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
      List<SubjectListModel> subjectList = List<SubjectListModel>.from(
          listOfSubjects.map((x) => SubjectListModel.fromJson(x)));

      for (SubjectListModel subject in subjectList) {
        subject.percentage = await getPercentageCovered(
            subjectCode: subject.subjectCode,
            userCode: SessionManager.instance.userModel.userCode);
      }
      return subjectList;
    }
    return [];
  }

  static Future<double> getPercentageCovered(
      {String? subjectCode, String? userCode}) async {
    double percentCount = 0;
    CourseDBManager db = await CourseDBManager.getInstance();

    String query =
        "select  SUM(CASE WHEN c.ContentTypeCode = '01'  or c.ContentTypeCode = '09'   or c.ContentTypeCode = '10'   or c.ContentTypeCode = '11' THEN 1 else 0 end) 'AV Lecture',  SUM( CASE WHEN c.ContentTypeCode = '02'  or c.ContentTypeCode = '04' or c.ContentTypeCode = '05'  or c.ContentTypeCode = '06' or c.ContentTypeCode = '12' THEN 1 else 0 end) 'EOM',  count(s.ProductContentCode) , count(t.ProductContentCode) from ContentStructure  c   left outer join StudentContentActivitySummaryDetails s on c.ProductContentCode = s.ProductContentCode and s.studentusercode = '$userCode' left outer join TestScoreSummaryDetails t on c.ProductContentCode =  t.ProductContentCode  and t.TestTotalMarks is not null  and t.studentusercode = '${userCode ?? ""}' where c.SubjectCode ='${subjectCode ?? ""}' and c.ContentTypeCode in('01','02','04','05','06','09','10','11','12') ";

    final contentList = await db.rawQueryRow(query);
    if (contentList?.isNotEmpty == true) {
      var content = contentList?.first;
      int avCount = content?["AV Lecture"];
      int testCount = content?["EOM"];
      int avViwedCount = content?["count(s.ProductContentCode)"];
      int textViewCount = content?["count(t.ProductContentCode)"];
      double totalContents = avCount.toDouble() + testCount.toDouble();
      double viewedCount = avViwedCount.toDouble() + textViewCount.toDouble();
      percentCount = (viewedCount / totalContents) * 100;
    }
    return percentCount;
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

  static Future<void> insertTableIfNotAvailableInTable(String query) async {
    CourseDBManager db = await CourseDBManager.getInstance();
    try {
      db.rawQueryAllRows(query);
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
 static Future<int> getVideoPauseDuration({String? modelCode,String? userCode})
 async{
   CourseDBManager db = await CourseDBManager.getInstance();
 try {
   String query =
       "SELECT  videoPosition FROM ${CourseDBTableColumn
       .tableVideoTime} WHERE ${CourseDBTableColumn.columnVideoTimeId} = '$modelCode' AND  ${CourseDBTableColumn.columnVideoUserCode} = '$userCode ";
   AppLogger.log("query:$query");

   final videoPostion = await db.rawQueryRow(query);
   AppLogger.log("getVideoPauseDuration before  : $videoPostion");
    var  position = videoPostion?.first["videoPosition"] ?? 0;
   AppLogger.log("getVideoPauseDuration  after  : $position");

 return position;
 }catch(e)
   {
      return  0;
   }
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

  static Future<List<String>> getSubjectNameOfChapter(
      String chapterCode) async {
    List<String> strChapterName = ["", ""];

    CourseDBManager db = await CourseDBManager.getInstance();
    String query =
        "select distinct c.ChapterDisplayName,s.SubjectDisplayName from ContentStructure cs inner join Chapter c on cs.ChapterCode = c.ChapterCode inner join Subject s on cs.SubjectCode = s.SubjectCode where c.ChapterCode = '$chapterCode'";

    final content = await db.rawQueryAllRows(query);
    if (content?.isNotEmpty ?? false) {
      strChapterName[0] = content?[0]['ChapterDisplayName'];
      strChapterName[1] = content?[0]['SubjectDisplayName'];
    }
    AppLogger.log("getSubjectNameOfChapter:$content");
    return strChapterName;
  }

  static Future<void> manipulateChapterActivation(
      List<ActivationDetails> chapterList,
      String userCode,
      String productCode) async {
    try {
      CourseDBManager db = await CourseDBManager.getInstance();
      for (var chapter in chapterList) {
        Map<String, dynamic> cv = {
          'UserCode': userCode,
          'ProductCode': productCode,
          'ChapterCode': chapter.chapterCode,
          'Status': chapter.isLock == true ? 1 : 0,
        };

        String whereClause =
            "chapter_code = '${chapter.chapterCode}' AND user_code = '$userCode' AND product_code = '$productCode'";
        bool? isRecordExists = await _isRecordExists(
          'chapter_activation',
          columnName: 'ChapterCode',
          where: whereClause,
        );

        if (!isRecordExists) {
          await db.insertWithConfig(
            'chapter_activation',
            cv,
          );
        } else {
          await db.updateWithConfig(
            'chapter_activation',
            cv,
            whereClause,
          );
        }
      }
    } catch (e) {}
  }

  static Future<bool> _isRecordExists(String table,
      {String? columnName, required String where}) async {
    CourseDBManager db = await CourseDBManager.getInstance();

    try {
      var count = await db.rawQueryAllRows(
          "SELECT COUNT($columnName) FROM $table WHERE $where");
      var v = count?.first;
      return v?.values.first > 0;
    } catch (e) {
      return false;
    }
  }

  static Future<List<bool>> getTestTabStatus(String chapterCode) async {
    AppLogger.log("getTestTabStatus  ${chapterCode}");

    List<bool> testStatusList = [];
    bool modelTestAvailable = await _isRecordExists(
        CourseDBTableColumn.tableContentStructure,
        columnName: CourseDBTableColumn.columnProductContentCode,
        where:
            "ChapterCode='$chapterCode' and ContentTypeCode = '02' and IsDeleted ='0'");

    bool lectureTestAvailable = await _isRecordExists(
        CourseDBTableColumn.tableContentStructure,
        columnName: CourseDBTableColumn.columnProductContentCode,
        where:
            "ChapterCode='$chapterCode' and ContentTypeCode = '04' and IsDeleted ='0'");

    bool chapterTestAvailable = await _isRecordExists(
        CourseDBTableColumn.tableContentStructure,
        columnName: CourseDBTableColumn.columnProductContentCode,
        where:
            "ChapterCode='$chapterCode' and ContentTypeCode in('05','06')  and IsDeleted ='0'");

    testStatusList.add(modelTestAvailable);
    testStatusList.add(lectureTestAvailable);
    testStatusList.add(chapterTestAvailable);
    AppLogger.log(
        "getTestTabStatus   testStatusList  modelTestAvailable: ${modelTestAvailable}");
    AppLogger.log(
        "getTestTabStatus   testStatusList  lectureTestAvailable: ${lectureTestAvailable}");
    AppLogger.log(
        "getTestTabStatus   testStatusList  chapterTestAvailable: ${chapterTestAvailable}");

    return testStatusList;
  }

  static Future<List<ProductContentDetailModel>?> getContentChapterWiseTestList(
      {required String userCode,
      required String productCode,
      required String chapterCode,
      required String contentTypeCode,
      required String centerCode,
      required String batchCode}) async {
    CourseDBManager db = await CourseDBManager.getInstance();

    try {
      String query =
          " SELECT distinct c.*,t.TestStatus,t.SolutionStatus, te.PaperTotalMarks,t.TestAttemptedCount  FROM ContentStructure c  left outer join (select  ProductContentCode,TestStatus, SolutionStatus, sum(TestAttemptedCount)  'TestAttemptedCount' from TestScoreSummaryDetails  where  StudentuserCode = '$userCode' and CenterCode = '$centerCode' and BatchCode = '$batchCode' group by ProductContentCode  ) t on c.ProductContentCode =  t.ProductContentCode  left outer join Test te on te.TestCode = c.TestCode  WHERE c.ChapterCode='$chapterCode' and c.ContentTypeCode in ($contentTypeCode) and c.IsDeleted ='0'";
      if (contentTypeCode.isNotEmpty &&
          contentTypeCode.equalsIgnoreCase("02")) {
        query =
            " SELECT distinct c.*,t.TestStatus,t.SolutionStatus, te.PaperTotalMarks,t.TestAttemptedCount, m.ModuleDisplayName   FROM ContentStructure c  inner join Module m on c.ModuleCode = m.ModuleCode  left outer join (select  ProductContentCode,TestStatus, SolutionStatus, sum(TestAttemptedCount)  'TestAttemptedCount' from TestScoreSummaryDetails  where  StudentuserCode = '$userCode' and CenterCode = '$centerCode' and BatchCode = '$batchCode' group by ProductContentCode  ) t on c.ProductContentCode =  t.ProductContentCode  left outer join Test te on te.TestCode = c.TestCode  WHERE c.ChapterCode='$chapterCode' and c.ContentTypeCode='$contentTypeCode' and c.IsDeleted ='0'";
      }
      final content = await db.rawQueryAllRows(query);
      if (content != null) {
        return List<ProductContentDetailModel>.from(
            content.map((x) => ProductContentDetailModel.fromMap(x)));
      }
      return [];
    } catch (e) {
      return [];
    }
  }

  static Future<List<SubjectiveAnswerSheetModel>?> getSubjectiveAnswerSheetList(
      {required String? userCode,
      required String? testCode,
      required String? testTypeCode}) async {
    CourseDBManager db = await CourseDBManager.getInstance();
    String tableName = '';
    String columnName = "";
    try {
      if (testTypeCode.toString().equalsIgnoreCase("04")) {
        tableName = CourseDBTableColumn.tableEOLSubjAnswerSheetDetails;
        columnName = CourseDBTableColumn.columnEolSubjectAnswerSheetId;
      } else if (testTypeCode.toString().equalsIgnoreCase("05") ||
          testTypeCode.toString().equalsIgnoreCase("06")) {
        tableName = CourseDBTableColumn.tableEOCSubjAnswerSheetDetails;
        columnName = CourseDBTableColumn.columnEocSubjectAnswerSheetId;
      }

      String query =
          "select c.* from $tableName c  left outer join SubjectiveTestScoreSummaryDetails s on c.SubjPaperCorrectionSummaryId = s.SubjPaperCorrectionSummaryId where c.TestCode ='${testCode!}' and s.StudentUserCode ='${userCode!}' ORDER BY c.${CourseDBTableColumn.columnSheetSequenceNo};";
      final content = await db.rawQueryAllRows(query);
      if (content != null) {
        return List<SubjectiveAnswerSheetModel>.from(content
            .map((x) => SubjectiveAnswerSheetModel.fromJson(x, columnName)));
      }
      return [];
    } catch (e) {
      return [];
    }
  }

  static Future<TestModel?> getTestCodeWiseTestList(testCode) async {
    try {
      CourseDBManager db = await CourseDBManager.getInstance();

      String query =
          "${"select * from ${CourseDBTableColumn.tableTest} where TestCode = '" + testCode}' and IsDeleted = '0'";
      final content = await db.rawQueryAllRows(query);
      if (content != null) {
        return List<TestModel>.from(content.map((x) => TestModel.fromMap(x)))
            .first;
      }
    } catch (e) {
      return null;
    }
    return null;
  }

  static Future<bool?> isSubjectiveTestUploaded(
      {String? testCode, String? userCode}) async {
    try {
      CourseDBManager db = await CourseDBManager.getInstance();

      String query =
          "Select SubjPaperCorrectionSummaryId from ${CourseDBTableColumn.tableSubjectTestSummaryDetails} where TestCode = '$testCode' AND StudentUserCode = '$userCode' AND IsSynced = 1";
      final content = await db.rawQueryAllRows(query);

      if (content != null) {
        if (content.firstOrNull?.isNotEmpty ?? false) {
          return true;
        }
      }
    } catch (e) {
      return false;
    }
    return false;
  }

  static Future<SubjectiveTestSummaryModel?> getSubjectiveAnswerSummeryVo(
      {required String testCode, required String userCode}) async {
    try {
      CourseDBManager db = await CourseDBManager.getInstance();
      String query =
          "select * from SubjectiveTestScoreSummaryDetails where TestCode ='$testCode' and StudentUserCode ='$userCode';";
      final content = await db.rawQueryAllRows(query);

      if (content != null) {
        return List<SubjectiveTestSummaryModel>.from(
                content.map((x) => SubjectiveTestSummaryModel.fromJson(x, "")))
            .first;
      }
    } catch (e) {
      return null;
    }
    return null;
  }

  static Future<List<SubjectiveAnswerSheetModel>?>
      getSubjectiveAnswersheetList({
    required String userCode,
    required String testCode,
    required String testTypeCode,
  }) async {
    try {
      CourseDBManager db = await CourseDBManager.getInstance();
      String tableName = "";
      String columnName = "";

      if (testTypeCode.equalsIgnoreCase("04")) {
        tableName = CourseDBTableColumn.tableEOLSubjAnswerSheetDetails;
        columnName = CourseDBTableColumn.columnEolSubjectAnswerSheetId;
      } else if (testTypeCode.equalsIgnoreCase("06")) {
        tableName = CourseDBTableColumn.tableEOCSubjAnswerSheetDetails;
        columnName = CourseDBTableColumn.columnEocSubjectAnswerSheetId;
      }

      String query =
          "select c.* from $tableName c  left outer join SubjectiveTestScoreSummaryDetails s on c.SubjPaperCorrectionSummaryId = s.SubjPaperCorrectionSummaryId where c.TestCode ='$testCode' and s.StudentUserCode ='$userCode' ORDER BY c.${CourseDBTableColumn.columnSheetSequenceNo};";

      final content = await db.rawQueryAllRows(query);

      if (content != null) {
        return List<SubjectiveAnswerSheetModel>.from(content
            .map((x) => SubjectiveAnswerSheetModel.fromJson(x, columnName)));
      }
    } catch (e) {
      return null;
    }
    return null;
  }

  static Future<String?> getTestSummaryDetails({
    required String productContentCode,
    required String userCode,
  }) async {
    String? strTest;

    try {
      CourseDBManager db = await CourseDBManager.getInstance();
      String query =
          "${"select s.TestBestScoreObtained,i2.MarksObtained, i.MarksObtained, s.TestAttemptedCount ,i2.TestScoreIndividualDetailsId,i.TestScoreIndividualDetailsId from (select max(Marksobtained) 'TestBestScoreObtained', min(AttemptedTestDate) 'Mi', Max(AttemptedTestDate) 'Mx', count(1) 'TestAttemptedCount' from TestScoreIndividualDetails where  StudentuserCode = '$userCode'  and ProductContentCode = '$productContentCode') s  inner join TestScoreIndividualDetails i on s.Mx = i.AttemptedTestDate and i.StudentuserCode = '$userCode'  and i.ProductContentCode = '$productContentCode'  inner join TestScoreIndividualDetails i2 on i2.AttemptedTestDate = s.Mi and i2.StudentuserCode = '$userCode'  and i2.ProductContentCode = '$productContentCode"}' ;";
      final content = await db.rawQueryAllRows(query);

      if (content != null) {
        strTest =
            "${content.elementAtOrNull(0)},${content.elementAtOrNull(1)},${content.elementAtOrNull(2)},${content.elementAtOrNull(3)},${content.elementAtOrNull(4)},${content.elementAtOrNull(5)}";

        return strTest;
      }
    } catch (e) {
      return strTest;
    }
    return strTest;
  }

  static Future<bool> manipulateRevisionDetails(
      RevisionModel model, String userCode) async {
    try {
      CourseDBManager db = await CourseDBManager.getInstance();
      final content;
      AppLogger.log(" manipulateRevisionDetails  :${model.thumbPath}");
      Map<String, dynamic> values = {
        CourseDBTableColumn.columnRevisionName: model.revisionName,
        CourseDBTableColumn.columnRevisionProductContentCode:
            model.productContentCode,
        CourseDBTableColumn.columnRevisionSubjectCode: model.subjectCode,
        CourseDBTableColumn.columnRevisionUserCode: userCode,
        CourseDBTableColumn.columnRevisionThumbPath: model.thumbPath,
      };
      String whereClause =
          "${CourseDBTableColumn.columnRevisionProductContentCode} = '${model.productContentCode ?? ""}'  AND ${CourseDBTableColumn.columnRevisionUserCode} = '$userCode' ;";
      AppLogger.log(" manipulateRevisionDetails  : ${whereClause}");
      bool? isRecordExists = await _isRecordExists(
        CourseDBTableColumn.tableRevision,
        columnName: CourseDBTableColumn.columnRevisionProductContentCode,
        where: whereClause,
      );

      if (!isRecordExists) {
        content = await db.insertWithConfig(
          CourseDBTableColumn.tableRevision,
          values,
        );
      } else {
        content = await db.updateWithConfig(
          CourseDBTableColumn.tableRevision,
          values,
          whereClause,
        );
      }

      return true;
    } catch (e) {
      return false;
    }
  }

  static Future<List<RevisionModel>?> getRevisionList(
      String userCode, String subjectCode) async {
    List<RevisionModel> list = [];

    String query =
        "Select r.*, c.*,s.ContentAccessCount,s.VNotesData ,ca.status from Revision r left join ContentStructure c on c.ProductContentCode = r.ProductContentCode   left join ChapterActivation ca on ca.ChapterCode = c.ChapterCode  and ca.UserCode = '$userCode' left outer join ( select ProductContentCode, sum(ContentAccessCount) 'ContentAccessCount', Rating, VNotesData from StudentContentActivitySummaryDetails where StudentuserCode = '$userCode' group by ProductContentCode) s on c.ProductContentCode = s.ProductContentCode  where r.UserCode = '$userCode' and r.SubjectCode = '$subjectCode' order by r.Sequence";
    AppLogger.log("getRevisionList  query : ${query}");
    CourseDBManager db = await CourseDBManager.getInstance();
    var content = await db.rawQueryAllRows(query);

    if (content != null) {
      for (var data in content) {
        RevisionModel model = RevisionModel();
        model.subjectCode = data["SubjectCode"];
        model.productContentCode = data["ProductContentCode"];
        model.contentAccessCount = data["ContentAccessCount"];
        model.moduleCode = data["ModuleCode"];
        model.productContentFileUrl = data["ProductContentFileUrl"];
        model.dimension2 = data["Dimension2"];
        model.dimension2Value = data["Dimension2Value"];
        model.dimension2Unit = data["Dimension2Unit"];
        model.dimension3 = data["Dimension3"];
        model.dimension3Value = data["Dimension3Value"];
        model.dimension3Unit = data["Dimension3Unit"];
        model.isAvChanged = data["ProductContentAVChanged"] == 1 ? true : false;
        model.revisionName = data['RevisionName'];
        model.sequence = data['Sequence'];
        model.thumbPath = data['ThumbPath'];
        model.isLocked = data['Status'] ?? false;
        model.isRevisionAdded =
            await isRevisionAdded(model.productContentCode ?? "");

        list.add(model);
      }
      return list;
    }
  }

  static Future<bool> isRevisionAdded(
      String productContentCodeAVLecture) async {
    String query =
        "SELECT COUNT(${CourseDBTableColumn.columnRevisionProductContentCode}) FROM ${CourseDBTableColumn.tableRevision} WHERE ${CourseDBTableColumn.columnRevisionProductContentCode} = '$productContentCodeAVLecture';";

    CourseDBManager db = await CourseDBManager.getInstance();

    var content = await db.rawQueryAllRows(query);
    if (content != null) {
      if (content.isNotEmpty) {
        return true;
      }
    }
    return false;
  }

  static Future<bool> deleteRevisionListItem(
      String productContentCode, String userCode) async {
    String query = "Delete from Revision where  ProductContentCode = '" +
        productContentCode +
        "' and " +
        " UserCode = '" +
        userCode +
        "' ";
    CourseDBManager db = await CourseDBManager.getInstance();
    await db.rawQueryAllRows(query);

    return true;
  }

  static Future<void> setRevisionSequence(
      int sequence, String productContentCode) async {
    CourseDBManager db = await CourseDBManager.getInstance();
    Map<String, dynamic> cv = {
      CourseDBTableColumn.columnRevisionSequence: sequence,
    };
    String whereClause =
        "${CourseDBTableColumn.columnRevisionProductContentCode} = '$productContentCode'";
    await db.updateWithConfig(
      CourseDBTableColumn.tableRevision,
      cv,
      whereClause,
    );
  }

  static Future<bool> searchDataInRevisionList(
      String productContentCode) async {
    try {
      String query =
          "SELECT  * FROM ${CourseDBTableColumn.tableRevision} WHERE ${CourseDBTableColumn.columnRevisionProductContentCode}='${productContentCode}' ;";
      CourseDBManager db = await CourseDBManager.getInstance();
      var content = await db.rawQueryAllRows(query);

      return content != null ? true : false;
    } catch (e) {
      return false;
    }
  }

  static Future<String?> isLectureScheduled(String date, int type) async {
    String query = "";

    switch (type) {
      case 1:
        {
          query =
              "select t.StopTime  from TimeTable t  inner join LESSONPLAN l on t.LessonPlanCode = l.LessonPlanCode  where t.StartTime LIKE '%$date%' and t.IsDeleted= '0' order by t.StopTIme desc";
        }
        break;
      case 2:
        {
          query =
              "select t.StopTime  from TimeTable t  inner join CustomLessonPlan l on t.LessonPlanCode = l.LPCode  where t.StartTime LIKE '%$date%' and t.IsDeleted= '0' order by t.StopTIme desc";
        }
        break;
      default:
        {
          query =
              "select t.StopTime  from TimeTable t  inner join CustomLessonPlan l on t.LessonPlanCode = l.LPCode  where t.StartTime LIKE '%$date%' and t.IsDeleted= '0' order by t.StopTIme desc";
        }
        break;
    }

    CourseDBManager db = await CourseDBManager.getInstance();
    await db.rawQueryAllRows(query);
  }

  static Future<List<LectureModel>?> getDateWiseLectureDetails(
      String date, int lectureScheduleType) async {
    try {
      String query;
      if (lectureScheduleType == 1) {
        query =
            " select distinct t.TeacherName, t.TeacherCode,t.StartTime, t.StopTime,t.TimeTableId,t.IsCancelled, s.SubjectDisplayName,s.SubjectName, s.SubjectCode, l.LessonPlanCode ,l.LessonPlanName, l.LessonPlanDisplayName , l.LessonPlanDesc, l.IsEOC , l.IsDeleted ,c.ChapterDisplayName from TimeTable t  inner join Subject  s on t.SubjectCode = s.SubjectCode inner join Chapter  c on t.ChapterCode = c.ChapterCode inner join LESSONPLAN l on t.LessonPlanCode = l.LessonPlanCode where StartTime LIKE '%$date%' and t.IsDeleted= '0'  order by StartTime";
      } else if (lectureScheduleType == 2) {
        query =
            "select distinct t.TeacherName, t.TeacherCode,t.StartTime, t.StopTime,t.TimeTableId,t.IsCancelled, s.SubjectDisplayName,s.SubjectName,s.SubjectCode, clp.LPCode as LessonPlanCode , clp.LPName as LessonPlanName, clp.LPDisplayName as LessonPlanDisplayName , clp.LPDescription as LessonPlanDesc , clp.ModuleJSON as IsEOC, null as IsDeleted,c.ChapterDisplayName from TimeTable t  inner join Subject  s on t.SubjectCode = s.SubjectCode inner join Chapter  c on t.ChapterCode = c.ChapterCode inner join CustomLessonPlan clp on t.LessonPlanCode = clp.LPCode where StartTime LIKE '%$date%' and t.IsDeleted= '0'  order by StartTime";
      } else {
        query =
            "select TeacherName,TeacherCode,StartTime,StopTime,TimeTableId,IsCancelled,SubjectDisplayName,SubjectName,SubjectCode,LessonPlanCode,LessonPlanName,LessonPlanDisplayName,LessonPlanDesc,IsEOC,IsDeleted,ChapterDisplayName from (select distinct t.TeacherName, t.TeacherCode,t.StartTime, t.StopTime,t.TimeTableId,t.IsCancelled, s.SubjectDisplayName,s.SubjectName, s.SubjectCode, l.LessonPlanCode ,l.LessonPlanName, l.LessonPlanDisplayName , l.LessonPlanDesc, l.IsEOC , l.IsDeleted ,c.ChapterDisplayName from TimeTable t  inner join Subject  s on t.SubjectCode = s.SubjectCode inner join Chapter  c on t.ChapterCode = c.ChapterCode inner join LESSONPLAN l on t.LessonPlanCode = l.LessonPlanCode where StartTime LIKE '%$date%' and t.IsDeleted= '0' union select distinct t.TeacherName, t.TeacherCode,t.StartTime, t.StopTime,t.TimeTableId,t.IsCancelled, s.SubjectDisplayName,s.SubjectName,s.SubjectCode, clp.LPCode , clp.LPName, clp.LPDisplayName , clp.LPDescription, clp.ModuleJSON , null as IsDeleted,c.ChapterDisplayName from TimeTable t  inner join Subject  s on t.SubjectCode = s.SubjectCode inner join Chapter  c on t.ChapterCode = c.ChapterCode inner join CustomLessonPlan clp on t.LessonPlanCode = clp.LPCode where StartTime LIKE '%$date%' and t.IsDeleted= '0'  ) order by StartTime";
      }

      AppLogger.log("getDateWiseLectureDetails  query  : ${query}");

      CourseDBManager db = await CourseDBManager.getInstance();
      var content = await db.rawQueryAllRows(query);

      if (content != null) {
        return List<LectureModel>.from(
            content.map((x) => LectureModel.fromJson(x)));
      }

      return [];
    } catch (e) {
      return [];
    }
  }

  static Future<LectureModel?> getStudentLectureDetails(
      String lectureCode) async {
    try {
      String query =
          "select a.InTime, a.OutTime, a.Reason, a.CreatedOn, a.Status  from StudentLectureAttendanceDetails a where LectureDetailsCode = '$lectureCode' ;";

      AppLogger.log("getStudentLectureDetails  query  : ${query}");

      CourseDBManager db = await CourseDBManager.getInstance();
      var content = await db.rawQueryAllRows(query);

      if (content != null) {
        return LectureModel.fromJson(content[0]);
      } else {
        return null;
      }
    } catch (e) {}
  }

  static Future<void> insertStudentLectureAttendanceDetails(
      {required String lectureID,
      required String userCode,
      required String lectureDetailsCode,
      required String status,
      required String inTime,
      required String outTime,
      required String reasonCode,
      required String reason,
      required String createdOn,
      required String centerCode,
      required String batchCode,
      required int sync}) async {
    CourseDBManager db = await CourseDBManager.getInstance();
    Map<String, dynamic> cv = {
      CourseDBTableColumn.columnLectureAttendanceDetailsId: lectureID,
      CourseDBTableColumn.columnLectureAttendanceDetailsUserCode: userCode,
      CourseDBTableColumn.columnLectureAttendanceDetailsLectureCode:
          lectureDetailsCode,
      CourseDBTableColumn.columnLectureAttendanceDetailsStatus: status,
      CourseDBTableColumn.columnLectureAttendanceDetailsInTime: inTime,
      CourseDBTableColumn.columnLectureAttendanceDetailsOutTime: outTime,
      CourseDBTableColumn.columnLectureAttendanceDetailsReasonCode: reasonCode,
      CourseDBTableColumn.columnLectureAttendanceDetailsReason: reason,
      CourseDBTableColumn.columnLectureAttendanceDetailsCreatedOn: createdOn,
      CourseDBTableColumn.columnLectureAttendanceDetailsCenterCode: centerCode,
      CourseDBTableColumn.columnLectureAttendanceDetailsBatchCode: batchCode,
      CourseDBTableColumn.columnLectureAttendanceDetailsIsSync: sync,
    };

    String whereClause =
        "${CourseDBTableColumn.columnLectureAttendanceDetailsId} = '${lectureID}'";
    bool? isRecordExists = await _isRecordExists(
      CourseDBTableColumn.tableLectureAttendanceDetails,
      columnName: CourseDBTableColumn.columnLectureAttendanceDetailsId,
      where: whereClause,
    );

    if (!isRecordExists) {
      await db.insertWithConfig(
        CourseDBTableColumn.tableLectureAttendanceDetails,
        cv,
      );
    } else {
      await db.updateWithConfig(
        CourseDBTableColumn.tableLectureAttendanceDetails,
        cv,
        whereClause,
      );
    }
  }

  static Future<void> updateStudentLectureAttendanceDetails(
      {required String lectureID,
      required String userCode,
      required String outTime}) async {
    CourseDBManager db = await CourseDBManager.getInstance();

    Map<String, dynamic> cv = {
      CourseDBTableColumn.columnLectureAttendanceDetailsOutTime: outTime,
    };

    String whereClause =
        "${CourseDBTableColumn.columnLectureAttendanceDetailsId} = '${lectureID}'  AND ${CourseDBTableColumn.columnRevisionUserCode} = '$userCode' ;";

    await db.updateWithConfig(
      CourseDBTableColumn.tableLectureAttendanceDetails,
      cv,
      whereClause,
    );
  }

  static Future<List<ProductContentDetailModel>> getLectureProductDetails(
      {required String lessonCode,
      required ContentLocation contentLocation,
      required String productCode,
      required String date,
      required String subscriptionType,
      required List<ProductContentDetailModel>? customLessonList}) async {
    CourseDBManager db = await CourseDBManager.getInstance();
    String testFilter;

    String query = "";
    if (contentLocation == ContentLocation.HOME) {
      testFilter = "'01', '05'";
      if (lessonCode.contains("LPC")) {
        query =
            "select c.*, t.TestStatus,t.SolutionStatus, t.TestAttemptedCount, test.PaperTotalMarks, m.ModuleDisplayName, test.IsTextSolution, test.IsAVSolution ,test.TestUpdateStatus from ContentStructure  c  inner join Module m on c.ModuleCode = m.ModuleCode left outer join TestScoreSummaryDetails t on c.ProductContentCode = t.ProductContentCode left outer join Test test on c.TestCode = test.TestCode  where c.LessonPlanCode = '$lessonCode' and ContentTypeCode in ($testFilter) order by ContentTypeCode,ProductContentDisplayName;";
      } else if (lessonCode.contains("DLP")) {
        if (customLessonList != null && customLessonList.isNotEmpty) {
          String productContentCodes = "";
          for (var i = 0; i < customLessonList.length; i++) {
            if (i == customLessonList.length) {
              productContentCodes +=
                  "' ${customLessonList.elementAt(i).productContentCode.toString()}'";
            } else {
              productContentCodes +=
                  "'${customLessonList.elementAt(i).productContentCode}',";
            }
          }

          if (productContentCodes.isNotEmpty) {
            query =
                "select c.*, t.TestStatus,t.SolutionStatus, t.TestAttemptedCount, test.PaperTotalMarks, case when m.ModuleDisplayName is null then test.testname else m.ModuleDisplayName end ModuleDisplayName, test.IsTextSolution, test.IsAVSolution, test.TestUpdateStatus from ContentStructure  c    left join Module m on c.ModuleCode = m.ModuleCode  left outer join TestScoreSummaryDetails t on c.ProductContentCode = t.ProductContentCode left outer join Test test on c.TestCode = test.TestCode   where  ContentTypeCode in ($testFilter) and   c.ProductContentCode in ($productContentCodes)  order by ContentTypeCode,ProductContentDisplayName";
          }
        }
      }
    } else if (contentLocation == ContentLocation.CLASS) {
      if (lessonCode.contains("LPC")) {
        query =
            "select c.*, t.TestStatus,t.SolutionStatus, t.TestAttemptedCount, test.PaperTotalMarks,  test.IsTextSolution, test.IsAVSolution,test.TestUpdateStatus from ContentStructure  c left outer join  TestScoreSummaryDetails t on c.ProductContentCode = t.ProductContentCode left outer join Test test on c.TestCode = test.TestCode   where c.LessonPlanCode = '$lessonCode' and  ContentLocationCode = 'CLOC02'";
      } else if (lessonCode.contains("DLP")) {
        if (customLessonList != null && customLessonList.isNotEmpty) {
          String productContentCodes = "";
          for (int i = 0; i < customLessonList.length; i++) {
            if (i == customLessonList.length - 1) {
              productContentCodes +=
                  "'${customLessonList.elementAt(i).productContentCode}'";
            } else {
              productContentCodes +=
                  "'${customLessonList.elementAt(i).productContentCode}',";
            }
          }
          if (productContentCodes.isNotEmpty) {
            query =
                "select c.*, t.TestStatus,t.SolutionStatus, t.TestAttemptedCount, test.PaperTotalMarks,  test.IsTextSolution, test.IsAVSolution,test.TestUpdateStatus from ContentStructure  c  left outer join TestScoreSummaryDetails t on c.ProductContentCode = t.ProductContentCode left outer join Test test on c.TestCode = test.TestCode   where c.ProductContentCode in ($productContentCodes) and  ContentLocationCode = 'CLOC02'";
          }
        }
      }
    }
    final content = await db.rawQueryAllRows(query);
    List<ProductContentDetailModel>? listOfLectureProductDetails = [];

    AppLogger.log("getLectureProductDetails:$content");
    if (content != null) {
      listOfLectureProductDetails = List<ProductContentDetailModel>.from(
          content.map((x) => ProductContentDetailModel.fromMap(x)));

      if (customLessonList?.length != listOfLectureProductDetails.length) {
        int notAvailablePlanCount =
            customLessonList!.length - listOfLectureProductDetails.length;

        for (var i = 1; i < notAvailablePlanCount; i++) {
          ProductContentDetailModel? productContentDetail;

          productContentDetail?.productContentCode = "NotAvailable";
          if (contentLocation == ContentLocation.HOME) {
            productContentDetail?.isAssessment = "0";
          } else {
            productContentDetail?.isAssessment = "1";
          }
          listOfLectureProductDetails.add(productContentDetail!);
        }
      }

      return listOfLectureProductDetails;
    }

    return [];
  }

  static Future<List<UserActivityLectureDetailModel>?> getLectureDetails(
      {required String lectureCode, required String userCode}) async {
    CourseDBManager db = await CourseDBManager.getInstance();

    String query =
        "select * from StudentLectureAttendanceDetails where StudentUserCode = '$userCode' and IsSync = 0";
    if (lectureCode.isNotEmpty) {
      query =
          "select * from StudentLectureAttendanceDetails where StudentUserCode = '$userCode' and IsSync = 0 and LectureDetailsCode = '$lectureCode';";
    }
    final content = await db.rawQueryAllRows(query);
    if (content != null) {
      return List<UserActivityLectureDetailModel>.from(
          content.map((x) => UserActivityContentDetailModel.fromJson(x)));
    }
    return [];
  }

  static Future<List<UserActivityTestDetailModel>?> getStudentTestDetails(
      {required String testCode, required String userCode}) async {
    CourseDBManager db = await CourseDBManager.getInstance();

    String query =
        "${"select i.*, s.TestScoreSummaryDetailsId from TestScoreIndividualDetails i left outer join TestScoreSummaryDetails s  on i.TestCode = s.TestCode where i.IsSync = 0 and i.StudentUserCode = '$userCode"}'";
    if (testCode.isNotEmpty) {
      query =
          "select i.*, s.TestScoreSummaryDetailsId from TestScoreIndividualDetails i left outer join TestScoreSummaryDetails s  on i.TestCode = s.TestCode where i.IsSync = 0 and i.StudentUserCode = '$userCode' and i.TestCode = '$testCode';";
    }
    final content = await db.rawQueryAllRows(query);

    if (content != null) {
      return List<UserActivityTestDetailModel>.from(
          content.map((x) => UserActivityTestDetailModel.fromJson(x)));
    }

    return [];
  }

  static Future<List<VNotesModel>?> getVNoteData(
      {required String courseCode,
      required String productCode,
      required String userCode}) async {
    CourseDBManager db = await CourseDBManager.getInstance();

    String query;
    if (productCode.isNotEmpty) {
      query =
          "SELECT * FROM ${CourseDBTableColumn.tableVNote} WHERE ${CourseDBTableColumn.columnVNoteProductContentCode} = '$productCode' AND ${CourseDBTableColumn.columnVNoteUserCode} ='$userCode' AND ${CourseDBTableColumn.columnVNoteIsSynced} = 0 ;";
    } else {
      query =
          "SELECT * FROM ${CourseDBTableColumn.tableVNote} WHERE ${CourseDBTableColumn.columnVNoteUserCode} ='$userCode' AND ${CourseDBTableColumn.columnVNoteIsSynced} = 0 ;";
    }

    final content = await db.rawQueryAllRows(query);

    if (content != null) {
      return List<VNotesModel>.from(
          content.map((x) => VNotesModel.fromJson(x)));
    }

    return [];
  }

  static updateVNoteSyncStatus({required String vNoteId}) async {
    CourseDBManager db = await CourseDBManager.getInstance();
    try {
      String query =
          "Update ${CourseDBTableColumn.tableVNote} set ${CourseDBTableColumn.columnVNoteIsSynced} = 1 WHERE ${CourseDBTableColumn.columnVNoteId} = '$vNoteId'";

      db.rawQueryRow(query);
    } catch (e) {}
  }

  static Future<void> checkAndClearUnwantedActivityData() async {
    CourseDBManager db = await CourseDBManager.getInstance();

    String queryDeleteStudentContentActivityIndividualData =
        " Delete from ${CourseDBTableColumn.tableStudentConActIndDetails} where cast(Accessduration  as number)>10000;";
    String queryDeleteStudentContentActivitySummeryData =
        " Delete from ${CourseDBTableColumn.tableStudentConActSumDetails}  where ContentAccessCount ='0'";
    await db.rawQueryAllRows(queryDeleteStudentContentActivityIndividualData);
    await db.rawQueryAllRows(queryDeleteStudentContentActivitySummeryData);
  }

  static Future<List<bool>> getStudentActivityDataUploadStatus(
      String userCode) async {
    CourseDBManager db = await CourseDBManager.getInstance();
    List<bool> activityStatusList = [];
    String activityQuery =
        "select count(1) from StudentContentActivityIndividualDetails where IsSync = 0 and StudentUserCode = '$userCode';";
    String testQuery =
        "select count(1) from TestScoreIndividualDetails where IsSync = 0 and StudentUserCode = '$userCode';";
    String lectureQuery =
        "select count(1) from StudentLectureAttendanceDetails where StudentUserCode = '$userCode' and IsSync = 0;";
    String vNoteQuery =
        "select count(1) from VNote where VNoteUserCode = '$userCode' and VNoteIsSynced = 0;";

    final activityContent = await db.rawQueryRow(activityQuery);
    final testContent = await db.rawQueryRow(testQuery);
    final lectureContent = await db.rawQueryRow(lectureQuery);
    final vNoteContent = await db.rawQueryRow(vNoteQuery);

    activityStatusList
        .add((int.tryParse(activityContent?[0].toString() ?? "0") ?? 0) > 0);
    activityStatusList
        .add((int.tryParse(testContent?[0].toString() ?? "0") ?? 0) > 0);
    activityStatusList
        .add((int.tryParse(lectureContent?[0].toString() ?? "0") ?? 0) > 0);
    activityStatusList
        .add((int.tryParse(vNoteContent?[0].toString() ?? "0") ?? 0) > 0);

    return activityStatusList;
  }

  static Future<List<UserActivityContentDetailModel>?>
      getStudentActivityDetails(
          String userCode, String productContentCode) async {
    CourseDBManager db = await CourseDBManager.getInstance();
    String query =
        "select i.*, s.StudentContentActivitySummaryId from StudentContentActivityIndividualDetails i left outer join StudentContentActivitySummaryDetails s  on i.ProductContentCode = s.ProductContentCode where i.IsSync = 0 and i.StudentUserCode = '$userCode' and i.ProductContentCode = '$productContentCode' and cast(i.Accessduration  as number)<10000;";
    if (productContentCode.isEmpty) {
      query =
          "select i.*,(select StudentContentActivitySummaryId FROM StudentContentActivitySummaryDetails where StudentContentActivitySummaryDetails.productContentCode = i.productContentCode) from StudentContentActivityIndividualDetails i where i.IsSync = 0 and i.StudentUserCode = '$userCode' and cast(i.Accessduration  as number)<10000;";
    }
    var content = await db.rawQueryAllRows(query);

    if (content != null) {
      return List<UserActivityContentDetailModel>.from(
          content.map((x) => LectureModel.fromJson(x)));
    }
    return null;
  }

  static Future<bool> updateSyncStatus(String tableName, String ColumnName,
      String ColumnValue, String ColumnIsSync) async {
    try {
      CourseDBManager db = await CourseDBManager.getInstance();
      Map<String, dynamic> cv = {
        ColumnIsSync: 1,
      };
      String whereClause = "$ColumnName = '$ColumnValue'";

      await db.updateWithConfig(
        tableName,
        cv,
        whereClause,
      );
      return true;
    } catch (e) {
      return false;
    }
  }

  static Future<bool> updateSummeryID(
      String tableName,
      String WhereClauseColumnName,
      String WhereClauseColumnValue,
      String SummeryColumnName,
      String SummeryColumnValue) async {
    try {
      CourseDBManager db = await CourseDBManager.getInstance();
      Map<String, dynamic> cv = {
        SummeryColumnName: SummeryColumnValue,
      };
      String whereClause = "$WhereClauseColumnName = '$WhereClauseColumnValue'";

      await db.updateWithConfig(
        tableName,
        cv,
        whereClause,
      );
      return true;
    } catch (e) {
      return false;
    }
  }

  static Future<bool> updateSyncStatusOfObjectiveTest(
      UserActivityTestDetailModel testData, String oldSummeryID) async {
    try {
      String? tableName;
      String? columnNameLocalId;
      int? id = -1;
      CourseDBManager db = await CourseDBManager.getInstance();

      if (testData.testType.toString().equalsIgnoreCase("02")) {
        tableName = CourseDBTableColumn.tableEOMTestResultDetails;
        columnNameLocalId = CourseDBTableColumn.columnEOMTestResultDetailsId;
      } else if (testData.testType.toString().equalsIgnoreCase("04")) {
        tableName = CourseDBTableColumn.tableEOLObjTestResultDetails;
        columnNameLocalId = CourseDBTableColumn.columnEOLObjTestResultDetailsId;
      } else if (testData.testType.toString().equalsIgnoreCase("05") ||
          testData.testType.toString().equalsIgnoreCase("06")) {
        tableName = CourseDBTableColumn.tableEOCObjTestResultDetails;
        columnNameLocalId = CourseDBTableColumn.columnEOCObjTestResultDetailsId;
      }

      Map<String, dynamic> cv = {
        CourseDBTableColumn.columnTestResultDetailsIsSync: 1,
      };
      String whereClause =
          "${CourseDBTableColumn.columnTestIndividualID} = '${testData.testScoreIndividualID ?? ""}'";

      for (QuestionModel question in testData.questionList ?? []) {
        String _whereClause =
            columnNameLocalId ?? " = '${question.questionActivityID ?? ""}'";

        id = await db.updateWithConfig(
          tableName ?? "",
          cv,
          _whereClause,
        );
      }

      id = await db.updateWithConfig(
        CourseDBTableColumn.tableTestScoreIndividualDetails,
        cv,
        whereClause,
      );

      if (oldSummeryID.isNotEmpty) {
        Map<String, dynamic> _cv = {
          CourseDBTableColumn.columnTestResultDetailsIsSync: 1,
          CourseDBTableColumn.columnTestSummaryTestId: oldSummeryID
        };

        id = await db.updateWithConfig(
          CourseDBTableColumn.tableTestScoreIndividualDetails,
          _cv,
          whereClause,
        );
      }
      return true;
    } catch (e) {
      print(e);
      return false;
    }
  }

  static manipulateTestData(List<TestModel> testList) async {
    for (TestModel test in testList) {
      manipulateTestDetails(test);
    }
  }

  static insertContentStructure(LMSModel model) async {
    CourseDBManager db = await CourseDBManager.getInstance();
    try {
      handleContentStructure(model, db);
      handleSubjectTable(model, db);
      handelChapter(model, db);
      handleTopic(model, db);
      handleSubTopic(model, db);
      handleModule(model, db);
      handleLessonPlan(model, db);
    } catch (e) {}
  }

  static handleContentStructure(LMSModel model, CourseDBManager db) async {
    for (ProductContentDetailModel addContentStructure
        in model.addContentStructure?.productContentDetail ?? []) {
      Map<String, dynamic> cv = addContentStructure.toMap();

      bool contentTableAvailable = await _isRecordExists(
          CourseDBTableColumn.tableContentStructure,
          columnName: CourseDBTableColumn.columnProductContentCode,
          where:
              "${CourseDBTableColumn.columnProductContentCode} = '${addContentStructure.productContentCode ?? ""}'");
      if (!contentTableAvailable) {
        cv["IsNew"] = "1";
        db.insertWithConfig(CourseDBTableColumn.tableContentStructure, cv);
      } else {
        cv["IsNew"] = "0";
        db.updateWithConfig(CourseDBTableColumn.tableContentStructure, cv,
            "${CourseDBTableColumn.columnProductContentCode} = '${addContentStructure.productContentCode ?? ""}'");
      }
    }

    if (model.updateContentStructure != null) {
      for (ProductContentDetailModel updateContentStructure
          in model.updateContentStructure?.productContentDetail ?? []) {
        Map<String, dynamic> cv = updateContentStructure.toMap();
        bool contentTableAvailable = await _isRecordExists(
            CourseDBTableColumn.tableContentStructure,
            columnName: CourseDBTableColumn.columnProductContentCode,
            where:
                "${CourseDBTableColumn.columnProductContentCode} = '${updateContentStructure.productContentCode ?? ""}'");

        if (!contentTableAvailable) {
          cv["IsNew"] = "1";
          db.insertWithConfig(CourseDBTableColumn.tableContentStructure, cv);
        } else {
          cv["IsNew"] = "0";
          db.updateWithConfig(CourseDBTableColumn.tableContentStructure, cv,
              "${CourseDBTableColumn.columnProductContentCode} = '${updateContentStructure.productContentCode ?? ""}'");
        }
      }
    }

    for (ProductContentDetailModel deleteContentStructure
        in model.deleteContentStructure?.productContentDetail ?? []) {
      bool isDeleted = await _isRecordExists(
          CourseDBTableColumn.tableContentStructure,
          columnName: CourseDBTableColumn.columnProductContentCode,
          where:
              "${CourseDBTableColumn.columnProductContentCode} = '${deleteContentStructure.productContentCode ?? ""}'");
      if (isDeleted) {
        db.delete(CourseDBTableColumn.tableContentStructure,
            "${CourseDBTableColumn.columnProductContentCode} = '${deleteContentStructure.productContentCode ?? ""}'");
      }
    }
  }

  static handleSubjectTable(LMSModel model, CourseDBManager db) async {
    for (SubjectListModel addSubject
        in model.addContentStructure?.subject ?? []) {
      Map<String, dynamic> cv = addSubject.toJson();

      bool contentTableAvailable = await _isRecordExists(
          CourseDBTableColumn.tableSubject,
          columnName: CourseDBTableColumn.columnSubjectCode,
          where:
              "${CourseDBTableColumn.columnSubjectCode} = '${addSubject.subjectCode ?? ""}'");

      if (!contentTableAvailable) {
        cv.update("IsNew", (value) => "1");
        db.insertWithConfig(CourseDBTableColumn.tableSubject, cv);
      } else {
        cv.update("IsNew", (value) => "0");
        db.updateWithConfig(CourseDBTableColumn.tableSubject, cv,
            "${CourseDBTableColumn.columnSubjectCode} = '${addSubject.subjectCode ?? ""}'");
      }
    }

    for (SubjectListModel updateSubject
        in model.updateContentStructure?.subject ?? []) {
      Map<String, dynamic> cv = updateSubject.toJson();

      bool contentTableAvailable = await _isRecordExists(
          CourseDBTableColumn.tableSubject,
          columnName: CourseDBTableColumn.columnSubjectCode,
          where:
              "${CourseDBTableColumn.columnSubjectCode} = '${updateSubject.subjectCode ?? ""}'");

      if (!contentTableAvailable) {
        cv.update("IsNew", (value) => "1");
        db.insertWithConfig(CourseDBTableColumn.tableSubject, cv);
      } else {
        cv.update("IsNew", (value) => "0");
        db.updateWithConfig(CourseDBTableColumn.tableSubject, cv,
            "${CourseDBTableColumn.columnSubjectCode} = '${updateSubject.subjectCode ?? ""}'");
      }
    }

    for (SubjectListModel deleteSubject
        in model.deleteContentStructure?.subject ?? []) {
      bool isDeleted = await _isRecordExists(CourseDBTableColumn.tableSubject,
          columnName: CourseDBTableColumn.columnSubjectCode,
          where:
              "${CourseDBTableColumn.columnSubjectCode} = '${deleteSubject.subjectCode ?? ""}'");
      if (isDeleted) {
        db.delete(CourseDBTableColumn.tableChapter,
            "${CourseDBTableColumn.columnSubjectCode} = '${deleteSubject.subjectCode ?? ""}'");
      }
    }
  }

  static handelChapter(LMSModel model, CourseDBManager db) async {
    for (ChapterModel addchapter in model.addContentStructure?.chapter ?? []) {
      Map<String, dynamic> cv = addchapter.toJson();
      cv["IsDeleted"] = "0";
      bool contentTableAvailable = await _isRecordExists(
          CourseDBTableColumn.tableChapter,
          columnName: CourseDBTableColumn.columnChapterCode,
          where:
              "${CourseDBTableColumn.columnChapterCode} = '${addchapter.chapterCode ?? ""}'");

      if (!contentTableAvailable) {
        cv["IsNew"] = "1";
        db.insertWithConfig(CourseDBTableColumn.tableChapter, cv);
      } else {
        cv["IsNew"] = "0";
        db.updateWithConfig(CourseDBTableColumn.tableChapter, cv,
            "${CourseDBTableColumn.columnChapterCode} = '${addchapter.chapterCode ?? ""}'");
      }
    }

    for (ChapterModel updateChapter
        in model.updateContentStructure?.chapter ?? []) {
      Map<String, dynamic> cv = updateChapter.toJson();

      bool contentTableAvailable = await _isRecordExists(
          CourseDBTableColumn.tableChapter,
          columnName: CourseDBTableColumn.columnChapterCode,
          where:
              "${CourseDBTableColumn.columnChapterCode} = '${updateChapter.chapterCode ?? ""}'");

      if (!contentTableAvailable) {
        cv.update("IsNew", (value) => "1");
        db.insertWithConfig(CourseDBTableColumn.tableChapter, cv);
      } else {
        cv.update("IsNew", (value) => "0");
        db.updateWithConfig(CourseDBTableColumn.tableChapter, cv,
            "${CourseDBTableColumn.columnChapterCode} = '${updateChapter.chapterCode ?? ""}'");
      }
    }

    for (ChapterModel deleteSubject
        in model.deleteContentStructure?.chapter ?? []) {
      bool isDeleted = await _isRecordExists(CourseDBTableColumn.tableChapter,
          columnName: CourseDBTableColumn.columnChapterCode,
          where:
              "${CourseDBTableColumn.columnChapterCode} = '${deleteSubject.chapterCode ?? ""}'");
      if (isDeleted) {
        db.delete(CourseDBTableColumn.tableChapter,
            "${CourseDBTableColumn.columnChapterCode} = '${deleteSubject.chapterCode ?? ""}'");
      }
    }
  }

  static handleTopic(LMSModel model, CourseDBManager db) async {
    for (TopicModel addTopic in model.addContentStructure?.topic ?? []) {
      Map<String, dynamic> cv = addTopic.toJson();
      cv["IsDeleted"] = "0";
      bool contentTableAvailable = await _isRecordExists(
          CourseDBTableColumn.tableTopic,
          columnName: CourseDBTableColumn.columnTopicCode,
          where:
              "${CourseDBTableColumn.columnTopicCode} = '${addTopic.topicCode ?? ""}'");

      if (!contentTableAvailable) {
        cv["IsNew"] = "1";
        db.insertWithConfig(CourseDBTableColumn.tableTopic, cv);
      } else {
        cv["IsNew"] = "0";
        db.updateWithConfig(CourseDBTableColumn.tableTopic, cv,
            "${CourseDBTableColumn.columnTopicCode} = '${addTopic.topicCode ?? ""}'");
      }
    }

    for (TopicModel updateTopic in model.addContentStructure?.topic ?? []) {
      Map<String, dynamic> cv = updateTopic.toJson();
      cv["IsDeleted"] = "0";
      bool contentTableAvailable = await _isRecordExists(
          CourseDBTableColumn.tableTopic,
          columnName: CourseDBTableColumn.columnTopicCode,
          where:
              "${CourseDBTableColumn.columnTopicCode} = '${updateTopic.topicCode ?? ""}'");

      if (!contentTableAvailable) {
        cv.update("IsNew", (value) => "1");
        db.insertWithConfig(CourseDBTableColumn.tableTopic, cv);
      } else {
        cv.update("IsNew", (value) => "0");
        db.updateWithConfig(CourseDBTableColumn.tableTopic, cv,
            "${CourseDBTableColumn.columnTopicCode} = '${updateTopic.topicCode ?? ""}'");
      }
    }

    for (TopicModel deleteTopic in model.addContentStructure?.topic ?? []) {
      bool isDeleted = await _isRecordExists(CourseDBTableColumn.tableTopic,
          columnName: CourseDBTableColumn.columnTopicCode,
          where:
              "${CourseDBTableColumn.columnTopicCode} = '${deleteTopic.topicCode ?? ""}'");
      if (isDeleted) {
        db.delete(CourseDBTableColumn.tableTopic,
            "${CourseDBTableColumn.columnTopicCode} = '${deleteTopic.topicCode ?? ""}'");
      }
    }
  }

  static handleSubTopic(LMSModel model, CourseDBManager db) async {
    for (SubTopicModel addSubTopic
        in model.addContentStructure?.subTopic ?? []) {
      Map<String, dynamic> cv = addSubTopic.toJson();
      cv["IsDeleted"] = "0";
      bool contentTableAvailable = await _isRecordExists(
          CourseDBTableColumn.tableSubTopic,
          columnName: CourseDBTableColumn.columnSubTopicCode,
          where:
              "${CourseDBTableColumn.columnSubTopicCode} = '${addSubTopic.subTopicCode}'");

      if (!contentTableAvailable) {
        cv["IsNew"] = "1";
        db.insertWithConfig(CourseDBTableColumn.tableSubTopic, cv);
      } else {
        cv["IsNew"] = "0";
        db.updateWithConfig(CourseDBTableColumn.tableSubTopic, cv,
            "${CourseDBTableColumn.columnSubTopicCode} = '${addSubTopic.subTopicCode}'");
      }
    }

    for (SubTopicModel updateSubTopic
        in model.addContentStructure?.subTopic ?? []) {
      Map<String, dynamic> cv = updateSubTopic.toJson();
      cv["IsDeleted"] = "0";
      bool contentTableAvailable = await _isRecordExists(
          CourseDBTableColumn.tableSubTopic,
          columnName: CourseDBTableColumn.columnSubTopicCode,
          where:
              "${CourseDBTableColumn.columnSubTopicCode} = '${updateSubTopic.subTopicCode}'");

      if (!contentTableAvailable) {
        cv.update("IsNew", (value) => "1");
        db.insertWithConfig(CourseDBTableColumn.tableSubTopic, cv);
      } else {
        cv.update("IsNew", (value) => "0");
        db.updateWithConfig(CourseDBTableColumn.tableSubTopic, cv,
            "${CourseDBTableColumn.columnSubTopicCode} = '${updateSubTopic.subTopicCode}'");
      }
    }

    for (SubTopicModel deleteSubTopic
        in model.addContentStructure?.subTopic ?? []) {
      bool isDeleted = await _isRecordExists(CourseDBTableColumn.tableSubTopic,
          columnName: CourseDBTableColumn.tableSubTopic,
          where:
              "${CourseDBTableColumn.columnSubTopicCode} = '${deleteSubTopic.subTopicCode}'");
      if (isDeleted) {
        db.delete(CourseDBTableColumn.tableSubTopic,
            "${CourseDBTableColumn.columnSubTopicCode} = '${deleteSubTopic.subTopicCode}'");
      }
    }
  }

  static handleModule(LMSModel model, CourseDBManager db) async {
    for (ChapterModuleModel addModule
        in model.addContentStructure?.module ?? []) {
      Map<String, dynamic> cv = addModule.toJson();
      cv["IsDeleted"] = "0";
      bool contentTableAvailable = await _isRecordExists(
          CourseDBTableColumn.tableModule,
          columnName: CourseDBTableColumn.columnModuleCode,
          where:
              "${CourseDBTableColumn.columnModuleCode} = '${addModule.moduleCode ?? ""}'");

      if (!contentTableAvailable) {
        cv["IsNew"] = "1";
        db.insertWithConfig(CourseDBTableColumn.tableModule, cv);
      } else {
        cv["IsNew"] = "0";
        db.updateWithConfig(CourseDBTableColumn.tableModule, cv,
            "${CourseDBTableColumn.columnModuleCode} = '${addModule.moduleCode ?? ""}'");
      }
    }

    for (ChapterModuleModel updateModule
        in model.addContentStructure?.module ?? []) {
      Map<String, dynamic> cv = updateModule.toJson();
      cv["IsDeleted"] = "0";
      bool contentTableAvailable = await _isRecordExists(
          CourseDBTableColumn.tableModule,
          columnName: CourseDBTableColumn.columnTopicCode,
          where:
              "${CourseDBTableColumn.columnModuleCode} = '${updateModule.moduleCode ?? ""}'");

      if (!contentTableAvailable) {
        cv.update("IsNew", (value) => "1");
        db.insertWithConfig(CourseDBTableColumn.tableModule, cv);
      } else {
        cv.update("IsNew", (value) => "0");
        db.updateWithConfig(CourseDBTableColumn.tableModule, cv,
            "${CourseDBTableColumn.columnModuleCode} = '${updateModule.moduleCode ?? ""}'");
      }
    }

    for (ChapterModuleModel deleteModule
        in model.addContentStructure?.module ?? []) {
      bool isDeleted = await _isRecordExists(CourseDBTableColumn.tableModule,
          columnName: CourseDBTableColumn.columnModuleCode,
          where:
              "${CourseDBTableColumn.columnModuleCode} = '${deleteModule.moduleCode ?? ""}'");
      if (isDeleted) {
        db.delete(CourseDBTableColumn.tableModule,
            "${CourseDBTableColumn.columnModuleCode} = '${deleteModule.moduleCode ?? ""}'");
      }
    }
  }

  static handleLessonPlan(LMSModel model, CourseDBManager db) async {
    for (LessonPlanModel addLessonPlan
        in model.addContentStructure?.lessonPlan ?? []) {
      Map<String, dynamic> cv = addLessonPlan.toJson();
      cv["IsDeleted"] = "0";
      bool contentTableAvailable = await _isRecordExists(
          CourseDBTableColumn.tableLessonPlan,
          columnName: CourseDBTableColumn.columnLessonPlanCode,
          where:
              "${CourseDBTableColumn.columnLessonPlanCode} = '${addLessonPlan.lessonPlanCode ?? ""}'");

      if (!contentTableAvailable) {
        cv["IsNew"] = "1";
        db.insertWithConfig(CourseDBTableColumn.tableLessonPlan, cv);
      } else {
        cv["IsNew"] = "0";
        db.updateWithConfig(CourseDBTableColumn.tableLessonPlan, cv,
            "${CourseDBTableColumn.columnLessonPlanCode} = '${addLessonPlan.lessonPlanCode ?? ""}'");
      }
    }

    for (LessonPlanModel updateLessonPlan
        in model.addContentStructure?.lessonPlan ?? []) {
      Map<String, dynamic> cv = updateLessonPlan.toJson();
      cv["IsDeleted"] = "0";
      bool contentTableAvailable = await _isRecordExists(
          CourseDBTableColumn.tableLessonPlan,
          columnName: CourseDBTableColumn.columnLessonPlanCode,
          where:
              "${CourseDBTableColumn.columnLessonPlanCode} = '${updateLessonPlan.lessonPlanCode ?? ""}'");

      if (!contentTableAvailable) {
        cv.update("IsNew", (value) => "1");
        db.insertWithConfig(CourseDBTableColumn.tableLessonPlan, cv);
      } else {
        cv.update("IsNew", (value) => "0");
        db.updateWithConfig(CourseDBTableColumn.tableLessonPlan, cv,
            "${CourseDBTableColumn.columnLessonPlanCode} = '${updateLessonPlan.lessonPlanCode ?? ""}'");
      }
    }

    for (LessonPlanModel deleteLessonPlan
        in model.addContentStructure?.lessonPlan ?? []) {
      bool isDeleted = await _isRecordExists(
          CourseDBTableColumn.tableLessonPlan,
          columnName: CourseDBTableColumn.columnLessonPlanCode,
          where:
              "${CourseDBTableColumn.columnLessonPlanCode} = '${deleteLessonPlan.lessonPlanCode ?? ""}'");
      if (isDeleted) {
        db.delete(CourseDBTableColumn.tableLessonPlan,
            "${CourseDBTableColumn.columnLessonPlanCode} = '${deleteLessonPlan.lessonPlanCode ?? ""}'");
      }
    }
  }

  static insertUserLectureDetails(
      List<LectureModel> list, List<LessonPlanModel> customLectureList) async {
    CourseDBManager db = await CourseDBManager.getInstance();

    for (LectureModel lecture in list) {
      Map<String, dynamic> cv = {
        CourseDBTableColumn.columnUserTimeTableId: lecture.timeTableId,
        CourseDBTableColumn.columnUserTimeTableChapterCode: lecture.chapterCode,
        CourseDBTableColumn.columnUserTimeTableStartTime: lecture.startTime,
        CourseDBTableColumn.columnUserTimeTableStopTime: lecture.stopTime,
        CourseDBTableColumn.columnUserTimeTableSubjectCode: lecture.subjectCode,
        CourseDBTableColumn.columnUserTimeTableTopicCode: lecture.topicCode,
        CourseDBTableColumn.columnUserTimeTableTeacherCode: lecture.teacherCode,
        CourseDBTableColumn.columnUserTimeTableLessonPlanCode:
            lecture.lessonPlan?.lessonPlanCode,
        CourseDBTableColumn.columnUserTimeTableSubTopicCode:
            lecture.subTopicCode,
        CourseDBTableColumn.columnTimeTableIsCancelled:
            lecture.isCancelled == true ? "1" : "0",
        CourseDBTableColumn.columnTimeTableIsDeleted: "0",
      };

      bool timeTableAvailable = await _isRecordExists(
          CourseDBTableColumn.tableUserTimeTable,
          columnName: CourseDBTableColumn.columnUserTimeTableId,
          where:
              "${CourseDBTableColumn.columnUserTimeTableId} = '${lecture.lectureCode ?? ""}'");

      if (!timeTableAvailable) {
        db.insertWithConfig(CourseDBTableColumn.tableUserTimeTable, cv);
      } else {
        db.updateWithConfig(CourseDBTableColumn.tableUserTimeTable, cv,
            "${CourseDBTableColumn.columnUserTimeTableId} = '${lecture.lectureCode ?? ""}'");
      }
    }

    for (LessonPlanModel customLecture in customLectureList) {
      Map<String, dynamic> cv = {
        CourseDBTableColumn.columnLPCode: customLecture.lessonPlanCode,
        CourseDBTableColumn.columnLPName: customLecture.lessonPlanName,
        CourseDBTableColumn.columnLPDisplayName:
            customLecture.lessonPlanDisplayName,
        CourseDBTableColumn.columnLPDescription: customLecture.lessonPlanDesc,
        CourseDBTableColumn.columnLPModuleJSON: customLecture.moduleJson,
      };

      bool testAvailable = await _isRecordExists(
          CourseDBTableColumn.tableCustomLessonPlan,
          columnName: CourseDBTableColumn.columnLPCode,
          where:
              "${CourseDBTableColumn.columnLPCode} = '${customLecture.lessonPlanCode ?? ""}'");

      if (!testAvailable) {
        db.insertWithConfig(CourseDBTableColumn.tableCustomLessonPlan, cv);
      } else {
        db.updateWithConfig(CourseDBTableColumn.tableCustomLessonPlan, cv,
            "${CourseDBTableColumn.columnLPCode} = '${customLecture.lessonPlanCode ?? ""}'");
      }
    }
  }

  static Future<List<String?>?> getSubjectNameOfTest(
      String productContentCode) async {
    CourseDBManager db = await CourseDBManager.getInstance();
    List<String?>? testName = List.filled(2, '');

    try {
      String query =
          "select distinct m.ModuleDisplayName,cs.ProductContentDisplayName,s.SubjectDisplayName from ContentStructure cs left join Module m on cs.ModuleCode = m.ModuleCode inner join Subject s on cs.SubjectCode = s.SubjectCode where cs.ProductContentCode = '$productContentCode'";

      var contentList = await db.rawQueryRow(query);

      if (contentList != null && contentList.isNotEmpty) {
        var content = contentList[0];
        String moduleName = content["ModuleDisplayName"] ??
            content["ProductContentDisplayName"];

        testName[0] = moduleName;
        testName[1] = content["SubjectDisplayName"];
      } else {
        testName[0] = "";
        testName[1] = "";
      }
    } catch (e) {
      testName[0] = "";
      testName[1] = "";
    }
    return testName;
  }

  static deleteTestDetails(String testCode) async {
    CourseDBManager db = await CourseDBManager.getInstance();
    String query = "Delete from Test where TestCode = '$testCode'";
    await db.rawQueryRow(query);
  }

  static deleteCustomLectureDetails(String timetableCode) async {
    CourseDBManager db = await CourseDBManager.getInstance();
    String query =
        "Delete from CustomLessonPlan where  LPCode = (select LessonPlanCode from TimeTable where TimeTableId = '$timetableCode')";
    await db.rawQueryRow(query);
  }

  static deleteLectureDetails(String timetableCode) async {
    CourseDBManager db = await CourseDBManager.getInstance();
    String query = "Delete from TimeTable where TimeTableId = '$timetableCode'";
    await db.rawQueryRow(query);
  }

  static Future<String> getDBVersion() async {
    String version = "1.0";
    CourseDBManager db = await CourseDBManager.getInstance();
    String query = "select * From ${CourseDBTableColumn.tableDBVersion};";

    var content = await db.rawQueryRow(query);
    version = content?[0][CourseDBTableColumn.columnDBVersion];
    return version;
  }

  static updateTestDetails(TestModel test) {
    manipulateTestDetails(test);
  }

  static manipulateTestDetails(TestModel test) async {
    CourseDBManager db = await CourseDBManager.getInstance();

    Map<String, dynamic> cv = {
      CourseDBTableColumn.columnTestTestCode: test.testCode,
      CourseDBTableColumn.columnTestTestName: test.testName,
      CourseDBTableColumn.columnTestTestTypeCode: test.testTypeCode,
      CourseDBTableColumn.columnTestTestTypeName: test.testTypeName,
      CourseDBTableColumn.columnTestTestCategoryCode: test.testCategoryCode,
      CourseDBTableColumn.columnTestDifficultyLevel: test.difficultyLevel,
      CourseDBTableColumn.columnTestTestDirections: test.testDirections,
      CourseDBTableColumn.columnTestPaperCode: test.paperCode,
      CourseDBTableColumn.columnTestPaperName: test.paperName,
      CourseDBTableColumn.columnTestPaperTotalDuration: test.paperTotalDuration,
      CourseDBTableColumn.columnTestPaperTotalQuestion: test.paperTotalQuestion,
      CourseDBTableColumn.columnTestPaperTotalMarks: test.paperTotalMarks,
      CourseDBTableColumn.columnTestInstructions: test.instructions,
      CourseDBTableColumn.columnTestPaperQuestionCode: test.paperQuestionCode,
      CourseDBTableColumn.columnTestPQMarks: test.pQMarks,
      CourseDBTableColumn.columnTestSubjectiveTestHtml: test.subjectiveTestHtml,
      CourseDBTableColumn.columnTestIsTextSolution: test.isTextSolution,
      CourseDBTableColumn.columnTestIsAVSolution: test.isAVSolution,
      CourseDBTableColumn.columnTestIsDeleted: "0",
      CourseDBTableColumn.columnTestUpdateStatus:
          test.isQuestionUpdate == true ? 1 : 0,
    };

    bool testAvailable = await _isRecordExists(CourseDBTableColumn.tableTest,
        columnName: CourseDBTableColumn.columnTestResultDetailsTestCode,
        where:
            "${CourseDBTableColumn.columnTestResultDetailsTestCode} = '${test.testCode ?? ""}'");

    if (!testAvailable) {
      db.insertWithConfig(CourseDBTableColumn.tableTest, cv);
    } else {
      db.updateWithConfig(CourseDBTableColumn.tableTest, cv,
          "${CourseDBTableColumn.columnTestResultDetailsTestCode} = '${test.testCode ?? ""}'");
    }
  }

  static updateDatabaseVersion(
      {String? versionCode, String? userCode, String? productCode}) async {
    CourseDBManager db = await CourseDBManager.getInstance();

    Map<String, dynamic> cv = {
      CourseDBTableColumn.columnDBVersion: versionCode
    };

    bool dbAvailable = await _isRecordExists(CourseDBTableColumn.tableDBVersion,
        columnName: CourseDBTableColumn.columnTestResultDetailsTestCode,
        where: CourseDBTableColumn.columnDBVersion + " != '';");

    if (!dbAvailable) {
      db.insertWithConfig(CourseDBTableColumn.tableDBVersion, cv);
    } else {
      db.updateWithConfig(CourseDBTableColumn.tableDBVersion, cv, null);
    }
  }

  static insertStudentContentActivityIndividualDetails(
      UserActivityContentDetailModel contentDetails) async {
    CourseDBManager db = await CourseDBManager.getInstance();
    bool isUpdated = true;

    if ((contentDetails.userCode?.isNotEmpty == true) &&
        (contentDetails.productContentCode?.isNotEmpty == true)) {
      bool dbAvailable = await _isRecordExists(
          CourseDBTableColumn.tableStudentConActIndDetails,
          columnName:
              CourseDBTableColumn.columnStudentConActIndDetailsIndividualId,
          where:
              "${CourseDBTableColumn.columnStudentConActIndDetailsIndividualId} = '${contentDetails.userActivityIndividualID}';");

      if (!dbAvailable) {
        db.insertWithConfig(CourseDBTableColumn.tableStudentConActIndDetails,
            contentDetails.toJson());
        isUpdated = false;
      }
    } else {
      isUpdated = false;
    }

    return isUpdated;
  }

  static Future<int> getStudentActivityAccessCount(
      {required String productContentCode,
      required String userCode,
      required String batchCode,
      required String centerCode}) async {
    CourseDBManager db = await CourseDBManager.getInstance();
    String query = "";
    int accountCount = 0;

    try {
      query =
          "select ContentAccessCount from ${CourseDBTableColumn.tableStudentConActSumDetails} where ProductContentCode = '$productContentCode' and StudentUserCode = '$userCode'  and ${CourseDBTableColumn.columnTestSummaryTestBatchCode} = '$batchCode'  and ${CourseDBTableColumn.columnTestSummaryTestCenterCode} = '$centerCode' ;";
      var content = await db.rawQueryRow(query);
      for (Map<String, dynamic> c in content ?? []) {
        accountCount = c["ContentAccessCount"];
      }
    } catch (e) {}

    return accountCount;
  }

  static Future<bool> manipulateStudentContentActivitySummaryDetails(
      UserActivityContentDetailModel contentDetails,
      String accessCount,
      String notesData) async {
    CourseDBManager db = await CourseDBManager.getInstance();
    bool isSuccess = true;
    try {
      if ((contentDetails.userCode?.isNotEmpty == true) &&
          (contentDetails.productContentCode?.isNotEmpty == true)) {
        Map<String, dynamic> cv = {
          CourseDBTableColumn.columnStudContActSummaryDetailsStudentUserCode:
              contentDetails.userCode,
          CourseDBTableColumn.columnStudContActSummaryDetailsCenterCode:
              contentDetails.centerCode,
          CourseDBTableColumn.columnStudContActSummaryDetailsBatchCode:
              contentDetails.batchCode,
          CourseDBTableColumn.columnStudContActSummaryDetailsProductCode:
              contentDetails.productCode,
          if (contentDetails.accessDuration?.isNotEmpty == true)
            CourseDBTableColumn
                    .columnStudContActSummaryDetailsLastAccessDuration:
                contentDetails.accessDuration,
          if (accessCount.isNotEmpty)
            CourseDBTableColumn
                .columnStudContActSummaryDetailsContentAccessCount: accessCount,
          CourseDBTableColumn.columnStudContActSummaryDetailsContentStatus: "R",
          CourseDBTableColumn.columnStudContActSummaryDetailsIsSync: 0,
          if (notesData.isNotEmpty)
            CourseDBTableColumn.columnStudContActSummaryDetailsVNotesData:
                notesData,
        };

        bool dbAvailable = await _isRecordExists(
            CourseDBTableColumn.tableStudentConActSumDetails,
            columnName:
                CourseDBTableColumn.columnStudContActSummaryDetailsProductCode,
            where:
                "${CourseDBTableColumn.columnStudContActSummaryDetailsProductCode} = '${contentDetails.productContentCode ?? ""}' and ${CourseDBTableColumn.columnStudContActSummaryDetailsStudentUserCode} = '${contentDetails.userCode ?? ""}' and ${CourseDBTableColumn.columnStudContActSummaryDetailsBatchCode} = '${contentDetails.batchCode ?? ""}' and ${CourseDBTableColumn.columnStudContActSummaryDetailsCenterCode} = '${contentDetails.centerCode ?? ""}' ");

        if (!dbAvailable) {
          db.insertWithConfig(
              CourseDBTableColumn.tableStudentConActSumDetails, cv);
        } else {
          db.updateWithConfig(
              CourseDBTableColumn.tableStudentConActSumDetails, cv, null);
        }
      } else {
        isSuccess = false;
      }
    } catch (e) {
      isSuccess = false;
    }
    return isSuccess;
  }

  static insertStudentTestActivityDetails(
      UserActivityTestDetailModel userTest) async {
    CourseDBManager db = await CourseDBManager.getInstance();

    bool isRecordAdded = await insertTestIndividualFromServer(userTest);

    if (isRecordAdded) {
      insertTestQuestionFromServer(userTest);
      List<String>? strData = await isExistTestSummaryResults(
          productContentCode: userTest.productContentCode ?? "",
          userCode: userTest.userCode ?? "",
          batchCode: userTest.batchCode ?? "",
          centerCode: userTest.centerCode ?? "");

      if (strData?.isNotEmpty == true) {
        int attemptCount =
            (int.tryParse(strData?[0].toString() ?? "0") ?? 0) + 1;

        double? bestScore = double.tryParse(strData?[1].toString() ?? "0.0");
        if ((double.tryParse(userTest.marksObtained ?? "0.0"))! > bestScore!) {
          bestScore = double.tryParse(userTest.marksObtained ?? "0.0");
        } else {
          bestScore = double.tryParse(strData?[1].toString() ?? "0.0");
        }

        if (strData?[2].isNotEmpty ?? false) {
          userTest.marksObtained = strData?[2] ?? "0.0";
        }
        updateTestSummaryFromServer(
            userTest: userTest,
            attemptCount: attemptCount.toString(),
            bestScoreValue: bestScore.toString());
      } else {
        updateTestSummaryFromServer(
            userTest: userTest,
            attemptCount: "1".toString(),
            bestScoreValue: userTest.marksObtained ?? "");
      }
    }
  }

  static Future<bool> insertTestIndividualFromServer(
      UserActivityTestDetailModel userTest) async {
    CourseDBManager db = await CourseDBManager.getInstance();

    bool isRecordAdded = false;
    try {
      Map<String, dynamic> cv = userTest.toMap();
      cv[CourseDBTableColumn.columnTestIndividualIsSync] = 1;

      bool dbIsAvailable = await _isRecordExists(
          CourseDBTableColumn.tableTestScoreIndividualDetails,
          columnName: CourseDBTableColumn.columnTestIndividualID,
          where:
              "${CourseDBTableColumn.columnTestIndividualID} = '${userTest.testScoreIndividualID ?? ""}'");

      if (!dbIsAvailable) {
        db.insertWithConfig(
            CourseDBTableColumn.tableTestScoreIndividualDetails, cv);
        isRecordAdded = true;
      }
    } catch (e) {}

    return isRecordAdded;
  }

  static insertTestQuestionFromServer(
      UserActivityTestDetailModel userTest) async {
    CourseDBManager db = await CourseDBManager.getInstance();

    try {
      for (QuestionModel question in userTest.questionList ?? []) {
        Map<String, dynamic> cv = {
          CourseDBTableColumn.columnTestResultDetailsStudentUserCode:
              userTest.userCode,
          CourseDBTableColumn.columnTestResultDetailsCenterCode:
              userTest.centerCode,
          CourseDBTableColumn.columnTestResultDetailsBatchCode:
              userTest.batchCode,
          CourseDBTableColumn.columnTestResultDetailsProductCode:
              userTest.productCode,
          CourseDBTableColumn.columnTestResultDetailsProductContentCode:
              userTest.productContentCode,
          CourseDBTableColumn.columnTestResultDetailsTestCode:
              userTest.testCode,
          CourseDBTableColumn.columnTestResultDetailsQuestionCode:
              question.questionCode,
          CourseDBTableColumn.columnTestResultDetailsIsQuestionSkipped:
              question.isSkip == true ? 1 : 0,
          CourseDBTableColumn.columnTestResultDetailsIsAnsweredCorrect:
              question.isAnswerCorrect == true ? 1 : 0,
          CourseDBTableColumn.columnTestResultDetailsAttemptedAnswer:
              question.attemptedAns,
          CourseDBTableColumn.columnTestResultDetailsQuestionMarks:
              question.rightAns,
          CourseDBTableColumn.columnTestResultDetailsQuestionMarksObtained:
              userTest.marksObtained,
          CourseDBTableColumn.columnTestResultDetailsQuestionDuration:
              question.questionDuration,
          CourseDBTableColumn.columnTestResultDetailsAnswerOrderSeq:
              question.userAnswerOptionOrder,
          CourseDBTableColumn.columnTestResultDetailsAttemptedTestDate:
              userTest.attemptedTestDate,
          CourseDBTableColumn.columnTestResultDetailsIsSync: 1,
        };

        if (question.questionType.toString().equalsIgnoreCase("02")) {
          cv[CourseDBTableColumn.columnEOMTestResultDetailsId] =
              question.questionActivityID;
          cv[CourseDBTableColumn.columnEOMTestScoreIndividualDetailsId] =
              userTest.testScoreIndividualID;
        } else if (question.questionType.toString().equalsIgnoreCase("04")) {
          cv[CourseDBTableColumn.columnEOLObjTestResultDetailsId] =
              question.questionActivityID;
          cv[CourseDBTableColumn.columnEOLObjTestScoreIndividualDetailsId] =
              userTest.testScoreIndividualID;
        } else if (question.questionType.toString().equalsIgnoreCase("05")) {
          cv[CourseDBTableColumn.columnEOCObjTestResultDetailsId] =
              question.questionActivityID;
          cv[CourseDBTableColumn.columnEOCObjTestScoreIndividualDetailsId] =
              userTest.testScoreIndividualID;
        }

        if (question.questionType.toString().equalsIgnoreCase("02")) {
          bool dbIsAvailable = await _isRecordExists(
              CourseDBTableColumn.tableEOMTestResultDetails,
              columnName: CourseDBTableColumn.columnEOMTestResultDetailsId,
              where:
                  "${CourseDBTableColumn.columnEOMTestResultDetailsId} = '${question.questionActivityID ?? ""}'");
          if (!dbIsAvailable) {
            db.insertWithConfig(
                CourseDBTableColumn.tableEOMTestResultDetails, cv);
          }
        } else if (question.questionType.toString().equalsIgnoreCase("04")) {
          bool dbIsAvailable = await _isRecordExists(
              CourseDBTableColumn.tableEOLObjTestResultDetails,
              columnName: CourseDBTableColumn.columnEOLObjTestResultDetailsId,
              where:
                  "${CourseDBTableColumn.columnEOLObjTestResultDetailsId} = '${question.questionActivityID ?? ""}'");
          if (!dbIsAvailable) {
            db.insertWithConfig(
                CourseDBTableColumn.tableEOLObjTestResultDetails, cv);
          }
        } else if (question.questionType.toString().equalsIgnoreCase("05")) {
          bool dbIsAvailable = await _isRecordExists(
              CourseDBTableColumn.tableEOCObjTestResultDetails,
              columnName: CourseDBTableColumn.columnEOCObjTestResultDetailsId,
              where:
                  "${CourseDBTableColumn.columnEOCObjTestResultDetailsId} = '${question.questionActivityID ?? ""}'");
          if (!dbIsAvailable) {
            db.insertWithConfig(
                CourseDBTableColumn.tableEOLObjTestResultDetails, cv);
          }
        }
      }
    } catch (e) {}
  }

  static Future<List<String>?> isExistTestSummaryResults(
      {required String productContentCode,
      required String userCode,
      required String batchCode,
      required String centerCode}) async {
    CourseDBManager db = await CourseDBManager.getInstance();

    String query =
        "select TestAttemptedCount,TestBestScoreObtained,TotalMarksObtained from TestScoreSummaryDetails  where ProductContentCode = '$productContentCode'  and StudentUserCode = '$userCode'  and CenterCode = '$centerCode'  and BatchCode = '$batchCode';";
    List<String?>? data = List.filled(3, '');
    try {
      var contentList = await db.rawQueryRow(query);

      if (contentList != null && contentList.isNotEmpty) {
        var content = contentList[0];
        List<String> strData = [
          content[0] != null ? content[0].toString() : "",
          content[1] != null ? content[1].toString() : "",
          content[2] != null ? content[2].toString() : "",
        ];
        return strData;
      }
    } catch (e) {}

    return null;
  }

  static updateTestSummaryFromServer(
      {required UserActivityTestDetailModel userTest,
      required String attemptCount,
      required String bestScoreValue}) async {
    CourseDBManager db = await CourseDBManager.getInstance();

    try {
      String whereClause =
          "ProductContentCode ='${userTest.productContentCode ?? ""}' and StudentUserCode = '${userTest.userCode ?? ""}'and BatchCode =  '${userTest.batchCode ?? ""}' and CenterCode = '${userTest.centerCode ?? ""}';";

      bool dbIsAvailable = await _isRecordExists(
          CourseDBTableColumn.tableTestSummaryDetails,
          columnName: CourseDBTableColumn.columnTestSummaryTestId,
          where: whereClause);
      if (!dbIsAvailable) {
        userTest.attemptedTestDate = attemptCount;
        Map<String, dynamic> cv = userTest.toMap();
        cv[CourseDBTableColumn.columnTestSummaryBestScoreObtained] =
            userTest.marksObtained;

        db.insertWithConfig(CourseDBTableColumn.tableTestSummaryDetails, cv);
      } else {
        Map<String, dynamic> cv = {
          CourseDBTableColumn.columnTestSummaryAttemptedDuration:
              userTest.testAttemptedDuration,
          CourseDBTableColumn.columnTestSummaryMarksObtained:
              userTest.marksObtained,
          CourseDBTableColumn.columnTestSummaryAttemptedCount: attemptCount,
          CourseDBTableColumn.columnTestSummarySkipCount:
              userTest.skipQuestionCount,
          CourseDBTableColumn.columnTestSummaryRightANSCount:
              userTest.rightAnswerCount,
          CourseDBTableColumn.columnTestSummaryWrongANSCount:
              userTest.wrongAnswerCount,
          CourseDBTableColumn.columnTestSummaryLastIndividualId:
              userTest.testScoreIndividualID,
          CourseDBTableColumn.columnTestSummaryBestScoreObtained: bestScoreValue
        };

        db.updateWithConfig(
            CourseDBTableColumn.tableTestSummaryDetails, cv, whereClause);
      }
    } catch (e) {}
  }

  static Future<bool> manipulateStudentVNoteActivityData(
      {required VNotesModel vNote,
      required String userCode,
      required String mode}) async {
    bool isReturn = false;
    try {
      CourseDBManager db = await CourseDBManager.getInstance();
      int id = -1;

      Map<String, dynamic> cv = {
        CourseDBTableColumn.columnVNoteMode: vNote.mode,
        CourseDBTableColumn.columnVNoteId: vNote.id,
        CourseDBTableColumn.columnVNoteUserCode: userCode,
        CourseDBTableColumn.columnVNoteText: vNote.noteText,
        CourseDBTableColumn.columnVNoteDatetime: vNote.createdDate,
        CourseDBTableColumn.columnVNoteImportant: vNote.isImportant,
        CourseDBTableColumn.columnVNoteProductContentCode:
            vNote.productContentCode,
        CourseDBTableColumn.columnVNoteTotalDuration:
            vNote.totalDuration.toString(),
        CourseDBTableColumn.columnVNotePosition: vNote.position.toString(),
        CourseDBTableColumn.columnVNoteSeekBarProgress:
            vNote.seekBarProgress.toString(),
      };
      String whereClause =
          "${CourseDBTableColumn.columnVNoteId} = '${vNote.id}' ";

      if (vNote.mode.toString().equalsIgnoreCase("del")) {
        VNotesModel dbVNote = await getVNote(vNote.id);

        if (dbVNote.isSynced == true) {
          cv[CourseDBTableColumn.columnVNoteIsSynced] = 0;
          id = await db.updateWithConfig(
                CourseDBTableColumn.tableVNote,
                cv,
                whereClause,
              ) ??
              -1;

          if (id > 0) {
            isReturn = true;
          }
        } else {
          id = await db.delete(CourseDBTableColumn.tableVNote, whereClause) ??
              -1;
          if (id > 0) {
            isReturn = true;
          }
        }
      } else if (vNote.mode.toString().equalsIgnoreCase("upd")) {
        cv[CourseDBTableColumn.columnVNoteIsSynced] = 0;
        VNotesModel dbVNote = await getVNote(vNote.id);
        if (!(dbVNote.isSynced == true)) {
          cv.update(CourseDBTableColumn.columnVNoteMode, (value) => "add");
        }
        id = await db.updateWithConfig(
              CourseDBTableColumn.tableVNote,
              cv,
              whereClause,
            ) ??
            -1;

        if (id > 0) {
          isReturn = true;
        }
      } else {
        bool? isRecordExists = await _isRecordExists(
          CourseDBTableColumn.tableVNote,
          columnName: CourseDBTableColumn.columnVNoteId,
          where: whereClause,
        );

        if (!isRecordExists) {
          id = await db.insertWithConfig(
                CourseDBTableColumn.tableVNote,
                cv,
              ) ??
              -1;
        } else {
          id = await db.updateWithConfig(
                CourseDBTableColumn.tableVNote,
                cv,
                whereClause,
              ) ??
              -1;
        }

        if (id > 0) {
          isReturn = true;
        }
      }
    } catch (e) {}

    return isReturn;
  }

  static Future<VNotesModel> getVNote(String? vNoteId) async {
    VNotesModel vNote = VNotesModel();
    CourseDBManager db = await CourseDBManager.getInstance();
    try {
      String query =
          "SELECT * FROM ${CourseDBTableColumn.tableVNote} WHERE ${CourseDBTableColumn.columnVNoteId} ='$vNoteId' ;";

      var contentList = await db.rawQueryRow(query);

      var content = contentList?[0];

      vNote.id = content?[CourseDBTableColumn.columnVNoteId];
      vNote.noteText = content?[CourseDBTableColumn.columnVNoteText];
      vNote.createdDate = content?[CourseDBTableColumn.columnVNoteDatetime];
      vNote.seekBarProgress = double.tryParse(
          content?[CourseDBTableColumn.columnVNoteSeekBarProgress]);
      vNote.productContentCode =
          content?[CourseDBTableColumn.columnVNoteProductContentCode];
      vNote.isImportant = content?[CourseDBTableColumn.columnVNoteImportant];
      vNote.position =
          double.tryParse(content?[CourseDBTableColumn.columnVNotePosition]);
      vNote.totalDuration = double.tryParse(
          content?[CourseDBTableColumn.columnVNoteTotalDuration]);
      vNote.mode = content?[CourseDBTableColumn.columnVNoteMode];
      vNote.isSynced =
          int.tryParse(content?[CourseDBTableColumn.columnVNoteIsSynced]) == 1
              ? true
              : false;
    } catch (e) {}

    return vNote;
  }

  static manipulateTestQuestionData(List<QuestionModel> questionList) async {
    CourseDBManager db = await CourseDBManager.getInstance();

    try {
      for (QuestionModel question in questionList) {
        String whereClause =
            "${CourseDBTableColumn.columnQuestionCode} ='${question.questionCode}';";

        bool dbIsAvailable = await _isRecordExists(
            CourseDBTableColumn.tableQuestion,
            columnName: CourseDBTableColumn.columnTestPaperQuestionCode,
            where: whereClause);

        if (!dbIsAvailable) {
          await db.insertWithConfig(
            CourseDBTableColumn.tableVNote,
            question.toMap(),
          );
        } else {
          await db.updateWithConfig(
            CourseDBTableColumn.tableVNote,
            question.toMap(),
            whereClause,
          );
        }
      }
    } catch (e) {}
  }

  static Future<List<SubjectListModel>?> getSubjectList(
      {String? subjectCodes, String? userCode}) async {
    CourseDBManager db = await CourseDBManager.getInstance();
    try {
      String query =
          "SELECT * FROM ${CourseDBTableColumn.tableSubject} where ${CourseDBTableColumn.columnSubjectCode} in (${subjectCodes ?? ""});";
      if (subjectCodes != null || subjectCodes?.isEmpty == true) {
        query = "SELECT * FROM ${CourseDBTableColumn.tableSubject};";
      }
      var contentList = await db.rawQueryAllRows(query);

      if (contentList != null) {
        List<SubjectListModel> subjectList = List<SubjectListModel>.from(
            contentList.map((x) => SubjectListModel.fromJson(x)));

        for (SubjectListModel subject in subjectList) {
          subject.percentage = await getPercentageCovered(
              subjectCode: subject.subjectCode,
              userCode: SessionManager.instance.userModel.userCode);
        }
        return subjectList;
      }
    } catch (e) {}
    return [];
  }

  static Future<List<ChapterModel>> getPerformanceParentData(
      {required String subjectCode,
      required String userCode,
      required String FromDate,
      required String ToDate}) async {
    CourseDBManager db = await CourseDBManager.getInstance();
    List<ChapterModel> chapterList = [];
    String query;
    if (FromDate.isEmpty && ToDate.isEmpty) {
      query =
          "select distinct c.ChapterCode, c.ChapterDisplayName from Chapter c   inner join ContentStructure cs on cs.ChapterCode = c.ChapterCode   inner join Subject s on s.SubjectCode = cs.SubjectCode   inner join StudentContentActivityIndividualDetails sca on sca.ProductContentCode = cs.ProductContentCode  and sca.studentusercode = '$userCode'   and cs.ContentTypeCode = '01'   where  cs.SubjectCode = '$subjectCode'   union   select distinct c.ChapterCode, c.ChapterDisplayName from Chapter c    inner join ContentStructure cs on cs.ChapterCode = c.ChapterCode   inner join Subject s on s.SubjectCode = cs.SubjectCode   inner join TestScoreSummaryDetails tsc on tsc.ProductContentCode = cs.ProductContentCode   and tsc.studentusercode = '$userCode'  inner join TestScoreIndividualDetails tsi on   tsi.TestScoreIndividualDetailsId = tsc.FirstTestScoreIndividualDetailsId    and cs.ContentTypeCode in ( '02' ,'04', '06', '05')    where  cs.SubjectCode =  '$subjectCode'   union   select distinct c.ChapterCode, c.ChapterDisplayName from Chapter c    inner join ContentStructure cs on cs.ChapterCode = c.ChapterCode   inner join Subject s on s.SubjectCode = cs.SubjectCode   inner JOIN  SubjectiveTestScoreSummaryDetails sts on cs.ProductContentCode = sts.ProductContentCode  and cs.ContentTypeCode in ('04', '06', '05')    and sts.studentusercode = '$userCode'  where  cs.SubjectCode = '$subjectCode' ";
    } else {
      query =
          "select distinct c.ChapterCode, c.ChapterDisplayName from Chapter c   inner join ContentStructure cs on cs.ChapterCode = c.ChapterCode   inner join Subject s on s.SubjectCode = cs.SubjectCode   inner join StudentContentActivityIndividualDetails sca on sca.ProductContentCode = cs.ProductContentCode  and sca.studentusercode = '$userCode'   and cs.ContentTypeCode = '01'   and sca.AccessDateTime between '$FromDate' and '$ToDate'   where  cs.SubjectCode = '$subjectCode'   union   select distinct c.ChapterCode, c.ChapterDisplayName from Chapter c    inner join ContentStructure cs on cs.ChapterCode = c.ChapterCode   inner join Subject s on s.SubjectCode = cs.SubjectCode   inner join TestScoreSummaryDetails tsc on tsc.ProductContentCode = cs.ProductContentCode and tsc.studentusercode = '$userCode'  inner join TestScoreIndividualDetails tsi on tsi.TestScoreIndividualDetailsId = tsc.FirstTestScoreIndividualDetailsId    and tsi.AttemptedTestDate between  '$FromDate' and '$ToDate'   and cs.ContentTypeCode in ( '02' ,'04', '06', '05')    where  cs.SubjectCode =  '$subjectCode'   union   select distinct c.ChapterCode, c.ChapterDisplayName from Chapter c    inner join ContentStructure cs on cs.ChapterCode = c.ChapterCode   inner join Subject s on s.SubjectCode = cs.SubjectCode   inner JOIN  SubjectiveTestScoreSummaryDetails sts on cs.ProductContentCode = sts.ProductContentCode and cs.ContentTypeCode in ('04', '06', '05')    and sts.CreatedOn between   '$FromDate' and '$ToDate' and sts.studentusercode = '$userCode'  where  cs.SubjectCode = '$subjectCode' ";
    }

    var contentList = await db.rawQueryAllRows(query);

    if (contentList != null) {
      for (var content in contentList) {
        ChapterModel chapter = ChapterModel();
        chapter.chapterCode = content["ChapterCode"];
        chapter.chapterDisplayName = content["ChapterDisplayName"];
        chapter.testPercentage = 0;
        chapter.avPercentage = 0;
        List<GraphChapterModel> graphList = await getPerformanceGraphData(
            subjectCode: subjectCode,
            chapterCode: chapter.chapterCode ?? "",
            userCode: userCode,
            fromDate: FromDate,
            toDate: ToDate);
        for (GraphChapterModel graph in graphList) {
          if (graph.dataSetType.toString().equalsIgnoreCase("av")) {
            if (graph.valPerformed != null && graph?.valTotal != null) {
              chapter.avPercentage =
                  ((graph.valPerformed!.toInt() / graph.valTotal!.toInt())
                          .round() *
                      100);
            } else {
              chapter.avPercentage = 0;
            }
          } else {
            if (graph.valPerformed != null && graph?.valTotal != null) {
              chapter.testPercentage =
                  ((graph.valPerformed!.toInt() / graph.valTotal!.toInt())
                          .round() *
                      100);
            } else {
              chapter.testPercentage = 0;
            }
          }
        }
        chapterList.add(chapter);
      }
    }

    return chapterList;
  }

  static Future<List<GraphChapterModel>> getPerformanceGraphData(
      {required String subjectCode,
      required String chapterCode,
      required String userCode,
      required String fromDate,
      required String toDate}) async {
    CourseDBManager db = await CourseDBManager.getInstance();
    List<GraphChapterModel> graphList = [];
    AppLogger.log("graphList  is called ");
    try {
      String query;
      if (fromDate.isEmpty && toDate.isEmpty) {
        query =
            "select  'av' as type , count(c.ProductContentCode) as totalCount , count(s.ProductContentCode) as performed  from ContentStructure c left join StudentContentActivitySummaryDetails s on s.ProductContentCode = c.ProductContentCode and s.StudentUserCode = '$userCode'where c.ContentTypeCode = '01' and c.SubjectCode = '$subjectCode'  and c.ChapterCode = '$chapterCode'  union select 'test' as type ,count(c.ProductContentCode) as totalCount , count(s.ProductContentCode) as performed  from ContentStructure c left join TestScoreSummaryDetails s on s.ProductContentCode = c.ProductContentCode and s.StudentUserCode = '$userCode'where c.ContentTypeCode in ('02','04','05','06') and c.SubjectCode = '$subjectCode'   and c.ChapterCode = '$chapterCode' ";
      } else {
        query =
            "select  'av' as type , count(c.ProductContentCode) as totalCount , count(sca.ProductContentCode) as performed  from ContentStructure c left join StudentContentActivityIndividualDetails sca on sca.ProductContentCode = c.ProductContentCode and sca.studentusercode = '$userCode' and sca.AccessDateTime between '$fromDate' and '$toDate' where c.ContentTypeCode = '01' and c.SubjectCode = '$subjectCode'  and c.ChapterCode = '$chapterCode'  union select 'test' as type ,count(c.ProductContentCode) as totalCount , count(tsc.ProductContentCode) as performed  from ContentStructure c left join TestScoreSummaryDetails tsc on tsc.ProductContentCode = c.ProductContentCode and tsc.studentusercode = '$userCode' left join TestScoreIndividualDetails tsi on tsi.TestScoreIndividualDetailsId = tsc.FirstTestScoreIndividualDetailsId  and tsi.AttemptedTestDate between  '$fromDate' and '$toDate' where c.ContentTypeCode in ('02','04','05','06') and c.SubjectCode = '$subjectCode'  and c.ChapterCode = '$chapterCode' ";
      }
      var contentList = await db.rawQueryAllRows(query);

      if (contentList != null && contentList.isNotEmpty) {
        for (var content in contentList) {
          GraphChapterModel graph = GraphChapterModel();
          graph.dataSetType = content["type"].toString();
          graph.valPerformed =
              double.tryParse(content["performed"].toString() ?? "0");
          graph.valTotal =
              double.tryParse(content["totalCount"].toString() ?? "0");
          graphList.add(graph);
        }
      }
      AppLogger.log("graphList : ${graphList}");
    } catch (e) {
      AppLogger.log("error in graphList : ${e}");
    }
    return graphList;
  }

  static Future<List<AttendanceSummaryModel>> getAttendanceSummaryList(
      {required String subjectCode,
      required String fromDate,
      required String toDate,
      required int lectureScheduleType}) async {
    List<AttendanceSummaryModel> attendanceList = [];
    try {
      if (fromDate.isNotEmpty && toDate.isNotEmpty) {
        List<String> listOfDates = Utils.getDates(fromDate, toDate);
        for (var date in listOfDates) {
          AttendanceSummaryModel attendance = await getAttendanceSummaryVo(
              date: date,
              lectureScheduleType: lectureScheduleType,
              subjectCode: subjectCode);

          if (attendance != null) {
            attendanceList.add(attendance);
          }
        }
      } else {
        attendanceList = await getAllAttendanceSummaryList(
            lectureScheduleType: lectureScheduleType, subjectCode: subjectCode);
      }
    } catch (e) {}
    return attendanceList;
  }

  static Future<AttendanceSummaryModel> getAttendanceSummaryVo(
      {required String date,
      required int lectureScheduleType,
      required String subjectCode}) async {
    int totalAttendance = 0, presentCount = 0;

    CourseDBManager db = await CourseDBManager.getInstance();

    String query;
    if (lectureScheduleType == 1) {
      query =
          "select t.TeacherName, t.TeacherCode,t.StartTime, t.StopTime,t.LectureCode, s.SubjectDisplayName,s.SubjectCode, l.LessonPlanCode ,l.LessonPlanName, l.LessonPlanDisplayName , l.LessonPlanDesc, l.IsEOC,  a.InTime, a.OutTime, a.Reason, a.CreatedOn, a.Status  from TimeTable t  inner join Subject  s on t.SubjectCode = s.SubjectCode inner join LESSONPLAN l on t.LessonPlanCode = l.LessonPlanCode left outer join StudentLectureAttendanceDetails a on t.TimeTableId = a.LectureDetailsCode where StartTime LIKE '%$date%' and t.IsDeleted= '0' and t.SubjectCode = '$subjectCode' ";
    } else if (lectureScheduleType == 2) {
      query =
          "select t.TeacherName, t.TeacherCode,t.StartTime, t.StopTime,t.LectureCode, s.SubjectDisplayName,s.SubjectCode, c.LPCode , c.LPName, c.LPDisplayName , c.LPDescription, null as IsEOC,  a.InTime, a.OutTime, a.Reason, a.CreatedOn, a.Status  from TimeTable t  inner join Subject  s on t.SubjectCode = s.SubjectCode inner join CustomLessonPlan c on t.LessonPlanCode = c.LPCode left outer join StudentLectureAttendanceDetails a on t.TimeTableId = a.LectureDetailsCode where StartTime LIKE '%$date%' and t.IsDeleted= '0' and t.SubjectCode = '$subjectCode' ";
    } else {
      query =
          "select TeacherName, TeacherCode,StartTime, StopTime,LectureCode, SubjectDisplayName,SubjectCode,LessonPlanCode ,LessonPlanName, LessonPlanDisplayName , LessonPlanDesc, IsEOC,InTime, OutTime, Reason, CreatedOn, Status from (select t.TeacherName, t.TeacherCode,t.StartTime, t.StopTime,t.LectureCode, s.SubjectDisplayName,s.SubjectCode, l.LessonPlanCode ,l.LessonPlanName, l.LessonPlanDisplayName , l.LessonPlanDesc, l.IsEOC,  a.InTime, a.OutTime, a.Reason, a.CreatedOn, a.Status  from TimeTable t  inner join Subject  s on t.SubjectCode = s.SubjectCode inner join LESSONPLAN l on t.LessonPlanCode = l.LessonPlanCode left outer join StudentLectureAttendanceDetails a on t.TimeTableId = a.LectureDetailsCode where StartTime LIKE '%$date%' and t.IsDeleted= '0' and t.SubjectCode = '$subjectCode' Union  select t.TeacherName, t.TeacherCode,t.StartTime, t.StopTime,t.LectureCode, s.SubjectDisplayName,s.SubjectCode, c.LPCode , c.LPName, c.LPDisplayName , c.LPDescription, null as IsEOC,  a.InTime, a.OutTime, a.Reason, a.CreatedOn, a.Status  from TimeTable t  inner join Subject  s on t.SubjectCode = s.SubjectCode inner join CustomLessonPlan c on t.LessonPlanCode = c.LPCode left outer join StudentLectureAttendanceDetails a on t.TimeTableId = a.LectureDetailsCode where StartTime LIKE '%$date%' and t.IsDeleted= '0' and t.SubjectCode = '$subjectCode' )";
    }

    var contentList = await db.rawQueryAllRows(query);
    List<LectureModel> lectureList = [];
    AttendanceSummaryModel attendance = AttendanceSummaryModel();
    attendance.groupName = date;
    if (contentList != null) {
      for (var content in contentList) {
        totalAttendance + 1;
        LectureModel lecture = LectureModel();
        lecture.teacherCode =
            content[CourseDBTableColumn.columnUserTimeTableTeacherCode];
        lecture.teacherName =
            content[CourseDBTableColumn.columnUserTimeTableTeacherName];
        lecture.subjectCode =
            content[CourseDBTableColumn.columnUserTimeTableSubjectCode];
        lecture.subjectName =
            content[CourseDBTableColumn.columnSubjectDisplayName];
        lecture.startTime =
            content[CourseDBTableColumn.columnUserTimeTableStartTime];
        lecture.stopTime =
            content[CourseDBTableColumn.columnUserTimeTableStopTime];
        String inTime, outTime;

        inTime =
            content[CourseDBTableColumn.columnLectureAttendanceDetailsInTime];
        outTime =
            content[CourseDBTableColumn.columnLectureAttendanceDetailsInTime];
        lecture.inTime = inTime;
        lecture.outTime = outTime;
        if (inTime.isNotEmpty && outTime.isNotEmpty) {
          presentCount = presentCount + 1;
        }
        lecture.feedback =
            content[CourseDBTableColumn.columnLectureAttendanceDetailsReason];
        lecture.createdOn = content[
            CourseDBTableColumn.columnLectureAttendanceDetailsCreatedOn];
        lecture.lectureCode =
            content[CourseDBTableColumn.columnUserTimeTableLectureCode];

        LessonPlanModel lesson = LessonPlanModel();
        lesson.lessonPlanCode =
            content[CourseDBTableColumn.columnLessonPlanCode];
        lesson.lessonPlanName =
            content[CourseDBTableColumn.columnLessonPlanName];
        lesson.lessonPlanDisplayName =
            content[CourseDBTableColumn.columnLessonPlanDisplayName];
        lesson.lessonPlanDesc =
            content[CourseDBTableColumn.columnLessonPlanDesc];
        lesson.isEoc = content[CourseDBTableColumn.columnLessonPlanIsEOC];

        lecture.lessonPlan = lesson;

        lectureList.add(lecture);
      }
      attendance.totalAttendance = totalAttendance;
      attendance.presentCount = presentCount;
      attendance.lectureList = lectureList;
    }

    return attendance;
  }

  static Future<List<AttendanceSummaryModel>> getAllAttendanceSummaryList(
      {required int lectureScheduleType, required String subjectCode}) async {
    CourseDBManager db = await CourseDBManager.getInstance();
    List<AttendanceSummaryModel> attendanceList = [];

    try {
      String query;
      if (lectureScheduleType == 1) {
        query =
            "select distinct date(t.StartTime) as StartTime  from TimeTable t  inner join Subject  s on t.SubjectCode = s.SubjectCode inner join LESSONPLAN l on t.LessonPlanCode = l.LessonPlanCode left outer join StudentLectureAttendanceDetails a on t.TimeTableId = a.LectureDetailsCode where t.IsDeleted= '0' and t.SubjectCode = '$subjectCode' ";
      } else if (lectureScheduleType == 2) {
        query =
            "select distinct date(t.StartTime) as StartTime from TimeTable t  inner join Subject  s on t.SubjectCode = s.SubjectCode inner join CustomLessonPlan c on t.LessonPlanCode = c.LPCode left outer join StudentLectureAttendanceDetails a on t.TimeTableId = a.LectureDetailsCode where t.IsDeleted= '0' and t.SubjectCode = '$subjectCode' ";
      } else {
        query =
            "select distinct date(StartTime) as StartTime from (select distinct t.StartTime  from TimeTable t  inner join Subject  s on t.SubjectCode = s.SubjectCode inner join LESSONPLAN l on t.LessonPlanCode = l.LessonPlanCode left outer join StudentLectureAttendanceDetails a on t.TimeTableId = a.LectureDetailsCode where  t.IsDeleted= '0' and t.SubjectCode = '$subjectCode' Union  select distinct t.StartTime  from TimeTable t  inner join Subject  s on t.SubjectCode = s.SubjectCode inner join CustomLessonPlan c on t.LessonPlanCode = c.LPCode left outer join StudentLectureAttendanceDetails a on t.TimeTableId = a.LectureDetailsCode where t.IsDeleted= '0' and t.SubjectCode = '$subjectCode' )";
      }
      var contentList = await db.rawQueryAllRows(query);
      if (contentList != null) {
        for (var content in contentList) {
          String date = content["date"];
          AttendanceSummaryModel attendance = await getAttendanceSummaryVo(
              date: date,
              lectureScheduleType: lectureScheduleType,
              subjectCode: subjectCode);
          attendanceList.add(attendance);
        }
      }
    } catch (e) {}

    return attendanceList;
  }

  static Future<List<ActivityChildModel>> getPerformanceChildData(
      {required String subjectCode,
      required String chapterCode,
      required String userCode,
      required String fromDate,
      required String toDate}) async {
    CourseDBManager db = await CourseDBManager.getInstance();
    List<ActivityChildModel> childList = [];

    String query;

    try {
      if (fromDate.isEmpty && toDate.isEmpty) {
        query =
            " select ModuleCode,ModuleDisplayName,ContentAccessCount, MarksObtained,TestTotalMarks,  ContentTypeCode,TestCategoryName,TestName,TestCode,SolutionStatus,AvDate, TestDate  from (   SELECT A.ModuleCode, A.ModuleDisplayName, A.ContentAccessCount, B.MarksObtained,B.TestTotalMarks,    A.ContentTypeCode,B.TestCategoryName, B.TestName,B.TestCode,B.SolutionStatus, A.AvDate, B.TestDate   FROM   (select  m.ModuleCode,m.ModuleDisplayName,tsc.ContentAccessCount, cs.ContentTypeCode,   sca.AccessDateTime as AvDate  from ContentStructure cs    inner join Module m on m.ModuleCode = cs.ModuleCode     LEFT join  StudentContentActivitySummaryDetails tsc on tsc.ProductContentCode = cs.ProductContentCode  and tsc.studentusercode = '$userCode'  LEFT join StudentContentActivityIndividualDetails sca  on tsc.ProductContentCode = sca.ProductContentCode   where cs.ContentTypeCode in ('01')   and  cs.SubjectCode =  '$subjectCode' and cs.ChapterCode = '$chapterCode'       )A   left join  (select m.ModuleCode,m.ModuleDisplayName,tsi.MarksObtained,tsi.TestTotalMarks,cs.ContentTypeCode, cs.TestCategoryName, t.TestName,t.TestCode,tsc.SolutionStatus, tsi.AttemptedTestDate as TestDate     from ContentStructure cs   inner join Module m on m.ModuleCode = cs.ModuleCode   LEFT join TestScoreSummaryDetails tsc on tsc.ProductContentCode = cs.ProductContentCode  and tsc.studentusercode = '$userCode'  LEFT join TestScoreIndividualDetails tsi   on tsi.TestScoreIndividualDetailsId = tsc.FirstTestScoreIndividualDetailsId   LEFT join Test t on t.TestCode = cs.TestCode     where  cs.SubjectCode =  '$subjectCode' and cs.ChapterCode = '$chapterCode' and cs.ContentTypeCode in ('02')) B ON A.ModuleCode = B.ModuleCode    group by A.ModuleCode    union    select  l.LessonPlanCode, l.LessonPlanDisplayName,null, tsi.MarksObtained,tsi.TestTotalMarks,cs.ContentTypeCode,    cs.TestCategoryName, t.TestName,t.TestCode,tsc.SolutionStatus, null as AvDate, tsi.AttemptedTestDate as TestDate    from ContentStructure cs   inner join TestScoreSummaryDetails tsc on tsc.ProductContentCode = cs.ProductContentCode and tsc.studentusercode = '$userCode'  inner join TestScoreIndividualDetails tsi on tsi.TestScoreIndividualDetailsId = tsc.FirstTestScoreIndividualDetailsId   inner join LessonPLan l on l.LessonPlanCode = cs.LessonPlanCode   inner join Test t on t.TestCode = cs.TestCode   and cs.ContentTypeCode in ('04')   where  cs.SubjectCode = '$subjectCode' and cs.ChapterCode = '$chapterCode'    union    select  c.ChapterCode, c.ChapterDisplayName,null, tsi.MarksObtained,tsi.TestTotalMarks,cs.ContentTypeCode,    cs.TestCategoryName, t.TestName,t.TestCode,tsc.SolutionStatus, null as AvDate, tsi.AttemptedTestDate as TestDate    from ContentStructure cs   inner join TestScoreSummaryDetails tsc on tsc.ProductContentCode = cs.ProductContentCode and tsc.studentusercode = '$userCode'  inner join TestScoreIndividualDetails tsi on tsi.TestScoreIndividualDetailsId = tsc.FirstTestScoreIndividualDetailsId   inner join Chapter c on c.ChapterCode = cs.ChapterCode   inner join Test t on t.TestCode = cs.TestCode   and cs.ContentTypeCode in ('05','06')   where  cs.SubjectCode = '$subjectCode' and cs.ChapterCode = '$chapterCode'    union   select  l.LessonPlanCode, l.LessonPlanDisplayName,null,sts.TotalMarksScored,sts.TotalPaperMark,   cs.ContentTypeCode , cs.TestCategoryName, t.TestName,t.TestCode,'L', null as AvDate, sts.CreatedOn as TestDate    from ContentStructure cs   inner JOIN  SubjectiveTestScoreSummaryDetails sts on cs.ProductContentCode = sts.ProductContentCode and sts.studentusercode = '$userCode'  inner join LessonPLan l on l.LessonPlanCode = cs.LessonPlanCode   inner join Test t on t.TestCode = cs.TestCode   and cs.ContentTypeCode in ('04')   where  cs.SubjectCode = '$subjectCode' and cs.ChapterCode = '$chapterCode'   union   select  c.ChapterCode, c.ChapterDisplayName,null,sts.TotalMarksScored,sts.TotalPaperMark,   cs.ContentTypeCode , cs.TestCategoryName, t.TestName,t.TestCode,'L', null as AvDate, sts.CreatedOn as TestDate   from ContentStructure cs   inner JOIN  SubjectiveTestScoreSummaryDetails sts on cs.ProductContentCode = sts.ProductContentCode and sts.studentusercode = '$userCode'  inner join Chapter c on c.ChapterCode = cs.ChapterCode   inner join Test t on t.TestCode = cs.TestCode   and cs.ContentTypeCode in ('05','06')   where  cs.SubjectCode = '$subjectCode' and cs.ChapterCode = '$chapterCode' ) order by ContentTypeCode";
      } else {
        query =
            " select ModuleCode,ModuleDisplayName,ContentAccessCount, MarksObtained,TestTotalMarks,  ContentTypeCode,TestCategoryName,TestName,TestCode,SolutionStatus,AvDate, TestDate  from (   SELECT A.ModuleCode, A.ModuleDisplayName, A.ContentAccessCount, B.MarksObtained,B.TestTotalMarks,    A.ContentTypeCode,B.TestCategoryName, B.TestName,B.TestCode,B.SolutionStatus, A.AvDate, B.TestDate   FROM   (select  m.ModuleCode,m.ModuleDisplayName,tsc.ContentAccessCount, cs.ContentTypeCode, sca.AccessDateTime as AvDate  from ContentStructure cs    inner join Module m on m.ModuleCode = cs.ModuleCode     LEFT join  StudentContentActivitySummaryDetails tsc on tsc.ProductContentCode = cs.ProductContentCode  and tsc.studentusercode = '$userCode'  LEFT join StudentContentActivityIndividualDetails sca  on tsc.ProductContentCode = sca.ProductContentCode and sca.AccessDateTime between   '$fromDate' and '$toDate'    where cs.ContentTypeCode in ('01')   and  cs.SubjectCode =  '$subjectCode' and cs.ChapterCode = '$chapterCode'       )A   left join  (select m.ModuleCode,m.ModuleDisplayName,tsi.MarksObtained,tsi.TestTotalMarks,cs.ContentTypeCode, cs.TestCategoryName, t.TestName,t.TestCode,tsc.SolutionStatus, tsi.AttemptedTestDate as TestDate     from ContentStructure cs   inner join Module m on m.ModuleCode = cs.ModuleCode   LEFT join TestScoreSummaryDetails tsc on tsc.ProductContentCode = cs.ProductContentCode  and tsc.studentusercode = '$userCode'  LEFT join TestScoreIndividualDetails tsi on tsi.TestScoreIndividualDetailsId = tsc.FirstTestScoreIndividualDetailsId and tsi.AttemptedTestDate between   '$fromDate' and '$toDate'   LEFT join Test t on t.TestCode = cs.TestCode     where  cs.SubjectCode =  '$subjectCode' and cs.ChapterCode = '$chapterCode' and cs.ContentTypeCode in ('02')) B ON A.ModuleCode = B.ModuleCode   WHERE A.AvDate between   '$fromDate' and '$toDate' OR B.TestDate between   '$fromDate' and '$toDate'  group by A.ModuleCode    union    select  l.LessonPlanCode, l.LessonPlanDisplayName,null, tsi.MarksObtained,tsi.TestTotalMarks,cs.ContentTypeCode,    cs.TestCategoryName, t.TestName,t.TestCode,tsc.SolutionStatus, null as AvDate, tsi.AttemptedTestDate as TestDate    from ContentStructure cs   inner join TestScoreSummaryDetails tsc on tsc.ProductContentCode = cs.ProductContentCode and tsc.studentusercode = '$userCode'  inner join TestScoreIndividualDetails tsi on tsi.TestScoreIndividualDetailsId = tsc.FirstTestScoreIndividualDetailsId   inner join LessonPLan l on l.LessonPlanCode = cs.LessonPlanCode   inner join Test t on t.TestCode = cs.TestCode   and tsi.AttemptedTestDate between '$fromDate' and '$toDate'  and cs.ContentTypeCode in ('04')   where  cs.SubjectCode = '$subjectCode' and cs.ChapterCode = '$chapterCode'    union    select  c.ChapterCode, c.ChapterDisplayName,null, tsi.MarksObtained,tsi.TestTotalMarks,cs.ContentTypeCode,    cs.TestCategoryName, t.TestName,t.TestCode,tsc.SolutionStatus, null as AvDate, tsi.AttemptedTestDate as TestDate    from ContentStructure cs   inner join TestScoreSummaryDetails tsc on tsc.ProductContentCode = cs.ProductContentCode and tsc.studentusercode = '$userCode'  inner join TestScoreIndividualDetails tsi on tsi.TestScoreIndividualDetailsId = tsc.FirstTestScoreIndividualDetailsId   inner join Chapter c on c.ChapterCode = cs.ChapterCode   inner join Test t on t.TestCode = cs.TestCode   and tsi.AttemptedTestDate between '$fromDate' and '$toDate'  and cs.ContentTypeCode in ('05','06')   where  cs.SubjectCode = '$subjectCode' and cs.ChapterCode = '$chapterCode'    union   select  l.LessonPlanCode, l.LessonPlanDisplayName,null,sts.TotalMarksScored,sts.TotalPaperMark,   cs.ContentTypeCode , cs.TestCategoryName, t.TestName,t.TestCode,'L', null as AvDate, sts.CreatedOn as TestDate    from ContentStructure cs   inner JOIN  SubjectiveTestScoreSummaryDetails sts on cs.ProductContentCode = sts.ProductContentCode and sts.studentusercode = '$userCode'  inner join LessonPLan l on l.LessonPlanCode = cs.LessonPlanCode   inner join Test t on t.TestCode = cs.TestCode   and cs.ContentTypeCode in ('04')  and sts.CreatedOn between   '$fromDate' and '$toDate'   where  cs.SubjectCode = '$subjectCode' and cs.ChapterCode = '$chapterCode'   union   select  c.ChapterCode, c.ChapterDisplayName,null,sts.TotalMarksScored,sts.TotalPaperMark,   cs.ContentTypeCode , cs.TestCategoryName, t.TestName,t.TestCode,'L', null as AvDate, sts.CreatedOn as TestDate   from ContentStructure cs   inner JOIN  SubjectiveTestScoreSummaryDetails sts on cs.ProductContentCode = sts.ProductContentCode and sts.studentusercode = '$userCode'  inner join Chapter c on c.ChapterCode = cs.ChapterCode   inner join Test t on t.TestCode = cs.TestCode   and cs.ContentTypeCode in ('05','06')  and sts.CreatedOn between   '$fromDate' and '$toDate'   where  cs.SubjectCode = '$subjectCode' and cs.ChapterCode = '$chapterCode' ) order by ContentTypeCode";
      }
      /*0 ModuleCode
                           1 ModuleDisplayName
                           2 ContentAcessCount
                           3 MarksObtained
                           4 TestTotalMarks
                           5 ContentTypeCode
                           6 TestCategoryName
                           7 TestName
                           8 TestCode
                           9 SolutionStatus
                        */

      var contentList = await db.rawQueryAllRows(query);
      if (contentList != null) {
        for (var content in contentList) {
          ActivityChildModel avChild = ActivityChildModel.fromJson(content);
          double ObtainedMark = 0, TotalMark = 0, percent = 0;
          if (avChild.totalMarks?.isNotEmpty == true &&
              avChild.obtainedMarks?.isNotEmpty == true) {
            ObtainedMark = double.tryParse(avChild.obtainedMarks ?? "0") ?? 0;
            TotalMark = double.tryParse(avChild.totalMarks ?? "0") ?? 0;
            percent = ((ObtainedMark / TotalMark) * 100);
            avChild.activityPercentage = "${sprintf("%.1f", [percent])} %";
          } else {
            avChild.activityPercentage = "";
          }
          if (avChild.avLectureCount?.isNotEmpty == true ||
              avChild.obtainedMarks?.isNotEmpty == true) {
            childList.add(avChild);
          }
        }
      }
    } catch (e) {}

    return childList;
  }

  static Future<ProductContentDetailModel?> getTestDetailsToViewSolution(
      String testCode, String userCode) async {
    CourseDBManager db = await CourseDBManager.getInstance();

    String query =
        " SELECT c.*, t.TestStatus,t.SolutionStatus, te.PaperTotalMarks,t.TestAttemptedCount, te.IsTextSolution, te.IsAVSolution ,te.PaperQuestionCode,te.TestUpdateStatus  FROM ContentStructure c  left outer join TestScoreSummaryDetails t on c.ProductContentCode =  t.ProductContentCode and t.StudentUserCode = '$userCode'  left outer join Test te on te.TestCode = c.TestCode  WHERE c.TestCode='$testCode'  and c.IsDeleted ='0'";

    var contentList = await db.rawQueryAllRows(query);

    if (contentList != null) {
      var content = contentList.elementAt(0);

       ProductContentDetailModel productContent = ProductContentDetailModel.fromMap(content);

      return productContent;

    }
  }

  static updateVideoPauseStatus({required String module, required String userCode, required  int time, required int videoEndDuration}) async{
    CourseDBManager db = await CourseDBManager.getInstance();

    try {
      final content;
      Map<String, dynamic> values = {
        CourseDBTableColumn.columnVideoTimeId: module,
        CourseDBTableColumn.columnVideoUserCode: userCode,
        CourseDBTableColumn.columnVideoPosition: time,
        CourseDBTableColumn.columnVideoEndDuration:videoEndDuration
      };
      String whereClause =
          "${CourseDBTableColumn.columnVideoTimeId} = '${module ?? ""}'  AND ${CourseDBTableColumn.columnVideoUserCode} = '$userCode' ;";
      AppLogger.log(" manipulateRevisionDetails  : ${whereClause}");
      bool? isRecordExists = await _isRecordExists(
        CourseDBTableColumn.tableVideoTime,
        columnName: CourseDBTableColumn.columnVideoTimeId,
        where: whereClause,
      );

      if (!isRecordExists) {
        content = await db.insertWithConfig(
          CourseDBTableColumn.tableVideoTime,
          values,
        );
      } else {
        content = await db.updateWithConfig(
          CourseDBTableColumn.tableVideoTime,
          values,
          whereClause,
        );
      }

      return true;
    } catch (e) {
      return false;
    }

  }
}

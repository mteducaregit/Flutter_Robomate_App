import 'dart:async';

import 'package:path/path.dart';
import 'package:robomate/helpers/app_common.dart';
import 'package:robomate/klt/util/constants.dart';
import 'package:robomate/models/chapter_activation_model.dart';
import 'package:robomate/models/chapter_module_model.dart';
import 'package:robomate/models/product_content_details_model.dart';
import 'package:robomate/models/question_model.dart';
import 'package:robomate/models/revision_model.dart';
import 'package:robomate/models/subject_test_summary_model.dart';
import 'package:robomate/models/test_model.dart';

import '../../models/chapter_model.dart';
import '../../models/subject_list_model.dart';
import '../../models/subjective_answer_sheet_model.dart';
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
    if (listOfSubjects != null) {
      return List<SubjectListModel>.from(
          listOfSubjects.map((x) => SubjectListModel.fromJson(x)));
    }
    return [];
  }

  // todo : the old code doesn't contain percentage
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
    final chapterList = await db.rawQueryAllRows(query);
    if (chapterList != null) {
      List<ChapterModel> chaptersWithoutPercentage = List<ChapterModel>.from(
          chapterList.map((x) => ChapterModel.fromJson(x)));

      List<ChapterModel> chaptersWithPercentage = await addPercentageInChapters(
          chapters: chaptersWithoutPercentage,
          subjectCode: subjectCode,
          userCode: userCode);

      return chaptersWithPercentage.isNotEmpty
          ? chaptersWithPercentage
          : chaptersWithoutPercentage;
    }
    return [];
  }

  // in Android ( getPercentageCoveredChapterwise )
  static Future<List<ChapterModel>> addPercentageInChapters({
    required List<ChapterModel> chapters,
    required String subjectCode,
    required String userCode,
  }) async {
    try {
      CourseDBManager db = await CourseDBManager.getInstance();
      List<ChapterModel> outputModel = [];
      for (var eachChapter in chapters) {
        String chapterCode = eachChapter.chapterCode ?? '';
        String query = '''
        select  
        SUM( CASE WHEN c.ContentTypeCode = '01'  
        or c.ContentTypeCode = '09'   
        or c.ContentTypeCode = '10'   
        or c.ContentTypeCode = '11' THEN 1 else 0 end) 'AV Lecture',  
        
        SUM( CASE WHEN c.ContentTypeCode = '02'  
        or c.ContentTypeCode = '04' 
        or c.ContentTypeCode = '05'  
        or c.ContentTypeCode = '06' 
        or c.ContentTypeCode = '12' THEN 1 else 0 end) 'EOM',  
        
        count(s.ProductContentCode) , 
        count(t.ProductContentCode) from ContentStructure  c   
        left outer join StudentContentActivitySummaryDetails s on c.ProductContentCode = s.ProductContentCode 
        and s.studentusercode = '$userCode' 
        left outer join TestScoreSummaryDetails t on c.ProductContentCode =  t.ProductContentCode  
        and t.TestTotalMarks is not null  and t.studentusercode = '$userCode' 
        where c.SubjectCode ='$subjectCode' 
        and c.ContentTypeCode in('01','02','04','05','06','09','10','11','12') 
        and c.ChapterCode = '$chapterCode'
        ''';
        final jsonContainingForPercentage = await db.rawQueryAllRows(query);

        if (jsonContainingForPercentage != null) {
          AppLogs.debug(tag: "ky.per", message: jsonContainingForPercentage);
          // [{
          // AV Lecture: 4,
          // EOM: 4,
          // count(s.ProductContentCode): 0,
          // count(t.ProductContentCode): 0
          // }]
          double percentage = 0.0;
          final percentageCalculation = jsonContainingForPercentage.first;
          int avCount = percentageCalculation.containsKey('AV Lecture')
              ? percentageCalculation['AV Lecture']
              : 0;
          int testCount = percentageCalculation.containsKey('EOM')
              ? percentageCalculation['EOM']
              : 0;
          int avViewCount =
              percentageCalculation.containsKey('count(s.ProductContentCode)')
                  ? percentageCalculation['count(s.ProductContentCode)']
                  : 0;
          int textViewCount =
              percentageCalculation.containsKey('count(t.ProductContentCode)')
                  ? percentageCalculation['count(t.ProductContentCode)']
                  : 0;
          double totalContents = (avCount + testCount).toDouble();
          double viewedCount = (avViewCount + textViewCount).toDouble();
          if (totalContents != 0.0) {
            percentage = (viewedCount / totalContents) * 100;
          }
          final newModel = eachChapter;
          eachChapter.avPercentage = percentage;
          outputModel.add(newModel);
        }
      }
      return outputModel;
    } catch (e) {
      return chapters;
    }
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

      final chapterModuleList = await db.rawQueryAllRows(query);
      if (chapterModuleList != null) {
        return List<ChapterModuleModel>.from(
            chapterModuleList.map((x) => ChapterModuleModel.fromJson(x)));
      }
    } catch (e) {}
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
      // db.execute("ALTER TABLE $tableName ADD COLUMN $columnName $columnType");
    }
  }

  static Future<void> insertTableIfNotAvailableInTable(String query) async {
    CourseDBManager db = await CourseDBManager.getInstance();
    try {
      db.rawQueryAllRows(query);
    } catch (e) {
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

    final topicList = await db.rawQueryAllRows(query);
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

    final contentList = await db.rawQueryAllRows(query);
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

    final contentTypeCode = await db.rawQueryAllRows(query);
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

    final content = await db.rawQueryAllRows(query);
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
      final map = count?.first;

      return map?.values.first > 0;
    } catch (e) {
      return false;
    }
  }

  static Future<List<bool>> getTestTabStatus(String chapterCode) async {
    //In Android
    // module = "ChapterCode='" + chapterCode + "' and ContentTypeCode = '02' and IsDeleted ='0'"
    // lecture = "ChapterCode='" + chapterCode + "' and ContentTypeCode = '04' and IsDeleted ='0'"
    // chapter = "ChapterCode='" + chapterCode + "' and ContentTypeCode in('05','06') and IsDeleted ='0'"

    List<bool> testStatusList = [];

    bool module = await _isRecordExists(
        CourseDBTableColumn.tableContentStructure,
        columnName: CourseDBTableColumn.columnProductContentCode,
        where:
            "ChapterCode='$chapterCode' and ContentTypeCode = '02' and IsDeleted ='0'");
    AppLogs.debug(tag: "getTestTabStatus.module - ", message: module);

    bool lecture = await _isRecordExists(
        CourseDBTableColumn.tableContentStructure,
        columnName: CourseDBTableColumn.columnProductContentCode,
        where:
            "ChapterCode='$chapterCode' and ContentTypeCode = '04' and IsDeleted ='0'");
    AppLogs.debug(tag: "getTestTabStatus.lecture - ", message: lecture);

    bool chapter = await _isRecordExists(
        CourseDBTableColumn.tableContentStructure,
        columnName: CourseDBTableColumn.columnProductContentCode,
        where:
            "ChapterCode='$chapterCode' and ContentTypeCode in('05','06')  and IsDeleted ='0'");
    AppLogs.debug(tag: "getTestTabStatus.chapter - ", message: chapter);

    testStatusList.add(module);
    testStatusList.add(lecture);
    testStatusList.add(chapter);

    return testStatusList;
  }

  // todo : this query is not properly worked when inserting user choice to DB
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
        query = """
     SELECT distinct 
     c.*,
     t.TestStatus,
     t.SolutionStatus, 
     te.PaperTotalMarks,
     t.TestAttemptedCount, 
     m.ModuleDisplayName   
     FROM ContentStructure c  
     inner join Module m 
     on c.ModuleCode = m.ModuleCode  
     left outer join (
     select  
     ProductContentCode,TestStatus, SolutionStatus, sum(TestAttemptedCount)  'TestAttemptedCount' 
     from TestScoreSummaryDetails  
     where  StudentuserCode = '$userCode' 
     and CenterCode = '$centerCode' 
     and BatchCode = '$batchCode' group by ProductContentCode  ) t 
     on c.ProductContentCode =  t.ProductContentCode  
     left outer join Test te 
     on te.TestCode = c.TestCode  
     WHERE c.ChapterCode='$chapterCode' and c.ContentTypeCode='$contentTypeCode' 
     and c.IsDeleted ='0'
     """;
        // ContentStructure c
        // Module m
        // TestScoreSummaryDetails t
        // Test te
      }

      final content = await db.rawQueryAllRows(query);

      AppLogs.debug(tag: "k.test.module.db.query", message: content);
      if (content != null) {
        AppLogs.debug(tag: "k.test.module.db.query.notnull", message: content);
        List<ProductContentDetailModel> models =
            List<ProductContentDetailModel>.from(
                content.map((x) => ProductContentDetailModel.fromDb(x)));
        AppLogs.debug(tag: "k.test.module.db.query.model", message: models);
        return models;
      }
      AppLogs.debug(tag: "k.test.module.db.query.null", message: content);
      return [];
    } catch (e) {
      AppLogs.debug(tag: "k.test.module.db.query.error", message: e);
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
        return List<TestModel>.from(content.map((x) => TestModel.fromJson(x)))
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

  static Future<List<dynamic>> getTestSummaryDetails({
    required String productContentCode,
    required String userCode,
  }) async {
    try {
      CourseDBManager db = await CourseDBManager.getInstance();
      String query = "select "
          "s.TestBestScoreObtained,"
          "i2.MarksObtained as first, "
          "i.MarksObtained as last, "
          "s.TestAttemptedCount, "
          "i2.TestScoreIndividualDetailsId as id1,"
          "i.TestScoreIndividualDetailsId as id2 "
          "from (select max(Marksobtained) 'TestBestScoreObtained', "
          "min(AttemptedTestDate) 'Mi', Max(AttemptedTestDate) 'Mx', "
          "count(1) 'TestAttemptedCount' "
          "from TestScoreIndividualDetails where  StudentuserCode = '$userCode'  "
          "and ProductContentCode = '$productContentCode') s  "
          "inner join TestScoreIndividualDetails i "
          "on s.Mx = i.AttemptedTestDate "
          "and i.StudentuserCode = '$userCode'  "
          "and i.ProductContentCode = '$productContentCode'  "
          "inner join TestScoreIndividualDetails i2 "
          "on i2.AttemptedTestDate = s.Mi "
          "and i2.StudentuserCode = '$userCode'  "
          "and i2.ProductContentCode = '$productContentCode'";

      final content = await db.rawQueryAllRows(query);

      AppLogs.debug(tag: "linn.db.testSummary", message: content);

      if (content != null) {
        Map<String, dynamic> row = content.first;

        // best, first, last, total , id1, id2
        dynamic best = row['TestBestScoreObtained'];
        dynamic first = row['first'];
        dynamic last = row['last'];
        dynamic total = row['TestAttemptedCount'];
        dynamic id1 = row['id1']?.toString() ?? '';
        dynamic id2 = row['id2']?.toString() ?? '';

        AppLogs.debug(
            tag: "linn.db.testSummary.data",
            message: "$best : $first : $last : $total : $id1 : $id2");
        return [best, first, last, total, id1, id2];
      }
      return [];
    } catch (e) {
      return [];
    }
  }

  static Future<bool> manipulateRevisionDetails(
      RevisionModel model, String userCode) async {
    try {
      CourseDBManager db = await CourseDBManager.getInstance();
      final content;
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
    String query =
        "Delete from Revision where  ProductContentCode = '$productContentCode' and  UserCode = '$userCode' ";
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

  static Future<List<QuestionModel>?> getQuestions(
      {required String questionCode}) async {
    try {
      CourseDBManager db = await CourseDBManager.getInstance();

      // select distinct QuestionCode,QuestionText,QuestionType,Option1,Option2,Option3,Option4,Option5,Option6,RightAns,WrongAns,SkipMarks,ParagraphText,IsTextualExpl,IsAVExpl,AnswerText,Explanation,ProductContentCodeAV,ProductContentCodeTAT,StartTime,EndTime,Instructions,MatchA,MatchB,MatchC from Question where QuestionCode in (  'QS0157106','QS0126929','QS0126915','QS0126940','QS0126936' )

      String distinctQuery = """
      select distinct
      QuestionCode,QuestionText,QuestionType,Option1,Option2,Option3,Option4,Option5,Option6,RightAns,WrongAns,SkipMarks,ParagraphText,IsTextualExpl,IsAVExpl,AnswerText,Explanation,ProductContentCodeAV,ProductContentCodeTAT,StartTime,EndTime,Instructions,MatchA,MatchB,MatchC
      from Question where QuestionCode in ( $questionCode )
      """;

      String query =
          "select * from ${CourseDBTableColumn.tableQuestion} where QuestionCode in ( $questionCode )";

      final content = await db.rawQueryAllRows(distinctQuery);

      if (content != null) {
        final questions = List<QuestionModel>.from(
            content.map((x) => QuestionModel.fromDbJson(x)));
        return questions;
      } else {
        return null;
      }
    } catch (e) {
      return null;
    }
    // return null;
  }

  // KLT
  static Future<void> saveQuestions({
    required List<QuestionModel> questions,
  }) async {
    CourseDBManager db = await CourseDBManager.getInstance();
    for (var question in questions) {
      await db.insertWithConfig(
          CourseDBTableColumn.tableQuestion, question.toDBJson());
    }
  }

  static Future<void> saveTestIndividualResult({
    required TestModel testModel,
    required String individualId,
  }) async {
    CourseDBManager db = await CourseDBManager.getInstance();
    await db.insertWithConfig(
      CourseDBTableColumn.testScoreIndividualDetails,
      testModel.toTestScoreIndividualDetailsJson(individualId),
    );
  }

  static Future<void> saveTestResult({
    required TestModel testVo,
    required String individualId,
  }) async {
    CourseDBManager db = await CourseDBManager.getInstance();

    for (int i = 0; i < (testVo.questionList?.length ?? 0); i++) {
      QuestionModel question = testVo.questionList![i];
      Map<String, dynamic> value = {};
      //id
      String testResultId = getUniqueQuestionIDs(
        testVo.studentUserCode!,
        AppConstants.USER_ACTIVITY_TEST_QUESTION_INDIVIDUAL_ID,
        question.questionCode!,
      );

      value[CourseDBTableColumn.colTestResultDetailsUserCode] =
          testVo.studentUserCode;
      value[CourseDBTableColumn.colTestResultDetailsCenterCode] =
          testVo.centerCode;
      value[CourseDBTableColumn.colTestResultDetailsBatchCode] =
          testVo.batchCode;
      value[CourseDBTableColumn.COL_TESTRESULTDETAILS_PRODUCTCODE] =
          testVo.productCode;
      value[CourseDBTableColumn.COL_TESTRESULTDETAILS_PRODUCTCONTENTCODE] =
          testVo.productContentCode;
      value[CourseDBTableColumn.COL_TESTRESULTDETAILS_TESTCODE] =
          testVo.testCode;
      value[CourseDBTableColumn.COL_TESTRESULTDETAILS_QUESTIONCODE] =
          question.questionCode;
      value[CourseDBTableColumn.COL_TESTRESULTDETAILS_ISQUESTIONSKIPPED] =
          question.isSkip.toString();
      int isAnsCorrect =
          question.userSelectedOption == question.answerText ? 1 : 0;
      value[CourseDBTableColumn.COL_TESTRESULTDETAILS_ISANSWEREDCORRECT] =
          isAnsCorrect.toString();
      if (question.userSelectedOption != null &&
          question.userSelectedOption != 'null') {
        value[CourseDBTableColumn.COL_TESTRESULTDETAILS_ATTEMPTEDANSWER] =
            question.userSelectedOption;
      }
      value[CourseDBTableColumn.COL_TESTRESULTDETAILS_QUESTIONMARKS] =
          question.rightAns;
      value[CourseDBTableColumn.COL_TESTRESULTDETAILS_QUESTIONMARKSOBTAINED] =
          isAnsCorrect == 1 ? question.rightAns : "0";
      value[CourseDBTableColumn.COL_TESTRESULTDETAILS_QUESTIONDURATION] =
          question.questionDuration;
      value[CourseDBTableColumn.COL_TESTRESULTDETAILS_ANSORDERSEQ] =
          question.userAnswerOptionOrder;
      value[CourseDBTableColumn.COL_TESTRESULTDETAILS_ATTEMPTEDTESTDATE] =
          testVo.testAttemptDate;
      value[CourseDBTableColumn.COL_IS_SYNC] = 0;

      if (testVo.testTypeCode == AppConstants.CONTENT_TYPECODE_EOM) {
        value['EOMTestResultDetailsId'] = testResultId;
        value['EOMTestScoreIndividualDetailsId'] = individualId;

        //insertDB
        await db.insertWithConfig(
          CourseDBTableColumn.TABLE_EOMTESTRESULTDETAILS,
          value,
        );
      } else if (testVo.testTypeCode == AppConstants.CONTENT_TYPECODE_EOL) {
        value['EOLObjTestResultDetailsId'] = testResultId;
        value['EOLObjTestScoreIndividualDetailsId'] = individualId;

        //insertDB
        await db.insertWithConfig(
          CourseDBTableColumn.TABLE_EOLTESTRESULTDETAILS,
          value,
        );
      } else if (testVo.testTypeCode ==
              AppConstants.CONTENT_TYPECODE_EOCCLASS ||
          testVo.testTypeCode == AppConstants.CONTENT_TYPECODE_EOCHOME) {
        value['EOCObjTestResultDetailsId'] = testResultId;
        value['EOCObjTestScoreIndividualDetailsId'] = individualId;

        //insertDB
        await db.insertWithConfig(
          CourseDBTableColumn.TABLE_EOCTESTRESULTDETAILS,
          value,
        );
      }
    }
  }

  static Future<void> updateBestScore({
    required TestModel testModel,
    required String individualId,
  }) async {
    CourseDBManager db = await CourseDBManager.getInstance();
    List<String> strData = await isExistTestSummaryResults(
        testModel.productContentCode ?? '',
        testModel.studentUserCode ?? '',
        testModel.batchCode ?? '',
        testModel.centerCode ?? '');

    AppLogs.debug(tag: "linn.update.best.score", message: strData);

    if (strData[0].isNotEmpty &&
        strData[1].isNotEmpty &&
        strData[2].isNotEmpty) {
      AppLogs.debug(tag: "linn.attempt.all.not.null", message: strData);

      int attemptCount = int.parse(strData[0].toString()) + 1;

      AppLogs.debug(
          tag: "linn.attempt.all.not.null.count", message: attemptCount);

      double bestScore = double.parse(strData[1].isEmpty ? "0.0" : strData[1]);
      if ((testModel.obtainedMarks ?? 0) > bestScore) {
        bestScore = testModel.obtainedMarks ?? 0;
      } else {
        bestScore = double.parse(strData[1].isEmpty ? "0.0" : strData[1]);
      }
      if (strData[2].isNotEmpty) {
        testModel.obtainedMarks =
            double.parse(strData[2].isEmpty ? "0.0" : strData[2]);
      }
      // update db
      await updateTestSummaryResult(
          testModel: testModel,
          attemptCount: attemptCount.toString(),
          testIndividualId: individualId,
          bestScore: bestScore.toString());
    } else {
      // insert db
      AppLogs.debug(tag: "linn.attempt.some.empty", message: strData);
      await db.insertWithConfig(
        CourseDBTableColumn.tableTestScoreSummaryDetails,
        testModel.toTestScoreSummaryDetailsJsonForFirstTime(individualId),
      );
    }
  }

  static Future<String> getTimeTableIdForTest(
      {required String productContentCode}) async {
    CourseDBManager db = await CourseDBManager.getInstance();
    try {
      String query =
          "select distinct t.TimeTableId from TimeTable t inner join ContentStructure c on c.LessonPlanCode = t.LessonPlanCode inner join Test te on te.TestCode= c.TestCode  where c.ProductContentCode = '$productContentCode'";
      final sqlDB = await db.database;
      List<Map<String, dynamic>> result = await sqlDB.rawQuery(query);
      if (result.isNotEmpty) {
        String id = result[0]['TimeTableId'];
        return id;
      } else {
        return '';
      }
    } catch (e) {
      return '';
    }
  }

  static Future<void> updateTestSummaryResult({
    required TestModel testModel,
    required String attemptCount,
    required String testIndividualId,
    required String bestScore,
  }) async {
    try {
      String whereQuery =
          "ProductContentCode = '${testModel.productContentCode}' "
          "and StudentUserCode = '${testModel.studentUserCode}' "
          "and BatchCode = '${testModel.batchCode}' "
          "and CenterCode = '${testModel.centerCode}'";

      final sqlDB = await CourseDBManager.getInstance();
      final db = await sqlDB.database;
      await db.update(
          'TestScoreSummaryDetails',
          testModel.toUpdateTestScoreSummaryDetailsJson(
              testIndividualId, attemptCount, bestScore),
          where: whereQuery);
    } catch (e) {
      rethrow;
    }
  }

  static Future<void> updateSolutionViewCount(
      {required String userCode,
      required String productContentCode,
      required String testCategory}) async {
    try {
      int totalView = 0;
      String query = '';
      if (testCategory == "Objective") {
        query =
            "select IsSolutionViewed from TestScoreSummaryDetails where ProductContentCode = '$productContentCode' and StudentUserCode =  '$userCode'";
      } else {
        query =
            "select CorrectionDate from SubjectiveTestScoreSummaryDetails where TestCode = '$productContentCode' and StudentUserCode =  '$userCode'";
      }
      final sqlDB = await CourseDBManager.getInstance();
      final db = await sqlDB.database;
      List<Map<String, dynamic>> result = await db.rawQuery(query);

      if (result.isNotEmpty) {
        if (testCategory == "Objective") {
          totalView = int.tryParse(result[0]['IsSolutionViewed']) ?? 0;
        } else {
          totalView = 0;
        }
        int nextCount = totalView++;

        if (testCategory == "Objective") {
          await db.update(
              'TestScoreSummaryDetails', {'IsSolutionViewed': nextCount},
              where:
                  "ProductContentCode = '$productContentCode' and StudentUserCode = '$userCode'");
        } else {
          await db.update(
              'TestScoreSummaryDetails', {'IsSolutionViewed': nextCount},
              where:
                  "TestCode = '$productContentCode' and StudentUserCode = '$userCode'");
        }
      }
    } catch (e) {
      rethrow;
    }
  }

  static Future<void> updateRating(
      {required String userCode,
      required String productCode,
      required String productContentCode,
      required String rating}) async {
    try {
      // todo : rating setup when video feature is done
      // updateRatingInStudentContentActivitySummaryDetails ( Android )
    } catch (e) {
      rethrow;
    }
  }

  static Future<void> updateSyncStatus(
      {required String tableName,
      required String columnName,
      required String columnValue,
      required String columnIsSync}) async {
    try {
      // todo : update sync setup when video feature is done
      // updateSyncStatus ( Android )
    } catch (e) {
      rethrow;
    }
  }

  static Future<List<String>> isExistTestSummaryResults(
      String productContentCode,
      String userCode,
      String batchCode,
      String centerCode) async {
    List<String> strData = ['', '', ''];
    CourseDBManager db = await CourseDBManager.getInstance();
    try {
      String query = '''
      SELECT 
      TestAttemptedCount AS attemptCount, 
      TestBestScoreObtained AS bestScore, 
      TotalMarksObtained AS totalMark
      FROM TestScoreSummaryDetails 
      WHERE ProductContentCode = ? AND StudentUserCode = ? AND CenterCode = ? AND BatchCode = ?
    ''';

      final sqlDB = await db.database;
      List<Map<String, dynamic>> result = await sqlDB.rawQuery(
          query, [productContentCode, userCode, centerCode, batchCode]);

      if (result.isNotEmpty) {
        Map<String, dynamic> row = result.first;

        AppLogs.debug(tag: "linn.update.best.score.notnull", message: row);

        strData[0] = row['attemptCount']?.toString() ?? '';
        strData[1] = row['bestScore']?.toString() ?? '';
        strData[2] = row['totalMark']?.toString() ?? '';
      }
    } catch (e) {}

    return strData;
  }

  static Future<List<String>> getContentType(
      {required String moduleCode}) async {
    //SELECT DISTINCT ContentTypeCode FROM ContentStructure WHERE ModuleCode = 'MOD17153556' ;
    try {
      CourseDBManager db = await CourseDBManager.getInstance();
      String query = '''
      SELECT DISTINCT ContentTypeCode FROM ContentStructure WHERE ModuleCode = ?
    ''';

      final sqlDB = await db.database;
      List<Map<String, dynamic>> result =
          await sqlDB.rawQuery(query, [moduleCode]);
      AppLogs.debug(tag: "ky.module.content.type.db", message: result);

      if (result.isNotEmpty) {
        List<String> ans = [];
        for (var element in result) {
          ans.add(element["ContentTypeCode"]);
        }
        AppLogs.debug(tag: "ky.module.content.type.db.k", message: ans);
        return ans;
      }
      return [];
    } catch (e) {
      return [];
    }
  }

  static Future<List<ProductContentDetailModel>> getContentsList({
    required String moduleCode,
    required String contentTypeCode,
    required String userCode,
  }) async {
    //SELECT DISTINCT ContentTypeCode FROM ContentStructure WHERE ModuleCode = 'MOD17153556' ;
    try {
      CourseDBManager db = await CourseDBManager.getInstance();
      String query = '''
     SELECT distinct 
     c.*, 
     s.ContentAccessCount,
     s.Rating,
     s.VNotesData,
     t.TestStatus,
     t.SolutionStatus, 
     te.PaperTotalMarks,
     t.TestAttemptedCount, 
     te.IsTextSolution, 
     te.IsAVSolution ,
     te.TestUpdateStatus, 
     m.ModuleDisplayName  
     FROM ContentStructure c  
     inner join Module m 
     on c.ModuleCode = m.ModuleCode  
     left outer join ( select ProductContentCode, sum(ContentAccessCount) 'ContentAccessCount', Rating, VNotesData from StudentContentActivitySummaryDetails where StudentuserCode = '$userCode' group by ProductContentCode) s 
     on c.ProductContentCode = s.ProductContentCode 
     left outer join (select  ProductContentCode,TestStatus, SolutionStatus, sum(TestAttemptedCount)  'TestAttemptedCount'  from TestScoreSummaryDetails  where  StudentuserCode = '$userCode' group by ProductContentCode  ) t 
     on c.ProductContentCode =  t.ProductContentCode  
     left outer join Test te 
     on te.TestCode = c.TestCode   
     WHERE c.ModuleCode='$moduleCode' 
     and c.ContentTypeCode='$contentTypeCode' and c.IsDeleted ='0'
    ''';

      final contentList = await db.rawQueryAllRows(query);
      if (contentList != null) {
        return List<ProductContentDetailModel>.from(
            contentList.map((x) => ProductContentDetailModel.fromMap(x)));
      }
      return [];
    } catch (e) {
      return [];
    }
  }

  static String getUniqueID(String userCode, String option) {
    return "$option-$userCode-${DateTime.now().millisecondsSinceEpoch}";
  }

  static String getUniqueQuestionIDs(
    String userCode,
    String option,
    String questionCode,
  ) {
    return "$questionCode-$option-$userCode-${DateTime.now().millisecondsSinceEpoch}";
  }

  static Future<TestModel> getQuestionsWithSolution({
    required String firstIndividualId,
    required String lastIndividualId,
    required String questionPaperCode,
    required String testTypeCode,
  }) async {
    String firstAttemptQuery = '';
    String lastAttemptQuery = '';

    if (testTypeCode == AppConstants.CONTENT_TYPECODE_EOM) {
      firstAttemptQuery = "select distinct "
          "Q.QuestionCode,"
          "Q.QuestionText,"
          "Q.QuestionType,"
          "Q.Option1,"
          "Q.Option2,"
          "Q.Option3,"
          "Q.Option4,"
          "Q.Option5,"
          "Q.Option6,"
          "Q.RightAns,"
          "Q.WrongAns,"
          "Q.SkipMarks,"
          "Q.ParagraphText,"
          "Q.IsTextualExpl,"
          "Q.IsAVExpl,"
          "Q.AnswerText,"
          "Q.Explanation,"
          "Q.ProductContentCodeAV,"
          "Q.ProductContentCodeTAT,"
          "Q.StartTime,"
          "Q.EndTime,"
          "Q.Instructions,"
          "Q.MatchA,"
          "Q.MatchB,"
          "Q.MatchC,"
          "T.* from  Question Q "
          "Left Outer join EOMTestResultDetails T "
          "on Q.QuestionCode = T.QuestionCode and T.EOMTestScoreIndividualDetailsId = '$firstIndividualId'  "
          "where Q.QuestionCode in ('$questionPaperCode')";

      lastAttemptQuery = "select distinct "
          "Q.QuestionCode,"
          "Q.QuestionText,"
          "Q.QuestionType,"
          "Q.Option1,"
          "Q.Option2,"
          "Q.Option3,"
          "Q.Option4,"
          "Q.Option5,"
          "Q.Option6,"
          "Q.RightAns,"
          "Q.WrongAns,"
          "Q.SkipMarks,"
          "Q.ParagraphText,"
          "Q.IsTextualExpl,"
          "Q.IsAVExpl,"
          "Q.AnswerText,"
          "Q.Explanation,"
          "Q.ProductContentCodeAV,"
          "Q.ProductContentCodeTAT,"
          "Q.StartTime,"
          "Q.EndTime,"
          "Q.Instructions,"
          "Q.MatchA,"
          "Q.MatchB,"
          "Q.MatchC, "
          "T.* from  Question Q "
          "Left Outer join EOMTestResultDetails T "
          "on Q.QuestionCode = T.QuestionCode and T.EOMTestScoreIndividualDetailsId = '$lastIndividualId'  "
          "where Q.QuestionCode in ('$questionPaperCode')";
    } else if (testTypeCode == AppConstants.CONTENT_TYPECODE_EOL) {
      firstAttemptQuery =
          "select distinct Q.QuestionCode,Q.QuestionText,Q.QuestionType,Q.Option1,Q.Option2,Q.Option3,Q.Option4,Q.Option5,Q.Option6,Q.RightAns,Q.WrongAns,Q.SkipMarks,Q.ParagraphText,Q.IsTextualExpl,Q.IsAVExpl,Q.AnswerText,Q.Explanation,Q.ProductContentCodeAV,Q.ProductContentCodeTAT,Q.StartTime,Q.EndTime,Q.Instructions,Q.MatchA,Q.MatchB,Q.MatchC, T.* from  Question Q Left Outer join EOMTestResultDetails T on Q.QuestionCode = T.QuestionCode and T.EOMTestScoreIndividualDetailsId = 'ACT-TEST-I-ID-7B832015-77FF-42A5-BD5A-2BC8F6D8CF0A-1716209109878'  where Q.QuestionCode in ('QS0220119','QS0220118','QS0220117','QS0220116','QS0220115')";
      lastAttemptQuery =
          "select distinct Q.QuestionCode,Q.QuestionText,Q.QuestionType,Q.Option1,Q.Option2,Q.Option3,Q.Option4,Q.Option5,Q.Option6,Q.RightAns,Q.WrongAns,Q.SkipMarks,Q.ParagraphText,Q.IsTextualExpl,Q.IsAVExpl,Q.AnswerText,Q.Explanation,Q.ProductContentCodeAV,Q.ProductContentCodeTAT,Q.StartTime,Q.EndTime,Q.Instructions,Q.MatchA,Q.MatchB,Q.MatchC, T.* from  Question Q Left Outer join EOMTestResultDetails T on Q.QuestionCode = T.QuestionCode and T.EOMTestScoreIndividualDetailsId = 'ACT-TEST-I-ID-7B832015-77FF-42A5-BD5A-2BC8F6D8CF0A-1716209109878'  where Q.QuestionCode in ('QS0220119','QS0220118','QS0220117','QS0220116','QS0220115')";
    } else if (testTypeCode == AppConstants.CONTENT_TYPECODE_EOCCLASS ||
        testTypeCode == AppConstants.CONTENT_TYPECODE_EOCHOME) {
      firstAttemptQuery =
          "select distinct Q.QuestionCode,Q.QuestionText,Q.QuestionType,Q.Option1,Q.Option2,Q.Option3,Q.Option4,Q.Option5,Q.Option6,Q.RightAns,Q.WrongAns,Q.SkipMarks,Q.ParagraphText,Q.IsTextualExpl,Q.IsAVExpl,Q.AnswerText,Q.Explanation,Q.ProductContentCodeAV,Q.ProductContentCodeTAT,Q.StartTime,Q.EndTime,Q.Instructions,Q.MatchA,Q.MatchB,Q.MatchC, T.* from  Question Q Left Outer join EOMTestResultDetails T on Q.QuestionCode = T.QuestionCode and T.EOMTestScoreIndividualDetailsId = 'ACT-TEST-I-ID-7B832015-77FF-42A5-BD5A-2BC8F6D8CF0A-1716209109878'  where Q.QuestionCode in ('QS0220119','QS0220118','QS0220117','QS0220116','QS0220115')";
      lastAttemptQuery =
          "select distinct Q.QuestionCode,Q.QuestionText,Q.QuestionType,Q.Option1,Q.Option2,Q.Option3,Q.Option4,Q.Option5,Q.Option6,Q.RightAns,Q.WrongAns,Q.SkipMarks,Q.ParagraphText,Q.IsTextualExpl,Q.IsAVExpl,Q.AnswerText,Q.Explanation,Q.ProductContentCodeAV,Q.ProductContentCodeTAT,Q.StartTime,Q.EndTime,Q.Instructions,Q.MatchA,Q.MatchB,Q.MatchC, T.* from  Question Q Left Outer join EOMTestResultDetails T on Q.QuestionCode = T.QuestionCode and T.EOMTestScoreIndividualDetailsId = 'ACT-TEST-I-ID-7B832015-77FF-42A5-BD5A-2BC8F6D8CF0A-1716209109878'  where Q.QuestionCode in ('QS0220119','QS0220118','QS0220117','QS0220116','QS0220115')";
    }

    List<QuestionModel> firstAttempts =
        await getQuestionAttempts(query: firstAttemptQuery);
    List<QuestionModel> lastAttempts =
        await getQuestionAttempts(query: lastAttemptQuery);

    List<QuestionModel> questions =
        await getQuestions(questionCode: questionPaperCode) ?? [];
    TestModel testModel = TestModel();
    testModel.questionList = questions;
    testModel.questionFirstAttemptList = firstAttempts;
    testModel.questionLastAttemptList = lastAttempts;

    return testModel;
  }

  static Future<List<QuestionModel>> getQuestionsFirstAttempts({
    required String firstIndividualId,
    required String questionPaperCode,
    required String testTypeCode,
  }) async {
    AppLogs.debug(tag: "k.first", message: firstIndividualId);
    AppLogs.debug(tag: "k.paper", message: questionPaperCode);
    AppLogs.debug(tag: "k.test", message: testTypeCode);

    // first
    // ACT-TEST-I-ID-7B832015-77FF-42A5-BD5A-2BC8F6D8CF0A-1716557321124
    // ACT-TEST-I-ID-7B832015-77FF-42A5-BD5A-2BC8F6D8CF0A-1716557321124
    // 'QS0220540','QS0220541','QS0220543','QS0220544','QS0220542'
    // 02

    // ACT-TEST-I-ID-7B832015-77FF-42A5-BD5A-2BC8F6D8CF0A-1716556697290
    // 'QS0220540','QS0220541','QS0220543','QS0220544','QS0220542’
    // 02

    try {
      String query = '';
      if (testTypeCode == AppConstants.CONTENT_TYPECODE_EOM) {
        //select distinct Q.QuestionCode,Q.QuestionText,Q.QuestionType,Q.Option1,Q.Option2,Q.Option3,Q.Option4,Q.Option5,Q.Option6,Q.RightAns,Q.WrongAns,Q.SkipMarks,Q.ParagraphText,Q.IsTextualExpl,Q.IsAVExpl,Q.AnswerText,Q.Explanation,Q.ProductContentCodeAV,Q.ProductContentCodeTAT,Q.StartTime,Q.EndTime,Q.Instructions,Q.MatchA,Q.MatchB,Q.MatchC, T.* from  Question Q Left Outer join EOMTestResultDetails T on Q.QuestionCode = T.QuestionCode and T.EOMTestScoreIndividualDetailsId = 'ACT-TEST-I-ID-7B832015-77FF-42A5-BD5A-2BC8F6D8CF0A-1716556697290'  where Q.QuestionCode in ('QS0220540','QS0220541','QS0220543','QS0220544','QS0220542')
        //select distinct Q.QuestionCode,Q.QuestionText,Q.QuestionType,Q.Option1,Q.Option2,Q.Option3,Q.Option4,Q.Option5,Q.Option6,Q.RightAns,Q.WrongAns,Q.SkipMarks,Q.ParagraphText,Q.IsTextualExpl,Q.IsAVExpl,Q.AnswerText,Q.Explanation,Q.ProductContentCodeAV,Q.ProductContentCodeTAT,Q.StartTime,Q.EndTime,Q.Instructions,Q.MatchA,Q.MatchB,Q.MatchC, T.* from  Question Q Left Outer join EOMTestResultDetails T on Q.QuestionCode = T.QuestionCode and T.EOMTestScoreIndividualDetailsId = 'ACT-TEST-I-ID-7B832015-77FF-42A5-BD5A-2BC8F6D8CF0A-1716556697290'  where Q.QuestionCode in ('QS0220540','QS0220541','QS0220543','QS0220544','QS0220542')

        query = """
        select distinct
            Q.QuestionCode,
            Q.QuestionText,
            Q.QuestionType,
            Q.Option1,
            Q.Option2,
            Q.Option3,
            Q.Option4,
            Q.Option5,
            Q.Option6,
            Q.RightAns,
            Q.WrongAns,
            Q.SkipMarks,
            Q.ParagraphText,
            Q.IsTextualExpl,
            Q.IsAVExpl,
            Q.AnswerText,
            Q.Explanation,
            Q.ProductContentCodeAV,
            Q.ProductContentCodeTAT,
            Q.StartTime,
            Q.EndTime,
            Q.Instructions,
            Q.MatchA,
            Q.MatchB,
            Q.MatchC,
            T.* 
            from  Question as Q 
            Left Outer join EOMTestResultDetails as T 
            on Q.QuestionCode = T.QuestionCode and T.EOMTestScoreIndividualDetailsId = '$firstIndividualId'  
            where Q.QuestionCode in ($questionPaperCode)
        """;

        query = """
        select distinct
            Q.*,
            T.* 
            from  Question as Q 
            Left Outer join EOMTestResultDetails as T 
            on Q.QuestionCode = T.QuestionCode and T.EOMTestScoreIndividualDetailsId = '$firstIndividualId'  
            where Q.QuestionCode in ($questionPaperCode)
        """;
      } else if (testTypeCode == AppConstants.CONTENT_TYPECODE_EOL) {
        query =
            "select distinct Q.QuestionCode,Q.QuestionText,Q.QuestionType,Q.Option1,Q.Option2,Q.Option3,Q.Option4,Q.Option5,Q.Option6,Q.RightAns,Q.WrongAns,Q.SkipMarks,Q.ParagraphText,Q.IsTextualExpl,Q.IsAVExpl,Q.AnswerText,Q.Explanation,Q.ProductContentCodeAV,Q.ProductContentCodeTAT,Q.StartTime,Q.EndTime,Q.Instructions,Q.MatchA,Q.MatchB,Q.MatchC, T.* "
            "from  Question Q Left Outer join EOMTestResultDetails T on Q.QuestionCode = T.QuestionCode and T.EOMTestScoreIndividualDetailsId = '$firstIndividualId'  where Q.QuestionCode in ('$questionPaperCode')";
      } else if (testTypeCode == AppConstants.CONTENT_TYPECODE_EOCCLASS ||
          testTypeCode == AppConstants.CONTENT_TYPECODE_EOCHOME) {
        query =
            "select distinct Q.QuestionCode,Q.QuestionText,Q.QuestionType,Q.Option1,Q.Option2,Q.Option3,Q.Option4,Q.Option5,Q.Option6,Q.RightAns,Q.WrongAns,Q.SkipMarks,Q.ParagraphText,Q.IsTextualExpl,Q.IsAVExpl,Q.AnswerText,Q.Explanation,Q.ProductContentCodeAV,Q.ProductContentCodeTAT,Q.StartTime,Q.EndTime,Q.Instructions,Q.MatchA,Q.MatchB,Q.MatchC, T.* "
            "from  Question Q Left Outer join EOMTestResultDetails T on Q.QuestionCode = T.QuestionCode and T.EOMTestScoreIndividualDetailsId = '$firstIndividualId'  where Q.QuestionCode in ('$questionPaperCode')";
      }
      AppLogs.debug(tag: " abc.firstAttempt.dd.1", message: query);
      List<QuestionModel> firstAttempts =
          await getQuestionAttempts(query: query);
      AppLogs.debug(
          tag: " abc.firstAttempt.dd.6", message: firstAttempts.length);
      return firstAttempts;
    } catch (e) {
      AppLogs.debug(tag: " abc.firstAttempt.dd.7", message: e);
      return [];
    }
  }

  static Future<List<QuestionModel>> getQuestionAttempts(
      {required String query}) async {
    try {
      CourseDBManager db = await CourseDBManager.getInstance();
      var content = await db.rawQueryAllRows(query);
      AppLogs.debug(tag: " abc.firstAttempt.dd.2", message: content);
      if (content != null) {
        final list = List<QuestionModel>.from(
            content.map((x) => QuestionModel.fromDbJson(x)));
        AppLogs.debug(tag: " abc.firstAttempt.dd.3", message: list.length);
        return list;
      } else {
        AppLogs.debug(tag: " abc.firstAttempt.dd.4", message: content);
        return [];
      }
    } catch (e) {
      AppLogs.debug(tag: " abc.firstAttempt.dd.5", message: e);
      return [];
    }
  }

  static Future<List<QuestionModel>> getQuestionsLastAttempts({
    required String lastIndividualId,
    required String questionPaperCode,
    required String testTypeCode,
  }) async {
    // ACT-TEST-I-ID-7B832015-77FF-42A5-BD5A-2BC8F6D8CF0A-1716556697290
    // 'QS0220540','QS0220541','QS0220543','QS0220544','QS0220542’
    // 02

    try {
      String query = '';

      if (testTypeCode == AppConstants.CONTENT_TYPECODE_EOM) {
        query = """
        select distinct
            Q.QuestionCode,
            Q.QuestionText,
            Q.QuestionType,
            Q.Option1,
            Q.Option2,
            Q.Option3,
            Q.Option4,
            Q.Option5,
            Q.Option6,
            Q.RightAns,
            Q.WrongAns,
            Q.SkipMarks,
            Q.ParagraphText,
            Q.IsTextualExpl,
            Q.IsAVExpl,
            Q.AnswerText,
            Q.Explanation,
            Q.ProductContentCodeAV,
            Q.ProductContentCodeTAT,
            Q.StartTime,
            Q.EndTime,
            Q.Instructions,
            Q.MatchA,
            Q.MatchB,
            Q.MatchC,
            T.* 
            from  Question as Q 
            Left Outer join EOMTestResultDetails as T 
            on Q.QuestionCode = T.QuestionCode and T.EOMTestScoreIndividualDetailsId = '$lastIndividualId'  
            where Q.QuestionCode in ($questionPaperCode)
        """;
      } else if (testTypeCode == AppConstants.CONTENT_TYPECODE_EOL) {
        query =
            "select distinct Q.QuestionCode,Q.QuestionText,Q.QuestionType,Q.Option1,Q.Option2,Q.Option3,Q.Option4,Q.Option5,Q.Option6,Q.RightAns,Q.WrongAns,Q.SkipMarks,Q.ParagraphText,Q.IsTextualExpl,Q.IsAVExpl,Q.AnswerText,Q.Explanation,Q.ProductContentCodeAV,Q.ProductContentCodeTAT,Q.StartTime,Q.EndTime,Q.Instructions,Q.MatchA,Q.MatchB,Q.MatchC, T.* from  Question Q Left Outer join EOMTestResultDetails T on Q.QuestionCode = T.QuestionCode and T.EOMTestScoreIndividualDetailsId = 'ACT-TEST-I-ID-7B832015-77FF-42A5-BD5A-2BC8F6D8CF0A-1716209109878'  where Q.QuestionCode in ('QS0220119','QS0220118','QS0220117','QS0220116','QS0220115')";
      } else if (testTypeCode == AppConstants.CONTENT_TYPECODE_EOCCLASS ||
          testTypeCode == AppConstants.CONTENT_TYPECODE_EOCHOME) {
        query =
            "select distinct Q.QuestionCode,Q.QuestionText,Q.QuestionType,Q.Option1,Q.Option2,Q.Option3,Q.Option4,Q.Option5,Q.Option6,Q.RightAns,Q.WrongAns,Q.SkipMarks,Q.ParagraphText,Q.IsTextualExpl,Q.IsAVExpl,Q.AnswerText,Q.Explanation,Q.ProductContentCodeAV,Q.ProductContentCodeTAT,Q.StartTime,Q.EndTime,Q.Instructions,Q.MatchA,Q.MatchB,Q.MatchC, T.* from  Question Q Left Outer join EOMTestResultDetails T on Q.QuestionCode = T.QuestionCode and T.EOMTestScoreIndividualDetailsId = 'ACT-TEST-I-ID-7B832015-77FF-42A5-BD5A-2BC8F6D8CF0A-1716209109878'  where Q.QuestionCode in ('QS0220119','QS0220118','QS0220117','QS0220116','QS0220115')";
      }
      AppLogs.debug(tag: " abc.lastAttempt.query = ", message: query);
      List<QuestionModel> lastAttempts =
          await getQuestionAttempts(query: query);
      AppLogs.debug(tag: " abc.lastAttempt.list = ", message: lastAttempts);
      return lastAttempts;
    } catch (e) {
      AppLogs.debug(tag: " abc.lastAttempt.e", message: e);
      return [];
    }
  }

  static Future<String> getSubjectiveTest({required String testCode}) async {
    try {
      CourseDBManager db = await CourseDBManager.getInstance();
      String query = '''
      SELECT SubjectiveTestHtml
      FROM Test
      WHERE TestCode = '$testCode'
      AND IsDeleted = '0'
    ''';

      final sqlDB = await db.database;
      List<Map<String, dynamic>> result = await sqlDB.rawQuery(query);

      AppLogs.debug(tag: "sym.test.result", message: result);

      if (result.isNotEmpty) {
        AppLogs.debug(tag: "sym.test.notEmpty", message: result);
        final web = result.first;
        final ans = web['SubjectiveTestHtml']?.toString() ?? "";
        return ans;
      } else {
        AppLogs.debug(tag: "sym.test.empty", message: result);
        return '';
      }
    } catch (e) {
      AppLogs.debug(tag: "sym.test.error", message: e);
      return '';
    }
  }
}

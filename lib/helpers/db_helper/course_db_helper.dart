import 'dart:async';

import 'package:path/path.dart';
import 'package:robomate/helpers/app_common.dart';
import 'package:robomate/klt/util/constants.dart';
import 'package:mtcomman/models/chapter_activation_model.dart';
import 'package:mtcomman/models/chapter_module_model.dart';
import 'package:mtcomman/models/gamification_model.dart';
import 'package:mtcomman/models/graph_chapter_model.dart';
import 'package:mtcomman/models/lecture_model.dart';
import 'package:mtcomman/models/lms_model.dart';
import 'package:mtcomman/models/product_content_details_model.dart';
import 'package:mtcomman/models/question_model.dart';
import 'package:mtcomman/models/revision_model.dart';
import 'package:mtcomman/models/sub_topic_model.dart';
import 'package:mtcomman/models/subject_test_summary_model.dart';
import 'package:mtcomman/models/test_model.dart';
import 'package:mtcomman/models/user_activity_test_details_model.dart';
import 'package:robomate/utils/roboassess_db_table_column.dart';
import 'package:mtcomman/utils/session_manager.dart';
import 'package:robomate/utils/utils.dart';
import 'package:sprintf/sprintf.dart';
import 'package:sqflite/sqflite.dart';
import '../../klt/features/upload/model/subjective_test_delete_summary_model.dart';
import 'package:mtcomman/models/VNoteModel.dart';
import 'package:mtcomman/models/activity_child_model.dart';
import 'package:mtcomman/models/attandance_summary_model.dart';
import 'package:mtcomman/models/chapter_model.dart';
import 'package:mtcomman/models/lesson_plan_model.dart';
import 'package:mtcomman/models/questiom_image_model.dart';
import 'package:mtcomman/models/question_model.dart';
import 'package:mtcomman/models/subject_list_model.dart';
import 'package:mtcomman/models/subjective_answer_sheet_model.dart';
import 'package:mtcomman/models/topic_model.dart';
import 'package:mtcomman/models/user_activity_content_details_model.dart';
import 'package:mtcomman/models/user_activity_lecture_details_model.dart';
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

  static Future<bool?> isContentStructureAvailable(String productCode) async {
    String whereClause = "${CourseDBTableColumn.columnProductSubjectCode} !=''";

    return await _isRecordExists(
      CourseDBTableColumn.tableContentStructure,
      columnName: CourseDBTableColumn.columnProductSubjectCode,
      where: whereClause,
    );
  }

  // todo : the old code doesn't contain percentage
  static Future<double> getPercentageCovered(
      {String? subjectCode, String? userCode}) async {
    double percentCount = 0;
    CourseDBManager db = await CourseDBManager.getInstance();
    try {
      String query =
          "select  SUM(CASE WHEN c.ContentTypeCode = '01'  or c.ContentTypeCode = '09'   or c.ContentTypeCode = '10'   or c.ContentTypeCode = '11' THEN 1 else 0 end) 'AV Lecture',  SUM( CASE WHEN c.ContentTypeCode = '02'  or c.ContentTypeCode = '04' or c.ContentTypeCode = '05'  or c.ContentTypeCode = '06' or c.ContentTypeCode = '12' THEN 1 else 0 end) 'EOM',  count(s.ProductContentCode) , count(t.ProductContentCode) from ContentStructure  c   left outer join StudentContentActivitySummaryDetails s on c.ProductContentCode = s.ProductContentCode and s.studentusercode = '$userCode' left outer join TestScoreSummaryDetails t on c.ProductContentCode =  t.ProductContentCode  and t.TestTotalMarks is not null  and t.studentusercode = '${userCode ?? ""}' where c.SubjectCode ='${subjectCode ?? ""}' and c.ContentTypeCode in('01','02','04','05','06','09','10','11','12') ";

      final contentList = await db.rawQueryRow(query);
      if (contentList?.isNotEmpty == true) {
        var content = contentList?.first;
        int? avCount = content?["AV Lecture"];
        int? testCount = content?["EOM"];
        int? avViwedCount = content?["count(s.ProductContentCode)"];
        int? textViewCount = content?["count(t.ProductContentCode)"];
        double totalContents =
            (avCount?.toDouble() ?? 0 + (testCount?.toDouble() ?? 0)) ?? 0;
        double viewedCount =
            (avViwedCount?.toDouble() ?? 0) + (textViewCount?.toDouble() ?? 0);
        percentCount = (viewedCount / totalContents) * 100;
      }
    } catch (e) {
      AppLogger.log(e.toString());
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
    final contentList = await db.rawQueryAllRows(query);
    List<ChapterModel> chaptersWithoutPercentage = [];
    if (contentList != null) {
      for (var content in contentList) {
        ChapterModel chapter = ChapterModel.fromJson(content);
        chapter.chapterModuleList = await getChapterModuleList(
            chapter.chapterCode ?? "", "", "", "chapter", userCode);
        chaptersWithoutPercentage.add(chapter);
      }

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
          AppLogger.debug(tag: "ky.per", message: jsonContainingForPercentage);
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
      AppLogger.log("getChapterModuleList query :  ${query}");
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

    AppLogger.log("getTopicList query : ${query}");

    List<TopicModel> topicList = [];
    final contentList = await db.rawQueryAllRows(query);
    if (contentList != null) {
      for (var topic in contentList) {
        TopicModel topics = TopicModel.fromJson(topic);

        topics.module = await getChapterModuleList(
            chapterCode, topics.topicCode ?? "", "", "topic", userCode);
        topics.subTopic = await getSubTopicList(
            topicCode: topics.topicCode ?? "",
            chapterCode: chapterCode,
            subjectCode: subjectCode,
            userCode: userCode);

        topicList.add(topics);
      }
    }
    return topicList;
  }

  static Future<List<SubTopicModel>> getSubTopicList(
      {required String topicCode,
      required String chapterCode,
      required String subjectCode,
      required String userCode}) async {
    CourseDBManager db = await CourseDBManager.getInstance();

    String query = "SELECT distinct c.SubTopicCode, "
        "c.SubTopicDisplayName  from ${CourseDBTableColumn.tableSubTopic} c "
        " inner join "
        "ContentStructure cs on cs.SubTopicCode = c.SubTopicCode WHERE (cs.SubTopicCode != null or cs.SubTopicCode !='') "
        "and "
        "cs.SubjectCode='$subjectCode'"
        " and"
        " cs.ChapterCode='$chapterCode'"
        " and cs.TopicCode='$topicCode'"
        " and c.IsDeleted ='0'"
        " order by"
        " c.SubTopicSequenceNo ;";

    AppLogger.log("getSubTopicList query : ${query}");
    final topicList = await db.rawQueryAllRows(query);
    List<SubTopicModel> subTopicList = [];
    if (topicList != null) {
      for (var topic in topicList) {
        SubTopicModel subTopic = SubTopicModel();

        subTopic.subTopicCode = topic["SubTopicCode"];
        subTopic.subTopicDisplayName = topic["SubTopicDisplayName"];

        subTopic.module = await getChapterModuleList(chapterCode, topicCode,
            subTopic.subTopicCode ?? "", "subtopic", userCode);

        subTopicList.add(subTopic);
      }
    }
    return subTopicList;
  }

  static Future<List<ProductContentDetailModel>> getContentList(
      String modelCode, String contentTypeCode, String userCode) async {
    CourseDBManager db = await CourseDBManager.getInstance();
    String query =
        " SELECT distinct c.*, s.ContentAccessCount,s.Rating,s.VNotesData, t.TestStatus,t.SolutionStatus, te.PaperTotalMarks,t.TestAttemptedCount, te.IsTextSolution, te.IsAVSolution ,te.TestUpdateStatus, m.ModuleDisplayName  FROM ContentStructure c  inner join Module m on c.ModuleCode = m.ModuleCode  left outer join ( select ProductContentCode, sum(ContentAccessCount) 'ContentAccessCount', Rating, VNotesData from StudentContentActivitySummaryDetails where StudentuserCode = '$userCode' group by ProductContentCode) s on c.ProductContentCode = s.ProductContentCode left outer join (select  ProductContentCode,TestStatus, SolutionStatus, sum(TestAttemptedCount)  'TestAttemptedCount'  from TestScoreSummaryDetails  where  StudentuserCode = '$userCode' group by ProductContentCode  ) t on c.ProductContentCode =  t.ProductContentCode  left outer join Test te on te.TestCode = c.TestCode   WHERE c.ModuleCode='$modelCode' and c.ContentTypeCode='$contentTypeCode' and c.IsDeleted ='0'";

    final contentList = await db.rawQueryAllRows(query);
    if (contentList != null) {
      List<ProductContentDetailModel> productList = [];
      for (var content in contentList) {
        ProductContentDetailModel product =
            ProductContentDetailModel.fromMap(content);
        product.vNoteList = await getVNoteList(
            productContentCode: product.productContentCode ?? "",
            userCode: userCode);
        product.isRevisionAdded =
            await isRevisionAdded(product.productContentCode ?? "");
        productList.add(product);
      }

      return productList;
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
    try {
      final contentTypeCode = await db.rawQueryAllRows(query);
      AppLogger.log("contentTypeCode:$contentTypeCode");
      if (contentTypeCode != null) {
        return List<String>.from(
            contentTypeCode.map((x) => x["ContentTypeCode"] as String?));
      }
    } catch (e) {
      AppLogger.log("error in getContentTypeCode :${e}");
    }
    return [];
  }

  static Future<int> getVideoPauseDuration({String? productContentCode}) async {
    CourseDBManager db = await CourseDBManager.getInstance();
    try {
      String query =
          "SELECT  ProductContentVidPlayResumePos FROM ${CourseDBTableColumn.tableContentStructure} WHERE ${CourseDBTableColumn.columnProductContentCode} = '$productContentCode' ";

      final videoPosition = await db.rawQueryAllRows(query);
      var position = int.tryParse(
              videoPosition?.first["ProductContentVidPlayResumePos"]) ??
          0;

      return position;
    } catch (e) {
      return 0;
    }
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
            "ChapterCode = '${chapter.chapterCode}' AND UserCode = '$userCode' AND ProductCode = '$productCode'";
        bool? isRecordExists = await _isRecordExists(
          'chapter_activation',
          columnName: 'ChapterCode',
          where: whereClause,
        );

        if (!isRecordExists) {
          await db.insertWithConfig(
            CourseDBManager.chapterActivationTable,
            cv,
          );
        } else {
          await db.updateWithConfig(
            CourseDBManager.chapterActivationTable,
            cv,
            whereClause,
          );
        }
      }
    } catch (e) {
      AppLogger.log(e.toString());
    }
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

  // todo : available test in TabView test screen. ( debug for sure )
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

    bool lecture = await _isRecordExists(
        CourseDBTableColumn.tableContentStructure,
        columnName: CourseDBTableColumn.columnProductContentCode,
        where:
            "ChapterCode='$chapterCode' and ContentTypeCode = '04' and IsDeleted ='0'");

    bool chapter = await _isRecordExists(
        CourseDBTableColumn.tableContentStructure,
        columnName: CourseDBTableColumn.columnProductContentCode,
        where:
            "ChapterCode='$chapterCode' and ContentTypeCode in('05','06')  and IsDeleted ='0'");

    testStatusList.add(module);
    testStatusList.add(lecture);
    testStatusList.add(chapter);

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
      } else if (contentTypeCode.isNotEmpty &&
          contentTypeCode.equalsIgnoreCase("04")) {
        query =
            " SELECT distinct c.*,t.TestStatus,t.SolutionStatus, te.PaperTotalMarks,t.TestAttemptedCount  FROM ContentStructure c  left outer join (select  ProductContentCode,TestStatus, SolutionStatus, sum(TestAttemptedCount)  'TestAttemptedCount' from TestScoreSummaryDetails  where  StudentuserCode = '$userCode' and CenterCode = '$centerCode' and BatchCode = '$batchCode' group by ProductContentCode  ) t on c.ProductContentCode =  t.ProductContentCode  left outer join Test te on te.TestCode = c.TestCode  WHERE c.ChapterCode='$chapterCode' and c.ContentTypeCode in ('$contentTypeCode') and c.IsDeleted ='0'";
      }

      final content = await db.rawQueryAllRows(query);
      if (content != null) {
        AppLogger.debug(
            tag: "k.test.module.db.query.notnull", message: content);
        List<ProductContentDetailModel> models =
            List<ProductContentDetailModel>.from(
                content.map((x) => ProductContentDetailModel.fromDb(x)));
        AppLogger.debug(tag: "k.test.module.db.query.model", message: models);
        return models;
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
            content.map((x) => SubjectiveTestSummaryModel.fromMap(x))).first;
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
      } else if (testTypeCode.equalsIgnoreCase("06") ||
          testTypeCode.equalsIgnoreCase("05")) {
        tableName = CourseDBTableColumn.tableEOCSubjAnswerSheetDetails;
        columnName = CourseDBTableColumn.columnEocSubjectAnswerSheetId;
      }

      String query =
          "select c.* from $tableName c  left outer join SubjectiveTestScoreSummaryDetails s on c.SubjPaperCorrectionSummaryId = s.SubjPaperCorrectionSummaryId where c.TestCode ='$testCode' and s.StudentUserCode ='$userCode' ORDER BY c.${CourseDBTableColumn.columnSheetSequenceNo};";

      final content = await db.rawQueryAllRows(query);

      if (content != null) {
        return List<SubjectiveAnswerSheetModel>.from(content
            .map((x) => SubjectiveAnswerSheetModel.fromMap(x, columnName)));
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

      if (content != null) {
        Map<String, dynamic> row = content.first;

        // best, first, last, total , id1, id2
        dynamic best = row['TestBestScoreObtained'];
        dynamic first = row['first'];
        dynamic last = row['last'];
        dynamic total = row['TestAttemptedCount'];
        dynamic id1 = row['id1']?.toString() ?? '';
        dynamic id2 = row['id2']?.toString() ?? '';

        AppLogger.debug(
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
    AppLogger.log("getRevisionList query : ${query}");
    var content = await db.rawQueryAllRows(query);

    if (content != null) {
      try {
        for (var data in content) {
          RevisionModel model = RevisionModel();
          model.subjectCode = data["SubjectCode"];
          model.productContentCode = data["ProductContentCode"];
          model.contentAccessCount = data["ContentAccessCount"].toString();
          model.moduleCode = data["ModuleCode"];
          model.productContentFileUrl = data["ProductContentFileUrl"];

          AppLogger.log("isRevisionAdded subjectCode  : ${model.subjectCode}");

          model.dimension1 = data["Dimension1"];
          model.dimension1Value = data["Dimension1Value"].toString();
          model.dimension1Unit = data["Dimension1Unit"];

          model.dimension2 = data["Dimension2"];
          model.dimension2Value = data["Dimension2Value"].toString();
          model.dimension2Unit = data["Dimension2Unit"];

          model.dimension3 = data["Dimension3"];
          model.dimension3Value = data["Dimension3Value"].toString();
          model.dimension3Unit = data["Dimension3Unit"];

          model.isAvChanged =
              data["ProductContentAVChanged"] == 1 ? true : false;

          AppLogger.log("isRevisionAdded isAvChanged  : ${model.isAvChanged}");

          model.videoPlayedResumePosition =
              double.tryParse(data['ProductContentVidPlayResumePos'] ?? "1000");
          AppLogger.log(
              "isRevisionAdded videoPlayedResumePosition  : ${model.videoPlayedResumePosition}");

          model.revisionName = data['RevisionName'];
          AppLogger.log(
              "isRevisionAdded revisionName  : ${model.revisionName}");

          model.sequence = data['Sequence'];
          AppLogger.log("isRevisionAdded sequence  : ${model.sequence}");

          model.thumbPath = data['ThumbPath'];
          AppLogger.log("isRevisionAdded thumbPath  : ${model.thumbPath}");

          model.isLocked = data['Status'] == 1 ? true : false;

          AppLogger.log("isRevisionAdded isLocked  : ${model.isLocked}");

          model.isRevisionAdded =
              await isRevisionAdded(model.productContentCode ?? "");
          model.vNoteList = await getVNoteList(
              productContentCode: model.productContentCode ?? "",
              userCode: userCode);

          list.add(model);
        }
      } catch (e) {
        AppLogger.log("error in getRevisionList ${e}");
      }
      return list;
    }
  }

  static Future<bool> isRevisionAdded(
      String productContentCodeAVLecture) async {
    String query =
        "SELECT COUNT(${CourseDBTableColumn.columnRevisionProductContentCode}) FROM ${CourseDBTableColumn.tableRevision} WHERE ${CourseDBTableColumn.columnRevisionProductContentCode} = '$productContentCodeAVLecture';";
    AppLogger.log("isRevisionAdded query  : $query");
    CourseDBManager db = await CourseDBManager.getInstance();

    var contentList = await db.rawQueryAllRows(query);
    AppLogger.log("isRevisionAdded contentList  : ${contentList?.first}");

    if (contentList != null) {
      if (contentList.isNotEmpty) {
        if (contentList.first["COUNT(ProductContentCode)"] == 1) {
          AppLogger.log("isRevisionAdded contentList  : true");
          return true;
        } else {
          AppLogger.log("isRevisionAdded contentList  : false");
          return false;
        }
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
      AppLogger.log("searchDataInRevisionList : ${content}");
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
          content.map((x) => UserActivityContentDetailModel.fromJson(x)));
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
      Future.wait([
        handleContentStructure(model, db),
        handleSubjectTable(model, db),
        handelChapter(model, db),
        handleTopic(model, db),
        handleSubTopic(model, db),
        handleModule(model, db),
        handleLessonPlan(model, db)
      ]);
    } catch (e) {
      AppLogger.log(e.toString());
    }
  }

  static Future<void> handleContentStructure(
      LMSModel model, CourseDBManager db) async {
    for (ProductContentDetailModel addContentStructure
        in model.addContentStructure?.productContentDetail ?? []) {
      Map<String, dynamic> cv = addContentStructure.toCSInsertMap();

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

  static Future<void> handleSubjectTable(
      LMSModel model, CourseDBManager db) async {
    for (SubjectListModel addSubject
        in model.addContentStructure?.subject ?? []) {
      Map<String, dynamic> cv = addSubject.toJson();

      bool contentTableAvailable = await _isRecordExists(
          CourseDBTableColumn.tableSubject,
          columnName: CourseDBTableColumn.columnSubjectCode,
          where:
              "${CourseDBTableColumn.columnSubjectCode} = '${addSubject.subjectCode ?? ""}'");

      if (!contentTableAvailable) {
        cv["IsNew"] = "1";
        db.insertWithConfig(CourseDBTableColumn.tableSubject, cv);
      } else {
        cv["IsNew"] = "0";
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
        cv["IsNew"] = "1";
        db.insertWithConfig(CourseDBTableColumn.tableSubject, cv);
      } else {
        cv["IsNew"] = "0";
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

  static Future<void> handelChapter(LMSModel model, CourseDBManager db) async {
    for (ChapterModel addchapter in model.addContentStructure?.chapter ?? []) {
      Map<String, dynamic> cv = addchapter.toJson();
      cv["IsDeleted"] = "0";
      bool contentTableAvailable = await _isRecordExists(
          CourseDBTableColumn.tableChapter,
          columnName: CourseDBTableColumn.columnChapterCode,
          where:
              "${CourseDBTableColumn.columnChapterCode} = '${addchapter.chapterCode ?? ""}'");

      if (!contentTableAvailable) {
        db.insertWithConfig(CourseDBTableColumn.tableChapter, cv);
      } else {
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
        db.insertWithConfig(CourseDBTableColumn.tableChapter, cv);
      } else {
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

  static Future<void> handleTopic(LMSModel model, CourseDBManager db) async {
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
        cv["IsNew"] = "1";
        db.insertWithConfig(CourseDBTableColumn.tableTopic, cv);
      } else {
        cv["IsNew"] = "0";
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

  static Future<void> handleSubTopic(LMSModel model, CourseDBManager db) async {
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
        cv["IsNew"] = "1";
        db.insertWithConfig(CourseDBTableColumn.tableSubTopic, cv);
      } else {
        cv["IsNew"] = "0";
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

  static Future<void> handleModule(LMSModel model, CourseDBManager db) async {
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
        cv["IsNew"] = "1";
        db.insertWithConfig(CourseDBTableColumn.tableModule, cv);
      } else {
        cv["IsNew"] = "0";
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

  static Future<void> handleLessonPlan(
      LMSModel model, CourseDBManager db) async {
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
        cv["IsNew"] = "1";
        db.insertWithConfig(CourseDBTableColumn.tableLessonPlan, cv);
      } else {
        cv["IsNew"] = "0";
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
      UserActivityContentDetailModel contentDetails, int sync) async {
    CourseDBManager db = await CourseDBManager.getInstance();
    bool isUpdated = true;
    try {
      if ((contentDetails.userCode?.isNotEmpty == true) &&
          (contentDetails.productContentCode?.isNotEmpty == true)) {
        contentDetails.isSync = sync;

        Map<String, dynamic> cv = {
          CourseDBTableColumn.columnStudentConActIndDetailsIndividualId:
              contentDetails.userActivityIndividualID,
          CourseDBTableColumn.columnStudentConActIndDetailsBatchCode:
              contentDetails.batchCode,
          CourseDBTableColumn.columnStudentConActIndDetailsCenterCode:
              contentDetails.centerCode,
          CourseDBTableColumn.columnStudentConActIndDetailsStudentUserCode:
              contentDetails.userCode,
          CourseDBTableColumn.columnStudentConActIndDetailsProductContentCode:
              contentDetails.productContentCode,
          CourseDBTableColumn.columnStudentConActIndDetailsAccessDateTime:
              contentDetails.accessDate,
          CourseDBTableColumn.columnStudentConActIndDetailsAccessDuration:
              contentDetails.accessDuration,
          CourseDBTableColumn.columnStudentConActIndDetailsProductCode:
              contentDetails.productCode,
          CourseDBTableColumn.columnStudentConActIndDetailsIsSync:
              contentDetails.isSync,
        };
        bool dbAvailable = await _isRecordExists(
            CourseDBTableColumn.tableStudentConActIndDetails,
            columnName:
                CourseDBTableColumn.columnStudentConActIndDetailsIndividualId,
            where:
                "${CourseDBTableColumn.columnStudentConActIndDetailsIndividualId} = '${contentDetails.userActivityIndividualID}';");

        if (!dbAvailable) {
          await db.insertWithConfig(
              CourseDBTableColumn.tableStudentConActIndDetails, cv);
          isUpdated = false;
        }
      } else {
        isUpdated = false;
      }
    } catch (e) {
      AppLogger.log(
          "error in insertStudentContentActivityIndividualDetails :${e}");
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
    int? accountCount = 0;

    try {
      query =
          "select ContentAccessCount from ${CourseDBTableColumn.tableStudentConActSumDetails} where ProductContentCode = '$productContentCode' and StudentUserCode = '$userCode'  and ${CourseDBTableColumn.columnTestSummaryTestBatchCode} = '$batchCode'  and ${CourseDBTableColumn.columnTestSummaryTestCenterCode} = '$centerCode' ;";
      var content = await db.rawQueryRow(query);
      if (content != null) {
        for (Map<String, dynamic> c in content ?? []) {
          accountCount = int.tryParse(c["ContentAccessCount"] as String);
        }
      }
    } catch (e) {
      AppLogger.log("getStudentActivityAccessCount : $e");
    }

    return accountCount ?? 0;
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
          CourseDBTableColumn.columnStudContActSummaryDetailsProductContentCode:
              contentDetails.productContentCode,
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
    AppLogger.log("mode in manipulateStudentVNoteActivityData : ${mode}");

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
    } catch (e) {
      AppLogger.log("error in  manipulateStudentVNoteActivityData  : ${e}");
    }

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
      vNote.seekBarProgress = int.tryParse(
          content?[CourseDBTableColumn.columnVNoteSeekBarProgress]);
      vNote.productContentCode =
          content?[CourseDBTableColumn.columnVNoteProductContentCode];
      vNote.isImportant = content?[CourseDBTableColumn.columnVNoteImportant];
      vNote.position =
          double.tryParse(content?[CourseDBTableColumn.columnVNotePosition]);
      vNote.totalDuration =
          int.tryParse(content?[CourseDBTableColumn.columnVNoteTotalDuration]);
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
            columnName: CourseDBTableColumn.columnQuestionCode,
            where: whereClause);

        if (!dbIsAvailable) {
          await db.insertWithConfig(
            CourseDBTableColumn.tableQuestion,
            question.toDBJson(),
          );
        } else {
          await db.updateWithConfig(
            CourseDBTableColumn.tableQuestion,
            question.toDBJson(),
            whereClause,
          );
        }
      }
    } catch (e) {}
  }

  static Future<void> manipulateQuestionImageData(
      List<QuestionImageModel> questionImageList) async {
    CourseDBManager db = await CourseDBManager.getInstance();

    for (var questionImage in questionImageList) {
      try {
        Map<String, dynamic> cv = {
          "QuestionCode": questionImage.questionCode,
          "ImageName": questionImage.imageName,
          "DataUri": questionImage.imageDataUri
        };

        String whereClause =
            "${CourseDBTableColumn.columnQuestionImageCode}= ${questionImage.questionCode} AND ${CourseDBTableColumn.columnQuestionImageName}= ${questionImage.imageName}   ";

        bool isAvailable = await _isRecordExists(
            CourseDBTableColumn.tableQuestionImage,
            columnName: CourseDBTableColumn.columnQuestionImageCode,
            where: whereClause);

        if (!isAvailable) {
          await db.insertWithConfig(
            CourseDBTableColumn.tableQuestionImage,
            cv,
          );
        } else {
          await db.updateWithConfig(
            CourseDBTableColumn.tableQuestionImage,
            cv,
            whereClause,
          );
        }
      } catch (e) {}
    }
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

    AppLogger.log("getPerformanceParentData query : ${query}");
    var contentList = await db.rawQueryAllRows(query);

    if (contentList != null) {
      for (var content in contentList) {
        ChapterModel chapter = ChapterModel();
        chapter.chapterCode = content["ChapterCode"];
        chapter.chapterDisplayName = content["ChapterDisplayName"];
        chapter.testPercentage = 0;
        chapter.avPercentage = 0;
        try {
          List<GraphChapterModel> graphList = await getPerformanceGraphData(
              subjectCode: subjectCode,
              chapterCode: chapter.chapterCode ?? "",
              userCode: userCode,
              fromDate: FromDate,
              toDate: ToDate);
          for (GraphChapterModel graph in graphList) {
            if (graph.dataSetType.toString().equalsIgnoreCase("av")) {
              if (graph.valPerformed != null &&
                  graph.valTotal != null &&
                  graph.valTotal != 0) {
                chapter.avPercentage = ((graph.valPerformed!.toDouble() /
                        graph.valTotal!.toDouble()) *
                    100);
              } else {
                chapter.avPercentage = 0;
              }
            } else {
              if (graph.valPerformed != null &&
                  graph.valTotal != null &&
                  graph.valTotal != 0) {
                chapter.testPercentage = ((graph.valPerformed!.toDouble() /
                        graph.valTotal!.toDouble()) *
                    100);
              } else {
                chapter.testPercentage = 0;
              }
            }
          }
        } catch (e) {
          AppLogger.log(" error in getPerformanceParentData : ${e}");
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

      ProductContentDetailModel productContent =
          ProductContentDetailModel.fromMap(content);

      return productContent;
    }
  }

  static updateVideoPauseStatus(
      {required String productContentCode, required int time}) async {
    CourseDBManager db = await CourseDBManager.getInstance();
    try {
      Map<String, dynamic> values = {
        CourseDBTableColumn.columnContentVideoPlayResumePosition:
            time.toString(),
        CourseDBTableColumn.columnContentVideoPlayResumeWindow: time,
      };
      String whereClause =
          "${CourseDBTableColumn.columnProductContentCode} = '${productContentCode ?? ""}' ";
      AppLogger.log(" manipulateRevisionDetails  : ${whereClause}");

      bool? isRecordExists = await _isRecordExists(
        CourseDBTableColumn.tableContentStructure,
        columnName: CourseDBTableColumn.columnContentVideoPlayResumePosition,
        where: whereClause,
      );

      if (!isRecordExists) {
        await db.insertWithConfig(
          CourseDBTableColumn.tableContentStructure,
          values,
        );
      } else {
        await db.updateWithConfig(
          CourseDBTableColumn.tableContentStructure,
          values,
          whereClause,
        );
      }

      return true;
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

      final contentList = await db.rawQueryAllRows(distinctQuery);
      List<QuestionModel>? questionList = [];

      if (contentList != null) {
        for (var content in contentList) {
          QuestionModel model = QuestionModel();
          model.questionCode = content["QuestionCode"];
          model.questionText = content["QuestionText"];
          model.questionType = content["QuestionType"];
          model.option1 = content["Option1"];
          model.option2 = content["Option2"];
          model.option3 = content["Option3"];
          model.option4 = content["Option4"];
          model.option5 = content["Option5"];
          model.option6 = content["Option6"];
          model.answerText = content["AnswerText"];
          model.rightAns = content["RightAns"];
          model.wrongAns = content["WrongAns"];
          model.skipMarks = content["SkipMarks"];
          model.productContentCodeAV = content["ProductContentCodeAV"];
          model.startTime = content["StartTime"];
          model.endTime = content["EndTime"];
          model.explanation = content["Explanation"];
          model.paragraphText = content["ParagraphText"];
          model.instructions = content["Instructions"];
          model.matchA = content["MatchA"];
          model.matchB = content["MatchB"];
          model.matchC = content["MatchC"];
          model.isTextualExpl = content["IsTextualExpl"] == 1 ? true : false;

          String queryQuestionImage =
              " SELECT ImageName, DataUri FROM ${CourseDBTableColumn.tableQuestionImage} WHERE ${CourseDBTableColumn.columnQuestionImageCode} = '${model.questionCode}'";

          final imageContentList = await db.rawQueryAllRows(queryQuestionImage);
          if (imageContentList != null) {
            for (var imageContent in imageContentList) {
              String imageName = imageContent['ImageName'] ?? "";
              String dataUri = imageContent['DataUri'] ?? "";

              if (model.paragraphText != null &&
                  model.paragraphText!.contains(imageName ?? "")) {
                var seperateIt = dataUri.split("\"");
                try {
                  String generateIt =
                      model.paragraphText!.replaceAll(imageName, seperateIt[1]);
                  model.paragraphText = generateIt;
                } catch (e) {
                  AppLogger.log("error in paragraphText --> ${e.toString()}");
                }
              }
              if (model.questionText != null &&
                  model.questionText!.contains(imageName)) {
                var seperateIt = dataUri.split("\"");
                String generateIt =
                    model.questionText!.replaceAll(imageName, seperateIt[1]);
                model.questionText = generateIt;
              }

              if (model.option1 != null && model.option1!.contains(imageName)) {
                var seperateIt = dataUri.split("\"");
                String generateIt =
                    model.option1!.replaceAll(imageName, seperateIt[1]);
                model.option1 = generateIt;
              }
              if (model.option2 != null && model.option2!.contains(imageName)) {
                var seperateIt = dataUri.split("\"");
                String generateIt =
                    model.option2!.replaceAll(imageName, seperateIt[1]);
                model.option2 = generateIt;
              }
              if (model.option3 != null && model.option3!.contains(imageName)) {
                var seperateIt = dataUri.split("\"");
                String generateIt =
                    model.option3!.replaceAll(imageName, seperateIt[1]);
                model.option3 = generateIt;
              }
              if (model.option4 != null && model.option4!.contains(imageName)) {
                var seperateIt = dataUri.split("\"");
                String generateIt =
                    model.option4!.replaceAll(imageName, seperateIt[1]);
                model.option4 = generateIt;
              }
              if (model.option5 != null && model.option5!.contains(imageName)) {
                var seperateIt = dataUri.split("\"");
                String generateIt =
                    model.option5!.replaceAll(imageName, seperateIt[1]);
                model.option5 = generateIt;
              }
              if (model.option6 != null && model.option6!.contains(imageName)) {
                var seperateIt = dataUri.split("\"");
                String generateIt =
                    model.option6!.replaceAll(imageName, seperateIt[1]);
                model.option6 = generateIt;
              }
              if (model.explanation != null &&
                  model.explanation!.contains(imageName)) {
                var seperateIt = dataUri.split("\"");
                String generateIt =
                    model.explanation!.replaceAll(imageName, seperateIt[1]);
                model.explanation = generateIt;
              }
              if (model.matchA != null && model.matchA!.contains(imageName)) {
                var seperateIt = dataUri.split("\"");
                String generateIt =
                    model.matchA!.replaceAll(imageName, seperateIt[1]);
                model.matchA = generateIt;
              }
              if (model.matchB != null && model.matchB!.contains(imageName)) {
                var seperateIt = dataUri.split("\"");
                String generateIt =
                    model.matchB!.replaceAll(imageName, seperateIt[1]);
                model.matchB = generateIt;
              }
              if (model.matchC != null && model.matchC!.contains(imageName)) {
                var seperateIt = dataUri.split("\"");
                String generateIt =
                    model.matchC!.replaceAll(imageName, seperateIt[1]);
                model.matchC = generateIt;
              }
            }
          }

          questionList.add(model);
        }

        return questionList;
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
    List<String> strData = await isExistTestSummaryResultsWithOutNull(
        testModel.productContentCode ?? '',
        testModel.studentUserCode ?? '',
        testModel.batchCode ?? '',
        testModel.centerCode ?? '');

    AppLogger.debug(tag: "linn.update.best.score", message: strData);

    if (strData[0].isNotEmpty &&
        strData[1].isNotEmpty &&
        strData[2].isNotEmpty) {
      AppLogger.debug(tag: "linn.attempt.all.not.null", message: strData);

      int attemptCount = int.parse(strData[0].toString()) + 1;

      AppLogger.debug(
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
      AppLogger.debug(tag: "linn.attempt.some.empty", message: strData);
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

  static Future<void> updateRatingInStudentContentActivitySummaryDetails(
      {required String userCode,
      required String productCode,
      required String productContentCode,
      required String rating}) async {
    CourseDBManager db = await CourseDBManager.getInstance();

    try {
      Map<String, dynamic> updateCV = {
        CourseDBTableColumn.columnStudContActSummaryDetailsRating: rating,
        CourseDBTableColumn.columnStudContActSummaryDetailsIsRatingSync: 0,
      };

      Map<String, dynamic> insertCV = {
        CourseDBTableColumn.columnStudContActSummaryDetailsRating: rating,
        CourseDBTableColumn.columnStudContActSummaryDetailsIsRatingSync: 0,
        CourseDBTableColumn.columnStudContActSummaryDetailsStudentUserCode:
            userCode,
        CourseDBTableColumn.columnStudContActSummaryDetailsCenterCode: "0",
        CourseDBTableColumn.columnStudContActSummaryDetailsBatchCode: "0",
        CourseDBTableColumn.columnStudContActSummaryDetailsProductCode:
            productCode,
        CourseDBTableColumn.columnStudContActSummaryDetailsProductContentCode:
            productContentCode,
        CourseDBTableColumn.columnStudContActSummaryDetailsSummaryId:
            Utils.getUniqueID(userCode, "ACT-ATTENDENCE-ID"),
      };

      String whereClause =
          "${CourseDBTableColumn.columnStudContActSummaryDetailsProductContentCode} ='${productContentCode}' AND ${CourseDBTableColumn.columnStudContActSummaryDetailsStudentUserCode} = '${userCode}';";

      bool? isRecordExists = await _isRecordExists(
        CourseDBTableColumn.tableStudentConActSumDetails,
        columnName: CourseDBTableColumn
            .columnStudContActSummaryDetailsProductContentCode,
        where: whereClause,
      );

      if (!isRecordExists) {
        await db.insertWithConfig(
          CourseDBTableColumn.tableStudentConActSumDetails,
          insertCV,
        );
      } else {
        await db.updateWithConfig(
          CourseDBTableColumn.tableStudentConActSumDetails,
          updateCV,
          whereClause,
        );
      }
    } catch (e) {
      rethrow;
    }
  }

  static Future<List<String>> isExistTestSummaryResultsWithOutNull(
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

        AppLogger.debug(tag: "linn.update.best.score.notnull", message: row);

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
      AppLogger.debug(tag: "ky.module.content.type.db", message: result);

      if (result.isNotEmpty) {
        List<String> ans = [];
        for (var element in result) {
          ans.add(element["ContentTypeCode"]);
        }
        AppLogger.debug(tag: "ky.module.content.type.db.k", message: ans);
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
    AppLogger.debug(tag: "k.first", message: firstIndividualId);
    AppLogger.debug(tag: "k.paper", message: questionPaperCode);
    AppLogger.debug(tag: "k.test", message: testTypeCode);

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
            """
            select
             distinct
              Q.QuestionCode,Q.QuestionText,Q.QuestionType,
              Q.Option1,Q.Option2,Q.Option3,Q.Option4,Q.Option5,Q.Option6,
              Q.RightAns,Q.WrongAns,Q.SkipMarks,Q.ParagraphText,
              Q.IsTextualExpl,Q.IsAVExpl,Q.AnswerText,Q.Explanation,Q.ProductContentCodeAV,Q.ProductContentCodeTAT,
              Q.StartTime,Q.EndTime,Q.Instructions,
              Q.MatchA,Q.MatchB,Q.MatchC, 
              T.* from  Question Q 
              Left Outer join 
              EOLObjTestResultDetails T
               on Q.QuestionCode = T.QuestionCode
                and 
                T.EOLObjTestScoreIndividualDetailsId = '$firstIndividualId' 
                 where Q.QuestionCode in ($questionPaperCode)
                 """;
      } else if (testTypeCode == AppConstants.CONTENT_TYPECODE_EOCCLASS ||
          testTypeCode == AppConstants.CONTENT_TYPECODE_EOCHOME) {
        query =
            """
            select 
            distinct
             Q.QuestionCode,Q.QuestionText,Q.QuestionType,
             Q.Option1,Q.Option2,Q.Option3,Q.Option4,Q.Option5,Q.Option6,
             Q.RightAns,Q.WrongAns,Q.SkipMarks,Q.ParagraphText,Q.IsTextualExpl,
             Q.IsAVExpl,Q.AnswerText,Q.Explanation,Q.ProductContentCodeAV,Q.ProductContentCodeTAT,
             Q.StartTime,Q.EndTime,Q.Instructions,
             Q.MatchA,Q.MatchB,Q.MatchC, 
             T.* from  Question Q 
             Left Outer join
              EOCObjTestResultDetails T 
              on
              Q.QuestionCode = T.QuestionCode 
              and
               T.EOCObjTestScoreIndividualDetailsId = '$firstIndividualId'  where Q.QuestionCode in ($questionPaperCode)
               """;
      }
      AppLogger.debug(tag: " abc.firstAttempt.dd.1", message: query);
      List<QuestionModel> firstAttempts =
          await getQuestionAttempts(query: query);
      AppLogger.debug(
          tag: " abc.firstAttempt.dd.6", message: firstAttempts.length);
      return firstAttempts;
    } catch (e) {
      AppLogger.debug(tag: " abc.firstAttempt.dd.7", message: e);
      return [];
    }
  }

  static Future<List<QuestionModel>> getQuestionAttempts(
      {required String query}) async {
    try {
      CourseDBManager db = await CourseDBManager.getInstance();
      var content = await db.rawQueryAllRows(query);
      AppLogger.debug(tag: " abc.firstAttempt.dd.2", message: content);
      if (content != null) {
        final list = List<QuestionModel>.from(
            content.map((x) => QuestionModel.fromDbJson(x)));
        AppLogger.debug(tag: " abc.firstAttempt.dd.3", message: list.length);
        return list;
      } else {
        AppLogger.debug(tag: " abc.firstAttempt.dd.4", message: content);
        return [];
      }
    } catch (e) {
      AppLogger.debug(tag: " abc.firstAttempt.dd.5", message: e);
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
            """
            select 
            distinct 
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
            Q.MatchA,Q.MatchB,Q.MatchC,
             T.* from  Question Q Left Outer join EOLObjTestResultDetails T 
             on Q.QuestionCode = T.QuestionCode and T.EOLObjTestScoreIndividualDetailsId = '$lastIndividualId'  
             where Q.QuestionCode in ($questionPaperCode)
             """;
      } else if (testTypeCode == AppConstants.CONTENT_TYPECODE_EOCCLASS ||
          testTypeCode == AppConstants.CONTENT_TYPECODE_EOCHOME) {
        query =
            """
            select 
            distinct
             Q.QuestionCode,Q.QuestionText,Q.QuestionType,
             Q.Option1,Q.Option2,Q.Option3,Q.Option4,Q.Option5,Q.Option6,
             Q.RightAns,Q.WrongAns,Q.SkipMarks,Q.ParagraphText,
             Q.IsTextualExpl,Q.IsAVExpl,
             Q.AnswerText,Q.Explanation,
             Q.ProductContentCodeAV,
             Q.ProductContentCodeTAT,
             Q.StartTime,
             Q.EndTime,
             Q.Instructions,
             Q.MatchA,Q.MatchB,Q.MatchC,
              T.* from  Question Q Left Outer join EOCObjTestResultDetails T 
              on Q.QuestionCode = T.QuestionCode 
              and T.EOCObjTestScoreIndividualDetailsId = '$lastIndividualId'  
              where Q.QuestionCode in ($questionPaperCode)
              """;
      }
      AppLogger.debug(tag: " abc.lastAttempt.query = ", message: query);
      List<QuestionModel> lastAttempts =
          await getQuestionAttempts(query: query);
      AppLogger.debug(tag: " abc.lastAttempt.list = ", message: lastAttempts);
      return lastAttempts;
    } catch (e) {
      AppLogger.debug(tag: " abc.lastAttempt.e", message: e);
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

      AppLogger.debug(tag: "sym.test.result", message: result);

      if (result.isNotEmpty) {
        AppLogger.debug(tag: "sym.test.notEmpty", message: result);
        final web = result.first;
        final ans = web['SubjectiveTestHtml']?.toString() ?? "";
        return ans;
      } else {
        AppLogger.debug(tag: "sym.test.empty", message: result);
        return '';
      }
    } catch (e) {
      AppLogger.debug(tag: "sym.test.error", message: e);
      return '';
    }
  }

  static void insertGamificationData(GamificationModel model) async {
    CourseDBManager db = await CourseDBManager.getInstance();
    try {
      String whereClause =
          "GamificationSessionID ='${model.sessionID ?? ""}' AND GamificationEventSeq = '${model.eventSeq ?? ""}';";
      bool? isRecordExists = await _isRecordExists(
        'Gamification',
        columnName: 'GamificationSessionID',
        where: whereClause,
      );

      if (!isRecordExists) {
        await db.insertWithConfig(
          'Gamification',
          model.toMap(),
        );
      } else {
        await db.updateWithConfig(
          'Gamification',
          model.toMap(),
          whereClause,
        );
      }
    } catch (e) {}
  }

  static Future<List<VNotesModel>?> getVNoteList(
      {required String productContentCode, required String userCode}) async {
    CourseDBManager db = await CourseDBManager.getInstance();
    try {
      AppLogger.log("getVNoteList productContentCode : $productContentCode");

      String query = "SELECT * FROM ${CourseDBTableColumn.tableVNote}"
          " WHERE ${CourseDBTableColumn.columnVNoteProductContentCode} = '$productContentCode'"
          " AND ${CourseDBTableColumn.columnVNoteUserCode} ='$userCode'"
          " AND ${CourseDBTableColumn.columnVNoteMode} <> 'del' ;";

      var content = await db.rawQueryAllRows(query);

      if (content != null) {
        AppLogger.log(
            "getVNoteList : ${content.firstOrNull?["VnotePosition"]}");
        return List<VNotesModel>.from(
            content.map((x) => VNotesModel.fromJson(x)));
      }
    } catch (e) {
      AppLogger.log("error in getVNoteList : ${e}");
    }
    return null;
  }

  static Future<void> insertContentRatingDetails(List<String?> str) async {
    CourseDBManager db = await CourseDBManager.getInstance();
    try {
      String whereClause =
          "${CourseDBTableColumn.columnProductContentCode} ='${str[0]}';";

      Map<String, dynamic> cv = {"ProductContentTotalRating": str[1]};
      await db.updateWithConfig(
        CourseDBTableColumn.tableContentStructure,
        cv,
        whereClause,
      );
    } catch (e) {}
  }

  static Future<void> insertTestActivationData(
      {List<List<String?>>? testList,
      String? userCode,
      String? productCode,
      String? uniquId}) async {
    CourseDBManager db = await CourseDBManager.getInstance();

    try {
      String whereCondition =
          "${CourseDBTableColumn.columnTestSummaryTestProductCode} = '${testList?[0]}' AND ${CourseDBTableColumn.columnTestSummaryTestStudentUserCode} = '$userCode' AND ${CourseDBTableColumn.columnTestSummaryTestCenterCode} = '${testList?[6]}' AND ${CourseDBTableColumn.columnTestSummaryTestBatchCode} = '${testList?[5]}'";
      for (var str in testList ?? []) {
        bool recordExists = await _isRecordExists(
          CourseDBTableColumn.tableTestSummaryDetails,
          columnName: CourseDBTableColumn.columnTestSummaryTestProductCode,
          where: whereCondition,
        );

        Map<String, dynamic> insertValues = {};
        if (recordExists) {
          // Update
          insertValues[CourseDBTableColumn.columnTestSummaryTestStatus] =
              str[1];
          insertValues[CourseDBTableColumn.columnTestSummarySolutionStatus] =
              str[2];
          await db.updateWithConfig(CourseDBTableColumn.tableTestSummaryDetails,
              insertValues, whereCondition);
        } else {
          // Insert
          String query =
              "SELECT ContentTypeCode, TestCode, ProductCode FROM ContentStructure WHERE ProductContentCode = '${str[0]}'";
          List<Map<String, dynamic>>? result = await db.rawQueryAllRows(query);
          if (result?.isNotEmpty == true) {
            insertValues[CourseDBTableColumn.columnTestSummaryTestId] = uniquId;
            insertValues[CourseDBTableColumn
                .columnTestSummaryTestProductContentCode] = str[0];
            insertValues[CourseDBTableColumn
                .columnTestSummaryTestStudentUserCode] = userCode;
            insertValues[
                    CourseDBTableColumn.columnTestSummaryTestTestTypeCode] =
                result?[0]["ContentTypeCode"];
            insertValues[CourseDBTableColumn.columnTestSummaryTestCenterCode] =
                str[6];
            insertValues[CourseDBTableColumn.columnTestSummaryTestBatchCode] =
                str[5];
            insertValues[CourseDBTableColumn.columnTestSummaryTestProductCode] =
                productCode;
            insertValues[CourseDBTableColumn.columnTestSummaryTestTestCode] =
                result?[0]['TestCode'];
            insertValues[CourseDBTableColumn.columnTestSummaryTestStatus] =
                str[1];
            insertValues[CourseDBTableColumn.columnTestSummarySolutionStatus] =
                str[2];
            await db.insertWithConfig(
              CourseDBTableColumn.tableTestSummaryDetails,
              insertValues,
            );
          }
        }
      }
    } catch (e) {
      print('Error: $e');
    } finally {}
  }

  static Future<List<SubjectiveTestDeleteSummaryModel>>
      getSubjectiveTestDeleteSummaryDetails(String? userCode) async {
    List<SubjectiveTestDeleteSummaryModel> testList = [];
    CourseDBManager db = await CourseDBManager.getInstance();

    String query = '''
      SELECT s.*, t.${CourseDBTableColumn.columnTestTestName},
      FROM ${CourseDBTableColumn.tableSubjectTestSummaryDetails} s
      INNER JOIN ${CourseDBTableColumn.tableTest} t
      ON s.${CourseDBTableColumn.columnTestSummaryTestTestCode} = t.$userCode
      WHERE s.${CourseDBTableColumn.columnTestSummaryTestStudentUserCode} = ?
      AND s.${CourseDBTableColumn.columnTestSummaryIsSynced} = 1
    ''';

    try {
      var contentList = await db.rawQueryAllRows(query);

      for (var content in contentList ?? []) {
        SubjectiveTestDeleteSummaryModel model =
            SubjectiveTestDeleteSummaryModel();
        model.subjPaperCorrectionSummaryId =
            content["SubjPaperCorrectionSummaryId"];
        model.totalMarksScored = content["TotalMarksScored"];
        model.centerCode = content["CenterCode"];
        model.batchCode = content["BatchCode"];
        model.productCode = content["ProductCode"];
        model.productContentCode = content["ProductContentCode"];
        model.testCode = content["TestCode"];
        model.testTypeCode = content["TestTypeCode"];
        model.studentUserCode = content["StudentUserCode"];
        model.submissionDate = content["SubmissionDate"];
        model.correctionDate = content["CorrectionStartup"];
        model.totalPaperMark = content["TotalPaperMark"];
        model.correctBy = content["CorrectBy"];
        model.correctionDate = content["CorrectionDate"];
        model.createdOn = content["CreatedOn"];
        model.createdBy = content["CreatedBy"];
        model.modifiedOn = content["ModifiedOn"];
        model.modifiedBy = content["ModifiedBy"];
        model.isDeleted = content["IsDeleted"];
        model.testName = content["TestName"];
        testList.add(model);
      }
    } catch (e) {}

    return testList;
  }

  static Future<List<SubjectiveAnswerSheetModel>>
      getSubjectivePaperImageDetails(
          {required String testTypeCode, required String summaryID}) async {
    List<SubjectiveAnswerSheetModel> subjectList = [];
    CourseDBManager db = await CourseDBManager.getInstance();
    String? tableName, columnName;

    try {
      if (testTypeCode.equalsIgnoreCase("04")) {
        tableName = CourseDBTableColumn.tableEOLSubjAnswerSheetDetails;
        columnName = CourseDBTableColumn.columnEolSubjectAnswerSheetId;
      } else if (testTypeCode.equalsIgnoreCase("06") ||
          testTypeCode.equalsIgnoreCase("05")) {
        tableName = CourseDBTableColumn.tableEOCSubjAnswerSheetDetails;
        columnName = CourseDBTableColumn.columnEocSubjectAnswerSheetId;
      }
      String query =
          "select * from  ${tableName} where SubjPaperCorrectionSummaryId = '${summaryID}' and IsSynced = 0";

      var contentList = await db.rawQueryAllRows(query);

      for (var content in contentList ?? []) {
        SubjectiveAnswerSheetModel model = SubjectiveAnswerSheetModel();
        model.answerSheetId =
            content[columnName] != null ? content[columnName] : null;
        model.subjPaperCorrectionSummaryId =
            content["SubjPaperCorrectionSummaryId"];
        model.answerSheetImagePath = content["AnswersheetImagePath"];
        model.answerSheetImageName = content["AnswersheetImageName"];
        model.correctionDetails = content["CorrectionDetails"];
        model.sheetSequenceNo = int.tryParse(content["SheetSequenceNo"]);
        model.sheetSequenceName = int.tryParse(content["SheetSequenceName"]);
        model.createdOn = content["CreatedOn"];
        model.createdBy = content["CreatedBy"];
        model.modifiedBy = content["ModifiedBy"];
        model.modifiedOn = content["ModifiedOn"];
        model.isDeleted = content["IsDeleted"];
        model.isSynced = content["IsSynced"];
        model.testCode = content["TestCode"];
        model.testTypeCode = content["TestTypeCode"];
        subjectList.add(model);
      }
    } catch (e) {
      AppLogger.log(e.toString());
    }

    return subjectList;
  }

  static Future<String> manipulateSubjectiveTestSummaryDetails(
      {required SubjectiveTestSummaryModel model}) async {
    CourseDBManager db = await CourseDBManager.getInstance();
    String summaryId = '';
    try {
      Map<String, dynamic> cv = {
        "TestCode": model.testCode,
        CourseDBTableColumn.columnTestSummaryTestTestTypeCode:
            model.testTypeCode,
        CourseDBTableColumn.columnTestSummaryTestStudentUserCode:
            model.studentUserCode,
        CourseDBTableColumn.columnTestSummaryTestCenterCode: model.centerCode,
        CourseDBTableColumn.columnTestSummaryTestBatchCode: model.batchCode,
        CourseDBTableColumn.columnTestSummaryTestProductCode: model.productCode,
        CourseDBTableColumn.columnTestSummaryTestProductContentCode:
            model.productContentCode,
        CourseDBTableColumn.columnTestSummaryTestSubmissionDate:
            model.submissionDate,
        CourseDBTableColumn.columnTestSummaryTestCorrectionStatus:
            model.correctionStatus,
        CourseDBTableColumn.columnTestSummaryTestTotalPaperMark:
            model.totalPaperMark,
        CourseDBTableColumn.columnTestSummaryTestTestTotalMarksScored:
            model.totalMarksScored,
        CourseDBTableColumn.columnTestSummaryCorrectBy: model.correctBy,
        CourseDBTableColumn.columnTestSummaryCorrectionDate:
            model.correctionDate,
        CourseDBTableColumn.columnTestSummaryCreateOn: model.createdOn,
        CourseDBTableColumn.columnTestSummaryCreateBy: model.createdBy,
        CourseDBTableColumn.columnTestSummaryModifieOn: model.modifiedOn,
        CourseDBTableColumn.columnTestSummaryModifieBy: model.modifiedBy,
        CourseDBTableColumn.columnTestSummaryIsDeleted: model.isDeleted,
      };

      String whereClause =
          "${CourseDBTableColumn.columnTestSummaryTestProductContentCode} ='${model.productContentCode}' AND  ${CourseDBTableColumn.colTestResultDetailsUserCode} = '${model.studentUserCode}'";
      bool recordExists = await _isRecordExists(
        CourseDBTableColumn.tableSubjectTestSummaryDetails,
        columnName: CourseDBTableColumn.columnTestSummaryTestProductContentCode,
        where: whereClause,
      );

      if (recordExists) {
        await db.updateWithConfig(
            CourseDBTableColumn.tableSubjectTestSummaryDetails,
            cv,
            whereClause);
        var summaryModel = await CourseDBHelper.getSubjectiveAnswerSummeryVo(
            testCode: model.testCode ?? "",
            userCode: model.studentUserCode ?? '');
        summaryId = summaryModel?.subjPaperCorrectionSummaryId ?? "";
      } else {
        summaryId = Utils.getUniqueID(
            model.studentUserCode ?? "", "ACT-SUBJ-SUMMERY-ID");

        cv["SubjPaperCorrectionSummaryId"] = Utils.getUniqueID(
            model.studentUserCode ?? "", "ACT-SUBJ-SUMMERY-ID");

        await db.insertWithConfig(
          CourseDBTableColumn.tableSubjectTestSummaryDetails,
          cv,
        );
      }
    } catch (e) {
      AppLogger.log(e.toString());
    }
    return summaryId;
  }

  static Future<int> manipulateIndSubjectiveAnswerSheetPaper(
      {required SubjectiveAnswerSheetModel model}) async {
    CourseDBManager db = await CourseDBManager.getInstance();
    int? id = -1;

    try {
      Map<String, dynamic> cv = {
        CourseDBTableColumn.columnTestSummaryId:
            model.subjPaperCorrectionSummaryId,
        CourseDBTableColumn.colSubjAnswerImagePath: model.answerSheetImagePath,
        CourseDBTableColumn.colSubjAnswerImageName: model.answerSheetImageName,
        CourseDBTableColumn.colSubjAnswerCorrectionDetails:
            model.correctionDetails,
        CourseDBTableColumn.colSubjAnswerSheetSequenceNo:
            model.sheetSequenceNo.toString().length == 1
                ? "0${model.sheetSequenceNo}"
                : model.sheetSequenceNo.toString(),
        CourseDBTableColumn.colSubjAnswerSheetSequenceName:
            model.sheetSequenceName,
        CourseDBTableColumn.columnTestSummaryCreateOn: model.createdOn,
        CourseDBTableColumn.columnTestSummaryCreateBy: model.createdBy,
        CourseDBTableColumn.columnTestSummaryModifieOn: model.modifiedOn,
        CourseDBTableColumn.columnTestSummaryModifieBy: model.modifiedBy,
        CourseDBTableColumn.columnTestSummaryIsDeleted: model.isDeleted,
        CourseDBTableColumn.columnTestSummaryTestTestCode: model.testCode,
        CourseDBTableColumn.columnTestSummaryTestTestTypeCode:
            model.testTypeCode,
      };

      String tableName = '';
      String? columnName;
      if (model.testTypeCode?.equalsIgnoreCase("04") == true) {
        tableName = CourseDBTableColumn.tableEOLSubjAnswerSheetDetails;
        columnName = CourseDBTableColumn.columnEolSubjectAnswerSheetId;
      } else if ((model.testTypeCode?.equalsIgnoreCase("06") == true) ||
          (model.testTypeCode?.equalsIgnoreCase("05") == true)) {
        tableName = CourseDBTableColumn.tableEOCSubjAnswerSheetDetails;
        columnName = CourseDBTableColumn.columnEocSubjectAnswerSheetId;
      }
      if (tableName.isNotEmpty) {
        String whereClause = "${columnName} ='${model.answerSheetId}'";

        if (model.isDeleted == 1) {
          await db.delete(tableName, whereClause);
        } else {
          bool recordExists = await _isRecordExists(
            tableName,
            columnName: columnName,
            where: whereClause,
          );

          if (recordExists) {
            id = await db.updateWithConfig(tableName, cv, whereClause);
          } else {
            id = await db.insertWithConfig(
              tableName,
              cv,
            );
          }
        }
      }
    } catch (e) {
      AppLogger.log(e.toString());
    }

    return id ?? -1;
  }

  static Future<List<SubjectiveTestSummaryModel>>
      getSubjectiveTestSummaryDetails({
    required String userCode,
    required String productContentCode,
  }) async {
    List<SubjectiveTestSummaryModel> testList = [];
    try {
      CourseDBManager db = await CourseDBManager.getInstance();

      String query;
      if (productContentCode.isNotEmpty) {
        query =
            "SELECT * FROM SubjectiveTestScoreSummaryDetails WHERE StudentUserCode = '${userCode}' AND ProductContentCode = '${productContentCode}' AND IsSynced = 0";
      } else {
        query =
            "SELECT * FROM SubjectiveTestScoreSummaryDetails WHERE StudentUserCode = '${userCode}' AND IsSynced = 0";
      }

      var contentList = await db.rawQueryAllRows(query);

      for (final row in contentList ?? []) {
        final vo = SubjectiveTestSummaryModel(
          subjPaperCorrectionSummaryId: row['SubjPaperCorrectionSummaryId'],
          totalMarksScored: row['TotalMarksScored'],
          centerCode: row['CenterCode'],
          batchCode: row['BatchCode'],
          productCode: row['ProductCode'],
          productContentCode: row['ProductContentCode'],
          testCode: row['TestCode'],
          testTypeCode: row['TestTypeCode'],
          studentUserCode: row['StudentUserCode'],
          submissionDate: row['SubmissionDate'],
          correctionStatus: row['CorrectionStartup'],
          totalPaperMark: row['TotalPaperMark'],
          correctBy: row['CorrectBy'],
          correctionDate: row['CorrectionDate'],
          createdOn: row['CreatedOn'],
          createdBy: row['CreatedBy'],
          modifiedOn: row['ModifiedOn'],
          modifiedBy: row['ModifiedBy'],
          isDeleted: row['IsDeleted'],
        );
        testList.add(vo);
      }
    } catch (e) {}

    return testList;
  }

  static Future<String?> updateSummaryIdToPaperAnswerSheet(
      {String? SummaryId,
      required String TestCode,
      required String TestTypeCode,
      required String userCode}) async {
    CourseDBManager db = await CourseDBManager.getInstance();
    try {
      Map<String, dynamic> cv = {
        'SubjPaperCorrectionSummaryId': SummaryId,
      };
      String tableName = '';
      if (TestTypeCode.equalsIgnoreCase("04") == true) {
        tableName = CourseDBTableColumn.tableEOLSubjAnswerSheetDetails;
      } else if ((TestTypeCode.equalsIgnoreCase("06") == true) ||
          (TestTypeCode.equalsIgnoreCase("05") == true)) {
        tableName = CourseDBTableColumn.tableEOCSubjAnswerSheetDetails;
      }

      if (tableName.isNotEmpty) {
        String whereClause1 =
            "${CourseDBTableColumn.colSubjAnswerSheetTestCode} = '${TestCode}'  AND   ${CourseDBTableColumn.colSubjAnswerSheetCreatedBy} = '${userCode}'";
        String whereClause2 =
            "${CourseDBTableColumn.colSubjAnswerSheetTestCode} = '${TestCode}'  AND   StudentUserCode = '${userCode}'";

        await db.updateWithConfig(tableName, cv, whereClause1);

        await db.updateWithConfig(
            CourseDBTableColumn.tableSubjectTestSummaryDetails,
            cv,
            whereClause2);
      }
    } catch (e) {
      AppLogger.log(e.toString());
    }

    return SummaryId;
  }

  static Future<String?> setServerAnswerSheetIdToPaper(
      {String? SummaryId,
      int? answerId,
      String? answerServerId,
      required String testTypeCode}) async {
    CourseDBManager db = await CourseDBManager.getInstance();
    try {
      Map<String, dynamic> cv = {
        'SubjAnswersheetServerId': answerServerId,
        'IsSynced': 1,
      };
      String tableName = '';
      String columnNameLocalId = '';

      if (testTypeCode.equalsIgnoreCase("04") == true) {
        tableName = CourseDBTableColumn.tableEOLSubjAnswerSheetDetails;
        columnNameLocalId = CourseDBTableColumn.columnEolSubjectAnswerSheetId;
      } else if ((testTypeCode.equalsIgnoreCase("06") == true) ||
          (testTypeCode.equalsIgnoreCase("05") == true)) {
        tableName = CourseDBTableColumn.tableEOCSubjAnswerSheetDetails;
        columnNameLocalId = CourseDBTableColumn.columnEocSubjectAnswerSheetId;
      }

      if (tableName.isNotEmpty) {
        String whereClause =
            "$columnNameLocalId = '$answerId' AND ${CourseDBTableColumn.columnTestSummaryId} = '$SummaryId'";
        await db.updateWithConfig(tableName, cv, whereClause);
      }
    } catch (e) {
      AppLogger.log(e.toString());
    }

    return SummaryId;
  }

  static Future<void> isSubjectiveTestUploadComplete(
      {String? serverSummaryId, required String testTypeCode}) async {
    CourseDBManager db = await CourseDBManager.getInstance();

    try {
      String tableName = '';
      if (testTypeCode.equalsIgnoreCase("04") == true) {
        tableName = CourseDBTableColumn.tableEOLSubjAnswerSheetDetails;
      } else if ((testTypeCode.equalsIgnoreCase("06") == true) ||
          (testTypeCode.equalsIgnoreCase("05") == true)) {
        tableName = CourseDBTableColumn.tableEOCSubjAnswerSheetDetails;
      }
      String query =
          "Select SubjAnswersheetServerId from $tableName where SubjPaperCorrectionSummaryId ='$serverSummaryId'";

      await db.rawQueryAllRows(query);
    } catch (e) {
      AppLogger.log(e.toString());
    }
  }

  static Future<SubjectiveTestSummaryModel>
      getSummaryIdWiseSubjectiveTestSummaryDetails(
          {String? serverSummaryId}) async {
    SubjectiveTestSummaryModel model = SubjectiveTestSummaryModel();
    try {
      CourseDBManager db = await CourseDBManager.getInstance();

      String query =
          "select * from SubjectiveTestScoreSummaryDetails where SubjPaperCorrectionSummaryId = '$serverSummaryId'";
      var contentList = await db.rawQueryAllRows(query);

      for (var content in contentList ?? []) {
        model = SubjectiveTestSummaryModel.fromMap(content);
        /*       model.subjPaperCorrectionSummaryId=content["SubjPaperCorrectionSummaryId"];
         model.totalMarksScored=content["TotalMarksScored"];
         model.centerCode=content["CenterCode"];
         model.batchCode=content["BatchCode"];
         model.productCode=content["ProductCode"];
         model.productContentCode=content["ProductContentCode"];
         model.testCode=content["TestCode"];
         model.testTypeCode=content["TestTypeCode"];*/
      }
    } catch (e) {
      AppLogger.log(e.toString());
    }
    return model;
  }
}

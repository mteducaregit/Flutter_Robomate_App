import 'dart:convert';

import 'package:path/path.dart';
import 'package:robomate/helpers/app_common.dart';
import 'package:robomate/models/book_list_model.dart';
import 'package:robomate/models/chapter_activation_model.dart';
import 'package:robomate/models/chapter_module_model.dart';
import 'package:robomate/models/lecture_model.dart';
import 'package:robomate/models/product_content_details_model.dart';
import 'package:robomate/models/revision_model.dart';
import 'package:robomate/models/subject_test_summary_model.dart';
import 'package:robomate/models/test_model.dart';
import 'package:sqflite/sqflite.dart';
import '../../models/chapter_model.dart';
import '../../models/subject_list_model.dart';
import '../../models/subjective_answer_sheet_model.dart';
import '../../models/topic_model.dart';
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

      String jsonSampleData = '''
  [
    {
      "TimeTableId": "1",
      "AcademicYear": "2023",
      "LectureCode": "LEC001",
      "ClassRoomNo": "101",
      "SlotNo": "1",
      "StartTime": "2024-04-10 08:30",
      "StopTime": "2024-04-11 13:45",
      "SubjectCode": "MATH101",
      "SubjectName": "Mathematics",
      "SubjectDisplayName": "Math",
      "ChapterCode": "CH01",
      "ChapterName": "Algebra",
      "TopicCode": "TP01",
      "SubTopicCode": "ST01",
      "ModuleCode": "MOD001",
      "TeacherCode": "TCH001",
      "TeacherName": "John Doe",
      "LessonPlanVo": {
        "Title": "Lesson Plan Title",
        "Description": "Lesson Plan Description"
      },
      "IsReschedule": false,
      "RescheduleDate": null,
      "IsCancelled": false,
      "IsTest": false,
      "CancelledDate": null,
      "IsDeleted": false,
      "InTime": "08:50 AM",
      "OutTime": "10:40 AM",
      "Feedback": null,
      "CreatedOn": "2023-04-08",
      "selected": false,
      "arrChildList": null,
      "TotalActivity": 10,
      "ActivityCount": 5,
      "TestCategory": "Midterm",
      "AttendanceStatus": "Present",
      "Reason": null,
      "ScheduleId": "SCH001",
      "ScheduleDate": "2023-04-08",
      "ScheduleStatus": "Completed",
      "StatusCode": "SC001",
      "CenterCode": "CEN001",
      "BatchCode": "BAT001",
      "TestID": null,
      "OnlineAssignTestId": null,
      "OnlineStudentAssignmentId": null,
      "TestName": null,
      "Duration": null,
      "MaxMarks": null
    },
    {
      "TimeTableId": "2",
      "AcademicYear": "2023",
      "LectureCode": "LEC002",
      "ClassRoomNo": "102",
      "SlotNo": "2",
      "StartTime": "2024-04-10 08:30",
      "StopTime": "2024-04-11 13:45",
      "SubjectCode": "ENG101",
      "SubjectName": "English",
      "SubjectDisplayName": "Eng",
      "ChapterCode": "CH02",
      "ChapterName": "Grammar",
      "TopicCode": "TP02",
      "SubTopicCode": "ST02",
      "ModuleCode": "MOD002",
      "TeacherCode": "TCH002",
      "TeacherName": "Jane Smith",
      "LessonPlanVo": {
        "Title": "Lesson Plan Title 2",
        "Description": "Lesson Plan Description 2"
      },
      "IsReschedule": false,
      "RescheduleDate": null,
      "IsCancelled": false,
      "IsTest": false,
      "CancelledDate": null,
      "IsDeleted": false,
      "InTime": "10:35 AM",
      "OutTime": "12:25 PM",
      "Feedback": null,
      "CreatedOn": "2023-04-08",
      "selected": false,
      "arrChildList": null,
      "TotalActivity": 8,
      "ActivityCount": 4,
      "TestCategory": "Final",
      "AttendanceStatus": "Present",
      "Reason": null,
      "ScheduleId": "SCH002",
      "ScheduleDate": "2023-04-08",
      "ScheduleStatus": "Completed",
      "StatusCode": "SC002",
      "CenterCode": "CEN002",
      "BatchCode": "BAT002",
      "TestID": null,
      "OnlineAssignTestId": null,
      "OnlineStudentAssignmentId": null,
      "TestName": null,
      "Duration": null,
      "MaxMarks": null
    }
  ]
  ''';

      List<LectureModel> lectures = (jsonDecode(jsonSampleData) as List)
          .map((item) => LectureModel.fromJson(item))
          .toList();
      return lectures;

      /*   if (content != null) {
        return List<LectureModel>.from(
            content.map((x) => LectureModel.fromJson(x)));
      }*/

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
      String jsonSampleData = '''
  [
    {
      "TimeTableId": "1",
      "AcademicYear": "2023",
      "LectureCode": "LEC001",
      "ClassRoomNo": "101",
      "SlotNo": "1",
      "StartTime": "2024-04-10 08:30",
      "StopTime": "2024-04-11 13:45",
      "SubjectCode": "MATH101",
      "SubjectName": "Mathematics",
      "SubjectDisplayName": "Math",
      "ChapterCode": "CH01",
      "ChapterName": "Algebra",
      "TopicCode": "TP01",
      "SubTopicCode": "ST01",
      "ModuleCode": "MOD001",
      "TeacherCode": "TCH001",
      "TeacherName": "John Doe",
      "LessonPlanVo": {
        "Title": "Lesson Plan Title",
        "Description": "Lesson Plan Description"
      },
      "IsReschedule": false,
      "RescheduleDate": null,
      "IsCancelled": false,
      "IsTest": false,
      "CancelledDate": null,
      "IsDeleted": false,
      "InTime": "08:50 AM",
      "OutTime": "10:40 AM",
      "Feedback": null,
      "CreatedOn": "2023-04-08",
      "selected": false,
      "arrChildList": null,
      "TotalActivity": 10,
      "ActivityCount": 5,
      "TestCategory": "Midterm",
      "AttendanceStatus": "Present",
      "Reason": null,
      "ScheduleId": "SCH001",
      "ScheduleDate": "2023-04-08",
      "ScheduleStatus": "Completed",
      "StatusCode": "SC001",
      "CenterCode": "CEN001",
      "BatchCode": "BAT001",
      "TestID": null,
      "OnlineAssignTestId": null,
      "OnlineStudentAssignmentId": null,
      "TestName": null,
      "Duration": null,
      "MaxMarks": null
    },
    {
      "TimeTableId": "2",
      "AcademicYear": "2023",
      "LectureCode": "LEC002",
      "ClassRoomNo": "102",
      "SlotNo": "2",
      "StartTime": "2024-04-10 08:30",
      "StopTime": "2024-04-11 13:45",
      "SubjectCode": "ENG101",
      "SubjectName": "English",
      "SubjectDisplayName": "Eng",
      "ChapterCode": "CH02",
      "ChapterName": "Grammar",
      "TopicCode": "TP02",
      "SubTopicCode": "ST02",
      "ModuleCode": "MOD002",
      "TeacherCode": "TCH002",
      "TeacherName": "Jane Smith",
      "LessonPlanVo": {
        "Title": "Lesson Plan Title 2",
        "Description": "Lesson Plan Description 2"
      },
      "IsReschedule": false,
      "RescheduleDate": null,
      "IsCancelled": false,
      "IsTest": false,
      "CancelledDate": null,
      "IsDeleted": false,
      "InTime": "10:35 AM",
      "OutTime": "12:25 PM",
      "Feedback": null,
      "CreatedOn": "2023-04-08",
      "selected": false,
      "arrChildList": null,
      "TotalActivity": 8,
      "ActivityCount": 4,
      "TestCategory": "Final",
      "AttendanceStatus": "Present",
      "Reason": null,
      "ScheduleId": "SCH002",
      "ScheduleDate": "2023-04-08",
      "ScheduleStatus": "Completed",
      "StatusCode": "SC002",
      "CenterCode": "CEN002",
      "BatchCode": "BAT002",
      "TestID": null,
      "OnlineAssignTestId": null,
      "OnlineStudentAssignmentId": null,
      "TestName": null,
      "Duration": null,
      "MaxMarks": null
    }
  ]
  ''';

      if (content != null) {
        List<LectureModel> lectures = (jsonDecode(jsonSampleData) as List)
            .map((item) => LectureModel.fromJson(item))
            .toList();
        return lectures.elementAtOrNull(0);
        //   return LectureModel.fromJson(content[0]);
      } else {
        return null;
      }
    } catch (e) {}
  }

  static Future<void> insertStudentLectureAttendanceDetails(
      String lectureID,
      String userCode,
      String lectureDetailsCode,
      String status,
      String inTime,
      String outTime,
      String reasonCode,
      String reason,
      String createdOn,
      String centerCode,
      String batchCode,
      int sync) async {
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
}

import 'dart:collection';
import 'dart:convert';

import 'package:flutter/services.dart';
import 'package:robomate/helpers/app_common.dart';
import 'package:robomate/klt/features/dynamic_question/model/dynamic_questions_model.dart';
import 'package:mtcomman/models/dynamic_test_activity_model.dart';
import 'package:mtcomman/models/dynamic_test_tile_model.dart';
import 'package:mtcomman/models/questiom_image_model.dart';
import 'package:mtcomman/models/question_model.dart';
import 'package:robomate/storage/roboassess_db_manager.dart';
import 'package:robomate/utils/utils.dart';

import '../../klt/core/types/question_type.dart';
import 'package:mtcomman/models/dynamic_test_Individual_model.dart';
import 'package:mtcomman/models/dynamic_test_question_details_model.dart';
import 'package:mtcomman/models/dynamic_test_summary_model.dart';
import 'package:mtcomman/models/subject_list_model.dart';
import '../../storage/app_shared_pref.dart';
import '../../utils/base64_util.dart';
import '../../utils/enums/dynamic_test_filter.dart';
import '../../utils/keys.dart';
import '../../utils/roboassess_db_table_column.dart';
import 'package:mtcomman/utils/session_manager.dart';

class TestDBHelper {
  static bool   isEmpty(String? str) {
    return str == null || str.isEmpty;
  }

  static Future<bool> _isRecordExists(String table,
      {String? columnName, required String where}) async {
    RoboAssessDBManager db = await RoboAssessDBManager.getInstance();

    try {
      var count = await db. rawQueryRows("SELECT COUNT($columnName) FROM $table WHERE $where");
      var v = count?.first;
      return v?.values.first > 0;
    } catch (e) {
      return false;
    }
  }

  static Future insertDynamicTestTile({List<TestTileModel>? listOfTestTile}) async {
    try {
      RoboAssessDBManager db = await RoboAssessDBManager.getInstance();
    for( TestTileModel testVo in listOfTestTile??[]) {
  Map<String, dynamic> cv = {
    RoboAssessDBTableColumn.colDynamicTestOnlineStudentAssignmentId: testVo.onlineStudentAssignmentID,
    RoboAssessDBTableColumn.colDynamicTestTestId: testVo.testID,
    RoboAssessDBTableColumn.colDynamicTestOnlineAssignTestId: testVo.onlineStudentAssignmentID,
    RoboAssessDBTableColumn.colDynamicTestStudentUserCode: testVo.studentUserCode,
    RoboAssessDBTableColumn.colDynamicTestTestActualDuration: testVo.paperTotalDuration,
    RoboAssessDBTableColumn.colDynamicTestTestAttemptedDuration: testVo.testAttemptDuration,
    RoboAssessDBTableColumn.colDynamicTestTestTotalMarks: testVo.paperTotalMarks,
    RoboAssessDBTableColumn.colDynamicTestMarksObtained: testVo.obtainedMarks,
    RoboAssessDBTableColumn.colDynamicTestTotalQuestion: testVo.paperTotalQuestion,
    RoboAssessDBTableColumn.colDynamicTestSkipQuestionCount: testVo.skipQuestionCount,
    RoboAssessDBTableColumn.colDynamicTestRightAnswerCount: testVo.rightAnswerCount,
    RoboAssessDBTableColumn.colDynamicTestIncorrectAnswerCount: testVo.wrongAnswerCount,
    RoboAssessDBTableColumn.colDynamicTestTestAttemptedDate: testVo.testAttemptDate,
    RoboAssessDBTableColumn.colDynamicTestTestCompletedDate: testVo.testCompletedDate,
    RoboAssessDBTableColumn.colDynamicTestTestCode: testVo.testCode,
    RoboAssessDBTableColumn.colDynamicTestTestName: testVo.testName,
    RoboAssessDBTableColumn.colDynamicTestAssignTestDescription: testVo.instructions,
    RoboAssessDBTableColumn.colDynamicTestSubjectCode: testVo.subjectCode,
    RoboAssessDBTableColumn.colDynamicTestSubjectName: testVo.subjectName,
    RoboAssessDBTableColumn.colDynamicTestChapterCode: testVo.chapterCode,
    RoboAssessDBTableColumn.colDynamicTestTestAssignStartDate: testVo.testAssignStartDate,
    RoboAssessDBTableColumn.colDynamicTestStartDate: testVo.startDate,
    RoboAssessDBTableColumn.colDynamicTestStartTime: testVo.startTime,
    RoboAssessDBTableColumn.colDynamicTestTestAssignEndDate: testVo.testAssignSEndDate,
    RoboAssessDBTableColumn.colDynamicTestEndDate: testVo.endDate,
    RoboAssessDBTableColumn.colDynamicTestEndTime: testVo.endTime,
    RoboAssessDBTableColumn.colDynamicTestNoOfAttempt: testVo.noOfAttempts,
    RoboAssessDBTableColumn.colDynamicTestTestPaperId: testVo.testPaperID,
    RoboAssessDBTableColumn.colDynamicTestTestCategoryId: testVo.testCategoryCode,
    RoboAssessDBTableColumn.colDynamicTestTestCategoryName: testVo.categoryName,
    RoboAssessDBTableColumn.colDynamicTestPaperId: testVo.paperCode,
    RoboAssessDBTableColumn.colDynamicTestProductCode: testVo.productCode,
    RoboAssessDBTableColumn.colDynamicTestIsDemo: testVo.isDemo==true ? 1 : 0,
    RoboAssessDBTableColumn.colDynamicTestIsShowFeedback: testVo.showFeedback==true?1:0,
    RoboAssessDBTableColumn.colDynamicTestIsShowSolutionImmediate: testVo.showSolutionImmediate==true?1:0,
    RoboAssessDBTableColumn.colDynamicTestAppliedTemplate: testVo.appliedTemplate,
    RoboAssessDBTableColumn.colDynamicTestIsShowSolutionAfterTest: testVo.showSolutionAfterTest==true?1:0,
    RoboAssessDBTableColumn.colDynamicTestIsTestResume: testVo.isTestResume==true?1:0,
    RoboAssessDBTableColumn.colDynamicTestOnlineStudentAssignmentPaperId: testVo.onlineStudentAssignmentPaperId,
    RoboAssessDBTableColumn.colDynamicTestActive: testVo.isActive==true?1:0,
    RoboAssessDBTableColumn.colDynamicTestLastAttemptNumber: testVo.lastAttemptNumber,
    RoboAssessDBTableColumn.colDynamicTestSolutionActive: testVo.solutionActive==true?1:0,
    RoboAssessDBTableColumn.colDynamicTestFirstAttempt: testVo.firstAttempt,
    RoboAssessDBTableColumn.colDynamicTestLastAttempt: testVo.lastAttempt,
    RoboAssessDBTableColumn.colDynamicTestBestAttempt: testVo.bestAttempt,
    RoboAssessDBTableColumn.colDynamicTestIsDeleted: testVo.isDeleted==true?1:0,
    RoboAssessDBTableColumn.colDynamicIsShowOmr: testVo.isShowEOMR,
    RoboAssessDBTableColumn.colDynamicIsShowQuestionSinglePage:testVo.isShowQuestionInSinglePage ,
    RoboAssessDBTableColumn.colDynamicIsQuestionRandom: testVo.isRandom==true ? 1 : 0,
  };
  String whereClause = "${RoboAssessDBTableColumn
      .colDynamicTestOnlineStudentAssignmentId}= '${testVo
      .onlineStudentAssignmentID}'";
  bool isAvailable = await _isRecordExists(
      RoboAssessDBTableColumn.tableDynamicTest,
      columnName: RoboAssessDBTableColumn
          .colDynamicTestOnlineStudentAssignmentId,
      where: whereClause);

  if (!isAvailable) {
    await db.insertWithConfig(
      RoboAssessDBTableColumn.tableDynamicTest,
      cv,
    );
  } else {
    await db.updateWithConfig(
      RoboAssessDBTableColumn.tableDynamicTest,
      cv,
      whereClause,
    );
  }
}
    } catch (e) {
AppLogger.log("error in insertDynamicTestTile"+e.toString());
    }
  }

  static Future<List<SubjectListModel>?> getDynamicSubjectList(
      {productCode, userCode}) async {
    RoboAssessDBManager db = await RoboAssessDBManager.getInstance();
    String query = '''
    SELECT ${RoboAssessDBTableColumn.colDynamicTestSubjectCode}, ${RoboAssessDBTableColumn.colDynamicTestSubjectName}
    FROM ${RoboAssessDBTableColumn.tableDynamicTest}
    WHERE ${RoboAssessDBTableColumn.colDynamicTestProductCode} = '$productCode' AND
          ${RoboAssessDBTableColumn.colDynamicTestIsDeleted} = 0 AND
          ${RoboAssessDBTableColumn.colDynamicTestStudentUserCode} = '$userCode'
    GROUP BY ${RoboAssessDBTableColumn.colDynamicTestSubjectCode};
  ''';
    var contentList = await db.rawQueryRows(query);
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
    return [];
  }

  static Future<double> getPercentageCovered(
      {String? subjectCode, String? userCode}) async {
    double percentCount = 0;
    RoboAssessDBManager db = await RoboAssessDBManager.getInstance();

    String query =
        "select  SUM(CASE WHEN c.ContentTypeCode = '01'  or c.ContentTypeCode = '09'   or c.ContentTypeCode = '10'   or c.ContentTypeCode = '11' THEN 1 else 0 end) 'AV Lecture',  SUM( CASE WHEN c.ContentTypeCode = '02'  or c.ContentTypeCode = '04' or c.ContentTypeCode = '05'  or c.ContentTypeCode = '06' or c.ContentTypeCode = '12' THEN 1 else 0 end) 'EOM',  count(s.ProductContentCode) , count(t.ProductContentCode) from ContentStructure  c   left outer join StudentContentActivitySummaryDetails s on c.ProductContentCode = s.ProductContentCode and s.studentusercode = '$userCode' left outer join TestScoreSummaryDetails t on c.ProductContentCode =  t.ProductContentCode  and t.TestTotalMarks is not null  and t.studentusercode = '${userCode ?? ""}' where c.SubjectCode ='${subjectCode ?? ""}' and c.ContentTypeCode in('01','02','04','05','06','09','10','11','12') ";

    final contentList = await db.rawQueryRows(query);
    if (contentList?.isNotEmpty == true) {
      var content = contentList?.first;
      int avCount = content?["avCount"];
      int testCount = content?["testCount"];
      int avViwedCount = content?["avViewedCount"];
      int textViewCount = content?["textViewCount"];
      double totalContents = avCount.toDouble() + testCount.toDouble();
      double viewedCount = avViwedCount.toDouble() + textViewCount.toDouble();
      percentCount = (viewedCount / totalContents) * 100;
    }
    return percentCount;
  }

  static Future<List<TestTileModel>?> getDynamicTestList(
      {userCode,
      subjectCode,
      productCode,
      fromDate,
      toDate,
      category,
      today}) async {

    RoboAssessDBManager db = await RoboAssessDBManager.getInstance();
    try {
    String categoryFilter = "";
    if (category.contains(DynamicTestFilter.ALL.getString) ||
        category.isEmpty) {
      categoryFilter = "";
    } else {
      if (category.contains(DynamicTestFilter.ATTEMPTED.getString) &&
          category.contains(DynamicTestFilter.UNATTEMPTED.getString)) {
        categoryFilter = "";
      } else {
        if (category.contains(DynamicTestFilter.ATTEMPTED.getString)) {
          categoryFilter +=
              "${RoboAssessDBTableColumn.colDynamicTestLastAttemptNumber} != 0 AND ";
        } else if (category.contains(DynamicTestFilter.UNATTEMPTED.getString)) {
          categoryFilter +=
              "${RoboAssessDBTableColumn.colDynamicTestLastAttemptNumber} = 0 AND ";
        }
      }

      if (!(category.contains(DynamicTestFilter.OBJECTIVE.toString()) &&
          category.contains(DynamicTestFilter.SUBJECTIVE.toString()))) {
        if (category.contains(DynamicTestFilter.OBJECTIVE.toString())) {
          categoryFilter +=
              "${RoboAssessDBTableColumn.colDynamicTestTestCategoryId} = '4' AND ";
        }
        if (category.contains(DynamicTestFilter.SUBJECTIVE.toString())) {
          categoryFilter +=
              "${RoboAssessDBTableColumn.colDynamicTestTestCategoryId} = '3' AND ";
        }
      }
    }

    String dateFilter = "";
    if (!isEmpty(fromDate) && !isEmpty(toDate)) {
      dateFilter =
          "((TestAssignStartDate between '$fromDate' and '$toDate') OR (TestAssignEndDate between '$fromDate' and '$toDate')) AND ";
    }

    String query =
        "select * from (  select test1.* from (  SELECT * FROM DynamicTestDetails  where TestAssignEndDate >= '$today' and NoOfAttempt <> LastAttemptNumber order by TestAssignEndDate DESC) as test1  union all  select test2.* from (  SELECT * FROM DynamicTestDetails  where TestAssignEndDate >= '$today' and NoOfAttempt = LastAttemptNumber order by TestAssignEndDate DESC) as test2  union all  select test3.* from (  SELECT * FROM DynamicTestDetails   where TestAssignEndDate <= '$today' order by TestAssignStartDate DESC ) as test3)  WHERE $categoryFilter$dateFilter${RoboAssessDBTableColumn.colDynamicTestStudentUserCode} =  '$userCode' AND ${RoboAssessDBTableColumn.colDynamicTestSubjectCode} =  '$subjectCode' AND ${RoboAssessDBTableColumn.colDynamicTestProductCode} =  '$productCode' AND ${RoboAssessDBTableColumn.colDynamicTestIsDeleted} = 0 ";
    var subjectWiseTest = await db.rawQueryRows(query);
    if (subjectWiseTest != null) {
        return List<TestTileModel>.from(
            subjectWiseTest.map((x) => TestTileModel.fromMap(x)));
    }
    }catch(e)
    {

    }
    return [];
  }

  static  Future<bool> getIsReportSolutionView({ required int onlineStudentAssignmentID, required String reportType})
 async{
  bool isView=false;

  RoboAssessDBManager db = await RoboAssessDBManager.getInstance();

  if (reportType.equalsIgnoreCase("viewsolution")) {
    reportType = RoboAssessDBTableColumn.colDynamicIsViewSolution;
  } else if (reportType.equalsIgnoreCase("viewdiagnostic")) {
    reportType = RoboAssessDBTableColumn.colDynamicIsViewDiagnostic;
  } else if (reportType.equalsIgnoreCase("email")) {
    reportType = RoboAssessDBTableColumn.colDynamicIsEmailDiagnostic;
  } else if (reportType.equalsIgnoreCase("download")) {
    reportType = RoboAssessDBTableColumn.colDynamicIsDownloadDiagnostic;
  } else if (reportType.equalsIgnoreCase("view")) {
    reportType = RoboAssessDBTableColumn.colDynamicIsViewReport;
  }
 try {
   String query = "Select $reportType from ${RoboAssessDBTableColumn
       .tableDynamicTest} WHERE ${RoboAssessDBTableColumn
       .colDynamicTestSummeryStudentAssignmentId} =  $onlineStudentAssignmentID ";
   var contentList = await db.rawQueryRows(query);
   isView= contentList?.first.containsValue(1) == true ? true :false;

 }catch(e)
   {
     AppLogger.log("error in  getIsReportSolutionView : ${e}") ;
   }

   return isView;
}

   static Future<String>
   setAnyExistingData({ required Map<String,dynamic> data, required String deviceCode, required bool isShowQuestionInSinglePage})
   async{
     RoboAssessDBManager db = await RoboAssessDBManager.getInstance();


     String deviceUniqueIdForTestStartedOnAnotherDevice = "";
     bool isTestStartedOnAnotherDevice = false;
     bool isShowQuestionInSinglePage = false; // Adjust this based on your requirement

     DynamicTestSummaryModel model = DynamicTestSummaryModel();

   if (data["OTSA"] != null) {
     Map<String, dynamic> otsaData = data["OTSA"];
     if (otsaData.containsKey("OnlineStudentAssignmentId")) {
       model.onlineStudentAssignmentId = otsaData["OnlineStudentAssignmentId"];
     }
     if (otsaData.containsKey("TestId")) {
       model.testId = otsaData["TestId"];
     }
     if (otsaData.containsKey("TestCode")) {
       model.testCode = otsaData["TestCode"];
     }
     if (otsaData.containsKey("testName")) {
       model.testName = otsaData["testName"];
     }
     if (otsaData.containsKey("OnlineAssignTestId")) {
       model.onlineAssignTestId = otsaData["OnlineAssignTestId"]!=null ? ( otsaData["OnlineAssignTestId"].toString()) : null;
     }
     if (otsaData.containsKey("StudentUserCode")) {
       model.studentUserCode = otsaData["StudentUserCode"];
     }
     if (otsaData.containsKey("ProductCode")) {
       model.productCode = otsaData["ProductCode"];
     }
     if (otsaData.containsKey("TestActualDuration")) {
       model.testActualDuration = otsaData["TestActualDuration"]!=null ? ( otsaData["TestActualDuration"].toString()) : null;
     }
     if (otsaData.containsKey("TestTotalMarks")) {
       model.testTotalMarks =otsaData["TestTotalMarks"]!=null ? ( otsaData["TestTotalMarks"].toString()) : null;
     }
     if (otsaData.containsKey("TotalQuestion")) {
       model.totalQuestion =otsaData["TotalQuestion"]!=null ? ( otsaData["TotalQuestion"].toString()) : null;
     }
     if (otsaData.containsKey("FirstAttemptMarks")) {
       model.firstAttemptMarks = otsaData["FirstAttemptMarks"]!=null ? ( otsaData["FirstAttemptMarks"].toString()) : null;
     }
     if (otsaData.containsKey("LastAttemptMarks")) {
       model.lastAttemptMarks =  otsaData["LastAttemptMarks"]!=null ? ( otsaData["LastAttemptMarks"].toString()) : null;
     }
     if (otsaData.containsKey("BestAttemptMarks")) {
       model.bestAttemptMarks = otsaData["BestAttemptMarks"]!=null ? ( otsaData["BestAttemptMarks"].toString()) : null;
     }
     if (otsaData.containsKey("BestAttemptNumber")) {
       model.bestAttemptNumber = otsaData["BestAttemptNumber"]!=null ? ( otsaData["BestAttemptNumber"].toString()) : null;
     }
     if (otsaData.containsKey("NoOfAttempt")) {
       model.noOfAttempt =  otsaData["NoOfAttempt"]!=null ? ( otsaData["NoOfAttempt"].toString()) : null;
     }
   }

   List<DynamicTestIndividualModel> individualList = [];
   if (data["OTSAP"] != null) {
     List<dynamic> otsapData = data["OTSAP"];
     for (var item in otsapData) {
       Map<String, dynamic> objData = item;
       DynamicTestIndividualModel individualVo = DynamicTestIndividualModel();
       individualVo.isSynced = false;
       individualVo.isShowQuestionInSinglePage = isShowQuestionInSinglePage;
       if (objData.containsKey("DeviceUniqueID")) {
         individualVo.deviceUniqueID = objData["DeviceUniqueID"];
       }
       if (objData.containsKey("OnlineStudentAssignmentPaperID")) {
         individualVo.onlineStudentAssignmentPaperID =
         objData["OnlineStudentAssignmentPaperID"];
       }
       if (objData.containsKey("OnlineStudentAssignmentId")) {
         individualVo.onlineStudentAssignmentID =
         objData["OnlineStudentAssignmentId"];
       }
       if (objData.containsKey("TestPaperId")) {
         individualVo.testPaperId = objData["TestPaperId"];
       }
       if (objData.containsKey("AttemptNumber")) {
         individualVo.attemptNumber = objData["AttemptNumber"];
       }
       if (objData.containsKey("TotalMarks")) {
         individualVo.totalMarks = objData["TotalMarks"].toDouble();
       }
       if (objData.containsKey("MarksObtained")) {
         individualVo.marksObtained = objData["MarksObtained"].toDouble();
       }
       if (objData.containsKey("TotalQuestion")) {
         individualVo.totalQuestion = objData["TotalQuestion"];
       }
       if (objData.containsKey("SkipQuestionCount")) {
         individualVo.skipQuestionCount = objData["SkipQuestionCount"];
       }
       if (objData.containsKey("RightAnswerCount")) {
         individualVo.rightAnswerCount = objData["RightAnswerCount"];
       }
       if (objData.containsKey("WrongAnswerCount")) {
         individualVo.wrongAnswerCount = objData["WrongAnswerCount"];
       }
       if (objData.containsKey("AttemptedDate")) {
         individualVo.attemptedDate = objData["AttemptedDate"];
       }
       if (objData.containsKey("CompletedDate")) {
         individualVo.completedDate = objData["CompletedDate"];
       }
       if (objData.containsKey("IsSolutionViewed")) {
         individualVo.isSolutionViewed = objData["IsSolutionViewed"];
       }
       if (objData.containsKey("IsTestSubmitted")) {
         bool isTestCompleted = objData["IsTestSubmitted"];
         individualVo.isTestSubmitted = isTestCompleted;
         deviceUniqueIdForTestStartedOnAnotherDevice =
         individualVo.deviceUniqueID!;
         if (!isTestCompleted) {
           if (deviceUniqueIdForTestStartedOnAnotherDevice.isEmpty) {
             deviceUniqueIdForTestStartedOnAnotherDevice = "WEB";
             isTestStartedOnAnotherDevice = true;
           } else {
             List<String> strArr = deviceUniqueIdForTestStartedOnAnotherDevice
                 .split("_");
             if (strArr.isNotEmpty && strArr.length > 1) {
               String uniqueDeviceIDFromServer = strArr[1];
               if (deviceCode == uniqueDeviceIDFromServer) {
                 isTestStartedOnAnotherDevice = false;
               } else {
                 isTestStartedOnAnotherDevice = true;
               }
             } else {
               isTestStartedOnAnotherDevice = true;
             }
           }
         } else {
           individualVo.isSynced = true;
         }
       }
       if (objData.containsKey("TestTime")) {
         individualVo.testTime = objData["TestTime"];
       }
       if (objData.containsKey("TotalTimeConsume")) {
         individualVo.totalTimeConsume = objData["TotalTimeConsume"];
       }
       if (objData.containsKey("IsAutoSubmitted")) {
         individualVo.isAutoSubmitted =
         objData["IsAutoSubmitted"] == 0 ? false : true;
       }
       if (objData.containsKey("QuestionSequence")) {
         individualVo.randomSequence = objData["QuestionSequence"];
       }
       if (!isTestStartedOnAnotherDevice) {
         individualList.add(individualVo);
       }
     }
   }

   List<DynamicTestQuestionDetailModel> questionList = [];
   if (data["OTSAPD"] != null) {
     List<dynamic> otsapdData = data["OTSAPD"];
     for (var item in otsapdData) {
       Map<String, dynamic> objData = item;
       DynamicTestQuestionDetailModel questionDetailVo = DynamicTestQuestionDetailModel();
       if (objData.containsKey("DeviceUniqueID")) {
         questionDetailVo.deviceUniqueID = objData["DeviceUniqueID"];
       }
       if (objData.containsKey("OnlineStudentAssignmentPaperID")) {
         questionDetailVo.onlineStudentAssignmentPaperID =
         objData["OnlineStudentAssignmentPaperID"];
       }
       if (objData.containsKey("PaperQuestionId")) {
         questionDetailVo.paperQuestionId = objData["PaperQuestionId"];
       }
       if (objData.containsKey("PaperId")) {
         questionDetailVo.paperId = objData["PaperId"];
       }
       if (objData.containsKey("PaperSectionId")) {
         questionDetailVo.paperSectionId = objData["PaperSectionId"];
       }
       if (objData.containsKey("QuestionId")) {
         questionDetailVo.questionId = objData["QuestionId"];
       }
       if (objData.containsKey("StudentAnswer")) {
         questionDetailVo.studentAnswer = objData["StudentAnswer"];
       }
       if (objData.containsKey("AnswerSelected")) {
         questionDetailVo.answerSelected = objData["AnswerSelected"];
       }
       if (objData.containsKey("timespent")) {
         questionDetailVo.timeSpent = objData["timespent"];
       }
       if (objData.containsKey("IsQuestionSkipped")) {
         questionDetailVo.isQuestionSkipped = objData["IsQuestionSkipped"];
       }
       if (objData.containsKey("AttemptedAnswer")) {
         questionDetailVo.attemptedAnswer = objData["AttemptedAnswer"];
       }
       if (objData.containsKey("IsAnsweredCorrect")) {
         questionDetailVo.isAnsweredCorrect = objData["IsAnsweredCorrect"];
       }
       if (objData.containsKey("QuestionMarks")) {
         questionDetailVo.questionMarks = objData["QuestionMarks"].toDouble();
       }
       if (objData.containsKey("QuestionMarksObtained")) {
         questionDetailVo.questionMarksObtained =
             objData["QuestionMarksObtained"].toDouble();
       }
       if (objData.containsKey("IsTextualSolnViewed")) {
         questionDetailVo.isTextualSolnViewed = objData["IsTextualSolnViewed"];
       }
       if (objData.containsKey("IsAVSolnViewed")) {
         questionDetailVo.isAVSolnViewed = objData["IsAVSolnViewed"];
       }
       if (objData.containsKey("IsTATSolnViewed")) {
         questionDetailVo.isTATSolnViewed = objData["IsTATSolnViewed"];
       }
       if (objData.containsKey("IsQuestonSubmitted")) {
         questionDetailVo.isQuestonSubmitted = objData["IsQuestonSubmitted"];
       }
       if (objData.containsKey("CorrectToIncorrect")) {
         questionDetailVo.correctToIncorrect = objData["CorrectToIncorrect"];
       }
       if (objData.containsKey("IncorrectToCorrect")) {
         questionDetailVo.incorrectToCorrect = objData["IncorrectToCorrect"];
       }
       if (objData.containsKey("IncorrectToIncorrect")) {
         questionDetailVo.incorrectToIncorrect =
         objData["IncorrectToIncorrect"];
       }
       if (objData.containsKey("CorrectToUnanswered")) {
         questionDetailVo.correctToUnanswered = objData["CorrectToUnanswered"];
       }
       if (objData.containsKey("InCorrectToUnanswered")) {
         questionDetailVo.inCorrectToUnanswered =
         objData["InCorrectToUnanswered"];
       }
       if (objData.containsKey("MarkforReview")) {
         questionDetailVo.markforReview = objData["MarkforReview"];
       }
       if (objData.containsKey("AnsweredMarkedforReview")) {
         questionDetailVo.answeredMarkedforReview =
         objData["AnsweredMarkedforReview"];
       }
       if (objData.containsKey("BonusMark")) {
         questionDetailVo.bonusMark = objData["BonusMark"].toDouble();
       }
       questionList.add(questionDetailVo);
     }
   }


   await insertDynamicTestData(model, individualList, questionList);
     return deviceUniqueIdForTestStartedOnAnotherDevice;
  }
  static Future<void> insertDynamicTestData(DynamicTestSummaryModel questionDetailModel ,List<DynamicTestIndividualModel?> individualList, List<DynamicTestQuestionDetailModel> questionList )  async{

        await insertDynamicTestIndividualResults(individualList);
        await insertDynamicTestResults(questionList);
        await insertDynamicTestSummaryResults(questionDetailModel);

  }

  static Future<void> insertDynamicTestIndividualResults( List<DynamicTestIndividualModel?> individualList)
  async{
    RoboAssessDBManager db = await RoboAssessDBManager.getInstance();

     try
         {
for (DynamicTestIndividualModel? individualModel in individualList) {
  Map<String, dynamic> cv =
  {
    "DeviceUniqueID": individualModel?.deviceUniqueID,
    "OnlineStudentAssignmentPaperId": individualModel?.onlineStudentAssignmentPaperID,
    "OnlineStudentAssignmentId": individualModel?.onlineStudentAssignmentID,
    "TestPaperId": individualModel?.testPaperId,
    "AttemptNumber": individualModel?.attemptNumber,
    "TotalMarks": individualModel?.totalMarks,
    "MarksObtained": individualModel?.marksObtained,
    "TotalQuestion": individualModel?.totalQuestion,
    "SkipQuestionCount": individualModel?.skipQuestionCount,
    "RightAnswerCount": individualModel?.rightAnswerCount,
    "WrongAnswerCount": individualModel?.wrongAnswerCount,
    "AttemptedDate": individualModel?.attemptedDate,
    "CompletedDate": individualModel?.completedDate,
    "IsSolutionViewed": individualModel?.isSolutionViewed == true ? 1 : 0,
    "IsTestSubmitted": individualModel?.isTestSubmitted == true ? 1 : 0,
    "TestTime": individualModel?.testTime,
    "TotalTimeConsume": individualModel?.totalTimeConsume,
    "IsSync": individualModel?.isSynced == true ? 1 : 0,
    "IsAutoSubmitted": individualModel?.isAutoSubmitted == true ? 1 : 0,
    "IsShowQuestionInSinglePage": individualModel?.isShowQuestionInSinglePage ==
        true ? 1 : 0
  };
   String whereClause="${RoboAssessDBTableColumn
       .colDynamicTestIndividualStudentAssignmentPaperId}= '${individualModel?.onlineStudentAssignmentPaperID}' " ;

  bool isAvailable = await _isRecordExists(
      RoboAssessDBTableColumn.tableDynamicTestIndividualDetails,
      columnName: RoboAssessDBTableColumn
          .colDynamicTestIndividualStudentAssignmentPaperId,
      where: whereClause);



  if (!isAvailable) {
    await db.insertWithConfig(
      RoboAssessDBTableColumn.tableDynamicTestIndividualDetails,
      cv,
    );
  } else {
    await db.updateWithConfig(
      RoboAssessDBTableColumn.tableDynamicTestIndividualDetails,
      cv,
      whereClause,
    );
  }

  if(!(individualModel?.isTestSubmitted==true) && !(individualModel?.randomSequence?.isEmpty==true))
    {
List<String>? arrQuestionSeq=individualModel?.randomSequence?.split(",");

List<QuestionModel>  questionVOs=[];
for(String str in arrQuestionSeq??[])
  {
    QuestionModel question =QuestionModel();
    question.questionCode= str;
    questionVOs.add(question);
  }
   await manipulateDynamicTestRandomSeqData(questionVOs,individualModel?.onlineStudentAssignmentID??0,true);

    }

}
         }catch(e)
    {

    }


  }
  static Future<void> insertDynamicTestResults(List<DynamicTestQuestionDetailModel> questionDetailVo)
  async{
    RoboAssessDBManager db = await RoboAssessDBManager.getInstance();


     for (DynamicTestQuestionDetailModel model in questionDetailVo)
       {
          try {
            Map<String, dynamic> cv =
            {
              "DeviceUniqueID": model.deviceUniqueID,
              "OnlineStudentAssignmentPaperId": model
                  .onlineStudentAssignmentPaperID,
              "PaperQuestionId": model.paperQuestionId,
              "PaperId": model.paperId,
              "TimeSpent": model.timeSpent,
              "PaperSectionId": model.paperSectionId,
              "QuestionId": model.questionId,
              "StudentAnswer": model.studentAnswer,
              "AnswerSelected": model.answerSelected,
              "IsQuestionSkipped": model.studentAnswer?.isEmpty == true ? model
                  .isQuestionSkipped == true ? 1 : 0 : 0,
              "AttemptedAnswer": model.attemptedAnswer,
              "IsAnsweredCorrect": model.isAnsweredCorrect == true ? 1 : 0,
              "QuestionMarks": model.questionMarks,
              "QuestionMarksObtained": model.questionMarksObtained,
              "IsTextualSolnViewed": model.isTATSolnViewed,


              "IsAVSolnViewed": model.isAVSolnViewed == true ? 1 : 0,
              "IsTATSolnViewed": model.isTATSolnViewed == true ? 1 : 0,
              "IsQuestonSubmitted": model.isQuestonSubmitted == true ? 1 : 0,

              "CorrectToIncorrect": model.correctToIncorrect,
              "IncorrectToCorrect": model.incorrectToCorrect,
              "IncorrectToIncorrect": model.incorrectToIncorrect,
              "CorrectToUnanswered": model.correctToUnanswered,

              "InCorrectToUnanswered": model.inCorrectToUnanswered,
              "MarkforReview": model.markforReview,
              "AnsweredMarkedforReview": model.answeredMarkedforReview,
              "BonusMark": model.bonusMark,
            };

            String whereClause = "${RoboAssessDBTableColumn
                .colDynamicTestQuestionQuestionId}= '${model
                .questionId}' AND ${RoboAssessDBTableColumn
                .colDynamicTestQuestionStudentAssignmentPaperId} = '${model
                .onlineStudentAssignmentPaperID}'";

            bool isAvailable = await _isRecordExists(
                RoboAssessDBTableColumn.tableDynamicTestQuestionDetails,
                columnName: RoboAssessDBTableColumn
                    .colDynamicTestQuestionQuestionId,
                where: whereClause);


            if (!isAvailable) {
              await db.insertWithConfig(
                RoboAssessDBTableColumn.tableDynamicTestQuestionDetails,
                cv,
              );
            } else {
              await db.updateWithConfig(
                RoboAssessDBTableColumn.tableDynamicTestQuestionDetails,
                cv,
                whereClause,
              );
            }
          }catch(e){
      AppLogger.log(e.toString());
    }
       }

  }
  static  Future<void> insertDynamicTestSummaryResults(DynamicTestSummaryModel questionDetailModel)
  async{
    RoboAssessDBManager db = await RoboAssessDBManager.getInstance();
    try {
      Map<String, dynamic> cv =
      {
        "OnlineStudentAssignmentId": questionDetailModel.onlineStudentAssignmentId,
        "TestId": questionDetailModel
            .testId,
        "TestCode": questionDetailModel.testCode,
        "TestName": questionDetailModel.testName,
        "OnlineAssignTestId": questionDetailModel.onlineAssignTestId,
        "StudentUserCode": questionDetailModel.studentUserCode,
        "ProductCode": questionDetailModel.productCode,
        "TestActualDuration": questionDetailModel.testActualDuration,
        "TestTotalMarks": questionDetailModel.testTotalMarks,
        "TotalQuestion": questionDetailModel.totalQuestion,
        "FirstAttemptMarks": questionDetailModel.firstAttemptMarks,
        "LastAttemptMarks": questionDetailModel.lastAttemptMarks ,
        "BestAttemptMarks": questionDetailModel.bestAttemptMarks,
        "BestAttemptNumber": questionDetailModel.bestAttemptNumber,
        "AttemptCount": questionDetailModel.noOfAttempt,

      };

      String whereClause = "${RoboAssessDBTableColumn
          .colDynamicTestSummeryStudentAssignmentId}= ${questionDetailModel
          .onlineStudentAssignmentId}";

      bool isAvailable = await _isRecordExists(
          RoboAssessDBTableColumn.tableDynamicTestSummeryDetails,
          columnName: RoboAssessDBTableColumn
              .colDynamicTestSummeryStudentAssignmentId,
          where: whereClause);


      if (!isAvailable) {
        await db.insertWithConfig(
          RoboAssessDBTableColumn.tableDynamicTestSummeryDetails,
          cv,
        );
      } else {
        await db.updateWithConfig(
          RoboAssessDBTableColumn.tableDynamicTestSummeryDetails,
          cv,
          whereClause,
        );
      }
    }catch(e)
    {

    }

  }
  static  Future<void> manipulateDynamicTestRandomSeqData(List<QuestionModel> questionList , int onlineStudentAssignmentID, bool isClear)
   async{

     RoboAssessDBManager db = await RoboAssessDBManager.getInstance();

     if(isClear)
  {
    String query = "DELETE FROM  ${RoboAssessDBTableColumn.tableDynamicTestRandomSequence } WHERE ${RoboAssessDBTableColumn.colDynamicTestRandomSequenceOnlineUserAssignmentId}  = ${onlineStudentAssignmentID }";

    await db.rawQueryRows(query);

  }

for(  int  i =0;i<questionList.length;i++)
  {
     try {
       Map<String, dynamic> cv =
       {
         "RandomSeqUserAssignmentID": onlineStudentAssignmentID,
         "RandomSeqQuestionID": questionList[i].questionCode,
         "RandomSeqNo": i + 1,
       };
       String whereClause = "${RoboAssessDBTableColumn
           .colDynamicTestRandomSequenceOnlineUserAssignmentId}= ${onlineStudentAssignmentID} AND ${RoboAssessDBTableColumn
           .colDynamicTestRandomSequenceQuestionId}= '${questionList[i]
           .questionCode}' ";


       bool isAvailable = await _isRecordExists(
           RoboAssessDBTableColumn.tableDynamicTestRandomSequence,
           columnName: RoboAssessDBTableColumn
               .colDynamicTestRandomSequenceOnlineUserAssignmentId,
           where: whereClause);


       if (!isAvailable) {
         await db.insertWithConfig(
           RoboAssessDBTableColumn.tableDynamicTestRandomSequence,
           cv,
         );
       } else {
         await db.updateWithConfig(
           RoboAssessDBTableColumn.tableDynamicTestRandomSequence,
           cv,
           whereClause,
         );
       }
     }catch(e)
     {

     }
  }



  }

  static Future<String> setUserTestQuestionData({ required Map<String,dynamic> data ,String? testCode,int? onlineStudentAssignmentID,bool? isQuestionRandom }) async {
    List<QuestionModel> questionList=[];
    List<QuestionImageModel> questionImageList=[];
    String pdfUrl="";
    try{
      if(data.containsKey("TestPaperURL")) {
        pdfUrl = data["TestPaperURL"];
      }


      if(data.containsKey("qadd")) {
        try{
      //  List<Map<String, dynamic>> qaddData = data["qadd"];
        List<Map<String, dynamic>> qaddData = List<Map<String, dynamic>>.from(
            data["qadd"]?.map((item) => Map<String, dynamic>.from(item)) ?? []
        );
        for (var json in qaddData) {
          try{
          QuestionModel questionModel = QuestionModel();

          if (json.containsKey("QuestionCode")) {
            questionModel.questionCode = json["QuestionCode"];
          }

          if (json.containsKey("HasOptionalQuestions")) {
            questionModel.hasOptionalQuestion =
            json.containsKey("HasOptionalQuestions") == true ? 1 : 0;
          }
          if (json.containsKey("MaxAnswerallow")) {
            questionModel.maxAnswers = json["MaxAnswerallow"];
          }
          if (json.containsKey("QuestionID")) {
            questionModel.questionId = json["QuestionID"];
          }

          if (json.containsKey("PaperQuestionID")) {
            questionModel.paperQuestionId = json["PaperQuestionID"];
          }

          if (json.containsKey("IncorrectMark")) {
            questionModel.wrongAns = json["IncorrectMark"].toString();
          }
          if (json.containsKey("CorrectMark")) {
            questionModel.rightAns = json["CorrectMark"].toString();
          }

          if (json.containsKey("QuestionTypeCode")) {
            questionModel.questionType = json["QuestionTypeCode"].toString();
          }

          if (json.containsKey('Options')) {
            var objQuestionOption = json['Options'];
            try {
              if (objQuestionOption.containsKey('OptionItems')) {
                var arrQuestionOption = objQuestionOption['OptionItems'];
                for (int j = 0; j < arrQuestionOption.length; j++) {
                  var objOption = arrQuestionOption[j];
                  int id = int.parse(objOption['Id'].toString());
                  switch (id) {
                    case 1:
                      if (objOption.containsKey('Value')) {
                        questionModel.option1 = objOption['Value'];
                      }
                      break;
                    case 2:
                      if (objOption.containsKey('Value')) {
                        questionModel.option2 = objOption['Value'];
                      }
                      break;
                    case 3:
                      if (objOption.containsKey('Value')) {
                        questionModel.option3 = objOption['Value'];
                      }
                      break;
                    case 4:
                      if (objOption.containsKey('Value')) {
                        questionModel.option4 = objOption['Value'];
                      }
                      break;
                    case 5:
                      if (objOption.containsKey('Value')) {
                        questionModel.option5 = objOption['Value'];
                      }
                      break;
                    case 6:
                      if (objOption.containsKey('Value')) {
                        questionModel.option6 = objOption['Value'];
                      }
                      break;
                  }
                }
              }
            } catch (e) {
              print(e.toString());
            }
          }

          if (json.containsKey('SkipMark')) {
            questionModel.skipMarks = json['SkipMark'].toString();
          }
          if (json.containsKey('QuestionText')) {
            questionModel.questionText = json['QuestionText'];
          }
          if (json.containsKey('Explanation')) {
            questionModel.explanation = json['Explanation'];
          }
          if (json.containsKey('IsAVSolution')) {
            questionModel.isAVSolnViewed = json['IsAVSolution'];
          }
          if (json.containsKey('IsTextSolution')) {
            questionModel.isTextualExpl = json['IsTextSolution'];
          }
          if (json.containsKey('Answer')) {
            if (questionModel.questionType == "QTY003") {
              String answer = json['Answer'];
              if (answer.isNotEmpty) {
                String sortedAnswer = Utils.generateSortedAnswer(answer);
                questionModel.answerText = sortedAnswer;
              }
            } else {
              questionModel.answerText = json['Answer'];
            }
          }
          if (json.containsKey('ProductContentCodeAV')) {
            questionModel.productContentCodeAV = json['ProductContentCodeAV'];
          }
          if (json.containsKey('ProductContentCodeTAT')) {
            questionModel.productContentCodeTAT = json['ProductContentCodeTAT'];
          }
          if (json.containsKey('StartTime')) {
            questionModel.startTime = json['StartTime'];
          }
          if (json.containsKey('EndTime')) {
            questionModel.endTime = json['EndTime'];
          }
          if (json.containsKey('ParagraphText')) {
            questionModel.paragraphText = json['ParagraphText'];
          }
          if (json.containsKey('ParagraphCode')) {
            questionModel.paragraphCode = json['ParagraphCode'];
          } else {
            questionModel.paragraphCode = '';
          }
          if (json.containsKey('Direction')) {
            questionModel.instructions = json['Direction'];
          }
          if (json.containsKey('ColumnA')) {
            questionModel.matchA = json['ColumnA'];
          }
          if (json.containsKey('ColumnB')) {
            questionModel.matchB = json['ColumnB'];
          }
          if (json.containsKey('MatchB')) {
            questionModel.matchB = json['MatchB'];
          }
          if (json.containsKey('ColumnC')) {
            questionModel.matchC = json['ColumnC'];
          }
          if (json.containsKey('PaperSectionID')) {
            questionModel.sectionId = json['PaperSectionID'];
          }
          if (json.containsKey('SectionName')) {
            questionModel.sectionName = json['SectionName'];
          }
          if (json.containsKey('SectionSequence')) {
            questionModel.sectionSequence = json['SectionSequence'];
          }
          if (json.containsKey('QuestionNo')) {
            questionModel.questionNo = json['QuestionNo'];
          }
          if (json.containsKey('PaperID')) {
            questionModel.paperId = json['PaperID'];
          }
          if (json.containsKey('IsIntegerType')) {
            questionModel.isFIBInteger = json['IsIntegerType'];
          }
          if (json.containsKey('OptionCount')) {
            questionModel.optionCount = json['OptionCount'];
          }
          if (json.containsKey('ColumnACount')) {
            questionModel.columnACount = json['ColumnACount'];
          }
          if (json.containsKey('ColumnBCount')) {
            questionModel.columnBCount = json['ColumnBCount'];
          }
          if (json.containsKey('ColumnCCount')) {
            questionModel.columnCCount = json['ColumnCCount'];
          }

          questionList.add(questionModel);}catch(e){
            AppLogger.log("${e.toString()}");

            rethrow;

          }
        }
      }catch(e) {
          AppLogger.log("${e.toString()}");

        }
      }


      for (var updObjQuestion in data["qupd"] ?? []) {
        QuestionModel question = QuestionModel();
        question.questionCode = updObjQuestion["QuestionCode"];
        question.hasOptionalQuestion =
            question.wrongAns = updObjQuestion["IncorrectMark"];
        question.rightAns = updObjQuestion["CorrectMark"];
        question.questionType = updObjQuestion["QuestionTypeCode"];
        var questionOption = updObjQuestion["Options"];

        for (var objOption in questionOption["OptionItems"]) {
          try {
            int? id = int.tryParse(objOption["Id"]);
            switch (id) {
              case 1:
                question.option1 = objOption["Value"];
                break;
              case 2:
                question.option2 = objOption["Value"];
                break;
              case 3:
                question.option3 = objOption["Value"];
                break;
              case 4:
                question.option4 = objOption["Value"];
                break;
              case 5:
                question.option5 = objOption["Value"];
                break;
              case 6:
                question.option6 = objOption["Value"];
                break;
            }
          } catch (e) {}
        }

        question.skipMarks = updObjQuestion["SkipMark"];
        question.questionText = updObjQuestion["QuestionText"];
        question.explanation = updObjQuestion["Explanation"];
        question.isAVExpl =
        updObjQuestion["IsAVSolution"] == true ? true : false;
        question.isTextualExpl =
        updObjQuestion["IsTextSolution"] == true ? true : false;

        question.answerText = updObjQuestion["Answer"];

        question.productContentCodeAV = updObjQuestion["ProductContentCodeAV"];
        question.productContentCodeTAT =
        updObjQuestion["ProductContentCodeTAT"];
        question.startTime = updObjQuestion["StartTime"];
        question.endTime = updObjQuestion["EndTime"];
        question.paragraphText = updObjQuestion["ParagraphText"];
        question.paragraphCode = updObjQuestion["ParagraphCode"] ?? "";
        question.instructions = updObjQuestion["Direction"];
        question.matchA = updObjQuestion["ColumnA"];
        question.matchB = updObjQuestion["ColumnB"];
        //added for handling question image issue for column B ,Because of bse 64 image containes comma.
        question.matchB = updObjQuestion["MatchB"];

        question.matchC = updObjQuestion["ColumnC"];
        question.sectionId = int.tryParse(updObjQuestion["PaperSectionID"]);
        question.sectionName = updObjQuestion["SectionName"];
        question.sectionSequence = updObjQuestion["SectionSequence"];
        question.questionNo = int.tryParse(updObjQuestion["QuestionNo"]);
        question.paperId = int.tryParse(updObjQuestion["PaperID"]);
        question.isFIBInteger =
        updObjQuestion["IsIntegerType"] == true ? true : false;
        questionList.add(question);
      }

      for( var questionCode in data["qdel"] ?? [])
      {
        await  deleteQuestionDetails(questionCode);

      }

      for (var imgAdd in data["qimgadd"] ?? []) {
        String? questionCode;
        questionCode = imgAdd["QuestionCode"];
        for (var addImageObj in imgAdd["ImageList"]) {
          QuestionImageModel questionImage = QuestionImageModel();
          questionImage.questionCode = addImageObj["ImageName"];
          if (addImageObj["DataUri"].toString().contains("base64")) {
            questionImage.imageName = addImageObj["DataUri"];
          }
          questionImageList.add(questionImage);
        }
      }

      for (var imgUpd in data["qimgupd"] ?? []) {
        String? questionCode;
        questionCode = imgUpd["QuestionCode"];
        for (var updImageObj in imgUpd["ImageList"]) {
          QuestionImageModel questionImage = QuestionImageModel();
          questionImage.questionCode = updImageObj["ImageName"];
          if (updImageObj["DataUri"].toString().contains("base64")) {
            questionImage.imageName = updImageObj["DataUri"];
          }
          questionImageList.add(questionImage);
        }
      }

    }catch(e)
    {
AppLogger.log("${e.toString()}");
    }


    if(questionList.isNotEmpty)
    {
      await manipulateDynamicTestQuestionData(questionList,testCode??"", onlineStudentAssignmentID??-1, pdfUrl,isQuestionRandom??false);
    }

    if(questionImageList.isNotEmpty)
    {
      await manipulateQuestionImageDataRoboAssess(questionImageList);
    }

    return pdfUrl ;
  }


    static  Future<void>  manipulateDynamicTestQuestionData(List<QuestionModel> questionList,String testCode,
      int onlineStudentAssignmentID, String pdfUrl,
      bool isRandom)
   async{

     AppSharedPref pref = AppSharedPref.instance;


     RoboAssessDBManager db = await RoboAssessDBManager.getInstance();


     for( var  question in questionList) {

        try {
          Map<String, dynamic> cv = {};
          if (testCode.isNotEmpty == true) {
            cv['TestCode'] = testCode;
          }

          if (question.questionText?.isNotEmpty == true) {
            String key =  Keys.adminTempKey; // Retrieve key from resources
            String? strIV;
            if (question.questionCode == null ||
                (question.questionCode?.length ?? 0) < 16) {
              strIV = key;
            } else {
              strIV = question.questionCode?.substring(0, 16);
            }
            var strEncResponse = question.questionText.toString();
            var strDecResponse =await Base64Utils.callDartEncryption(strEncResponse, strIV ?? "", key);

            cv["QuestionText"] = strDecResponse?? strEncResponse;
            cv["isEncrypted"] =strDecResponse!= null ? 1:0;
          }
          if (question.questionType?.isNotEmpty == true) {
            cv["QuestionType"] = question.questionType;
          }

          if (question.option1?.isNotEmpty == true) {
            cv["Option1"] = question.option1;
          }

          if (question.option2?.isNotEmpty == true) {
            cv["Option2"] = question.option2;
          }

          if (question.option3?.isNotEmpty == true) {
            cv["Option3"] = question.option3;
          }

          if (question.option4?.isNotEmpty == true) {
            cv["Option4"] = question.option4;
          }

          if (question.option5?.isNotEmpty == true) {
            cv["Option5"] = question.option5;
          }
          if (question.option6?.isNotEmpty == true) {
            cv["Option6"] = question.option6;
          }

          if (question.answerText?.isNotEmpty == true) {
            cv["AnswerText"] = question.answerText;
          }

          if (question.explanation?.isNotEmpty == true) {
            cv["Explanation"] = question.explanation;
          }

          if (question.productContentCodeAV?.isNotEmpty == true) {
            cv["ProductContentCodeAV"] = question.productContentCodeAV;
          }
          if (question.startTime?.isNotEmpty == true) {
            cv["StartTime"] = question.startTime;
          }
          if (question.endTime?.isNotEmpty == true) {
            cv["EndTime"] = question.endTime;
          }
          if (question.paragraphText?.isNotEmpty == true) {
            cv["ParagraphText"] = question.paragraphText;
          }
          if (question.paragraphCode?.isNotEmpty == true) {
            cv["ParagraphCode"] = question.paragraphCode;
          }

          if (question.instructions?.isNotEmpty == true) {
            cv["Instructions"] = question.instructions;
          }

          if (question.matchA?.isNotEmpty == true) {
            cv["MatchA"] = question.matchA;
          }
          if (question.matchB?.isNotEmpty == true) {
            cv["MatchB"] = question.matchB;
          }
          if (question.matchC?.isNotEmpty == true) {
            cv["MatchC"] = question.matchC;
          }
          if (onlineStudentAssignmentID != 0) {
            cv["DynamicQuestionOnlineassgnID"] = onlineStudentAssignmentID;
          }

          cv["maxanswerallowed"] = question.maxAnswers;
          cv["hasoptionalquestions"] = question.hasOptionalQuestion;
          cv["QuestionCode"] = question.questionCode;
          cv["IsTextualExpl"] = question.isTextualExpl;
          cv["IsAVExpl"] = question.isAVExpl;
          cv["RightAns"] = question.rightAns;
          cv["WrongAns"] = question.wrongAns;
          cv["SkipMarks"] = question.skipMarks;
          cv["DynamicQueSectionID"] = question.sectionId;
          cv["DynamicQueSectionName"] = question.sectionName;
          cv["DynamicQueSectionSeq"] = question.sectionSequence;
          cv["DynamicQuestionNum"] = question.questionNo;
          cv["QuestionID"] = question.questionId;
          cv["PaperQuestionID"] = question.paperQuestionId;
          cv["PaperID"] = question.paperId;
          cv["DynamicQuestionFIBType"] = question.isFIBInteger == true ? 1 : 0;

          if (pdfUrl.isNotEmpty == true) {
            cv["OmrOptionCount"] = question.optionCount;
            cv["OmrColumnACount"] = question.columnACount;
            cv["OmrColumnBCount"] = question.columnBCount;
            cv["OmrColumnCCount"] = question.columnCCount;
            cv["maxanswerallowed"] = question.maxAnswers;
            cv["hasoptionalquestions"] = question.hasOptionalQuestion;
          }

          String whereClause = "${RoboAssessDBTableColumn
              .colDynamicQuestionCode}= '${question
              .questionCode}'";

          bool isAvailable = await _isRecordExists(
              RoboAssessDBTableColumn.tableDynamicQuestion,
              columnName: RoboAssessDBTableColumn
                  .colDynamicQuestionCode,
              where: whereClause);

          if (!isAvailable) {
            await db.insertWithConfig(
              RoboAssessDBTableColumn.tableDynamicQuestion,
              cv,
            );
          } else {
            await db.updateWithConfig(
              RoboAssessDBTableColumn.tableDynamicQuestion,
              cv,
              whereClause,
            );
          }
        }catch(e)
     {
AppLogger.log(e.toString());
     }
     }
     questionList.clear();

     if(isRandom)
       {
        await  generateRandomOrder(onlineStudentAssignmentID,false);
       }

  }

   static  Future<void>generateRandomOrder(int onlineStudentAssignmentID, bool isClear)
 async {
   RoboAssessDBManager db = await RoboAssessDBManager.getInstance();
    List<QuestionModel>  sectionList=await getDynamicSectionList(onlineStudentAssignmentID);

   List<QuestionModel>  randomAllQuestionList=[];

    try {
      if (sectionList.length > 0) {
        for (QuestionModel section in sectionList) {
          List<QuestionModel> questionList = await getSectionWiseQuestionList(
              section.sectionId ?? -1, onlineStudentAssignmentID);
          randomAllQuestionList.addAll(questionList);
        }
      }
      else {
        List<QuestionModel> questionList = await getSectionWiseQuestionList(
            -1, onlineStudentAssignmentID);
        randomAllQuestionList.addAll(questionList);
      }
      await manipulateDynamicTestRandomSeqData(
          randomAllQuestionList, onlineStudentAssignmentID, isClear);
    }catch(e)
   {

   }

  }

static Future<String> getRandomQuestionSequence(int? onlineAssignmentID) async{
  RoboAssessDBManager db = await RoboAssessDBManager.getInstance();

  String strRandomSeq="";
try{
  String query = '''
        SELECT * FROM ${RoboAssessDBTableColumn.tableDynamicTestRandomSequence}
        WHERE ${RoboAssessDBTableColumn.colDynamicTestRandomSequenceOnlineUserAssignmentId} = ${onlineAssignmentID}
      ''';
  List<Map<String, dynamic>>? results = await db.rawQueryRows(query);

  for (var row in results??[]) {
    strRandomSeq += '${row[RoboAssessDBTableColumn.colDynamicTestRandomSequenceQuestionId]},';
  }

}catch(e)
  {

  }
   return strRandomSeq;

}
   static Future<List<QuestionModel>> getSectionWiseQuestionList(int sectionId, int onlineAssignmentID)
   async{
     RoboAssessDBManager db = await RoboAssessDBManager.getInstance();

     List<QuestionModel> questionList=[];

      try {
        String query = "SELECT A.*, RANDOM() FROM(SELECT  DISTINCT (CASE WHEN ${RoboAssessDBTableColumn
            .colDynamicQuestionParagraphCode}   is null then${RoboAssessDBTableColumn
            .colDynamicQuestionCode }  else ${ RoboAssessDBTableColumn
            .colDynamicQuestionParagraphCode }  end) as Code,(CASE WHEN  ${ RoboAssessDBTableColumn
            .colDynamicQuestionParagraphCode }  is null then 'Q' else 'P' end) as QType  from${ RoboAssessDBTableColumn
            .tableDynamicQuestion }  where ${RoboAssessDBTableColumn
            .colDynamicQuestionSectionId }  =  sectionIdAND ${ RoboAssessDBTableColumn
            .colDynamicQuestionOnlineStudentAssignmentId }  =  onlineassignmentID) A order by 3";


        if (sectionId == -1) {
          query =
          "SELECT A.*, RANDOM() FROM (SELECT  DISTINCT (CASE WHEN ${ RoboAssessDBTableColumn
              .colDynamicQuestionParagraphCode } is null then ${ RoboAssessDBTableColumn
              .colDynamicQuestionCode }  else ${ RoboAssessDBTableColumn
              .colDynamicQuestionParagraphCode }  end) as Code,  (CASE WHEN  ${ RoboAssessDBTableColumn
              .colDynamicQuestionParagraphCode }  is null then 'Q' else 'P' end) as QType  from ${ RoboAssessDBTableColumn
              .tableDynamicQuestion }  WHERE ${ RoboAssessDBTableColumn
              .colDynamicQuestionOnlineStudentAssignmentId } = $onlineAssignmentID  ) A order by 3";
        }

        var contentList = await db.rawQueryRows(query);
 QuestionModel question=QuestionModel();

        var content = contentList?[0];
        if(content?[1].toString().equalsIgnoreCase("Q")==true)
          {
            question.questionCode=content?[0];
            questionList.add(question);
          }
        else
          {
             try {
               String paragraphCode = content?[0];
               String queryParagraph = "SELECT ${ RoboAssessDBTableColumn
                   .colDynamicQuestionCode } FROM ${RoboAssessDBTableColumn
                   .tableDynamicQuestion}WHERE${ RoboAssessDBTableColumn
                   .colDynamicQuestionParagraphCode }  = '${paragraphCode}' AND${RoboAssessDBTableColumn
                   .colDynamicQuestionSectionId }  =  sectionIdAND${RoboAssessDBTableColumn
                   .colDynamicQuestionOnlineStudentAssignmentId } = ${onlineAssignmentID }ORDER BY  ${ RoboAssessDBTableColumn
                   .colDynamicQuestionNumber}";
               if (sectionId == -1) {
                 queryParagraph = "SELECT ${RoboAssessDBTableColumn
                     .colDynamicQuestionCode }  FROM${ RoboAssessDBTableColumn
                     .tableDynamicQuestion}WHERE${RoboAssessDBTableColumn
                     .colDynamicQuestionParagraphCode } = '${paragraphCode}' AND${RoboAssessDBTableColumn
                     .colDynamicQuestionOnlineStudentAssignmentId }  =  ${ onlineAssignmentID }ORDER BY  ${ RoboAssessDBTableColumn
                     .colDynamicQuestionNumber}";
               }

               var contentParagraph = await db.rawQueryRows(queryParagraph);
               var paragraph = contentParagraph?[0];
               QuestionModel vo = QuestionModel();
               vo.questionCode = paragraph?[0];
               questionList.add(vo);
             }catch(e)
     {

     }
          }

      }catch(e)
     {

     }

     return questionList;
   }
   static  Future<List<QuestionModel>> getDynamicSectionList(int? onlineAssignmentID)
   async{
     RoboAssessDBManager db = await RoboAssessDBManager.getInstance();
     List<QuestionModel> questionList=[];
      try {
        String query = "select  a.DynamicQueSectionID,a.DynamicQueSectionName,a.DynamicQueSectionSeq , ( select  DynamicQuestionNum from DynamicQuestionTable where DynamicQuestionOnlineassgnID = ${onlineAssignmentID}  and DynamicQueSectionSeq = a.DynamicQueSectionSeq order by DynamicQuestionNum  LIMIT 1 ) as DynamicQuestionNum  from DynamicQuestionTable a  WHERE DynamicQuestionOnlineassgnID = ${onlineAssignmentID }  group by  DynamicQueSectionID  order by DynamicQueSectionSeq";



        var contentList = await db.rawQueryRows(query);
 for(var content  in contentList ??[] ) {
   QuestionModel question = QuestionModel();

   question.sectionId =
   content?[RoboAssessDBTableColumn.colDynamicQuestionSectionId];
   question.sectionName =
   content?[RoboAssessDBTableColumn.colDynamicQuestionSectionName];
   question.sectionSequence =
   content?[RoboAssessDBTableColumn.colDynamicQuestionSectionSeq];
   question.questionNo =
   content?[RoboAssessDBTableColumn.colDynamicQuestionNumber];
   if (question.sectionId != 0 && question.sectionName?.isNotEmpty == true) {
     questionList.add(question);
   }
 }
      }catch(e)
     {

     }
      return questionList;

   }


  static  Future<void> manipulateQuestionImageDataRoboAssess(List<QuestionImageModel> questionImageList) async{
    RoboAssessDBManager db = await RoboAssessDBManager.getInstance();

    for ( var questionImage  in questionImageList)
    {
      try {
        Map<String, dynamic> cv =
        {
          "QuestionCode": questionImage.questionCode,
          "ImageName": questionImage.imageName,
          "DataUri": questionImage.imageDataUri
        };

        String whereClause = "${RoboAssessDBTableColumn
            .colDynamicQuestionImageCode}= '${questionImage
            .questionCode}' AND ${RoboAssessDBTableColumn
            .colDynamicQuestionImageName}= '${questionImage.imageName}'";

        bool isAvailable = await _isRecordExists(
            RoboAssessDBTableColumn.tableDynamicQuestionImage,
            columnName: RoboAssessDBTableColumn
                .colDynamicQuestionImageCode,
            where: whereClause);

        if (!isAvailable) {
          await db.insertWithConfig(
            RoboAssessDBTableColumn.tableDynamicQuestionImage,
            cv,
          );
        } else {
          await db.updateWithConfig(
            RoboAssessDBTableColumn.tableDynamicQuestionImage,
            cv,
            whereClause,
          );
        }
      }catch(e)
      {

      }
    }

  }


  static  Future<void> deleteQuestionDetails(String questionCode)  async{
    RoboAssessDBManager db = await RoboAssessDBManager.getInstance();

    String query = "Delete from ${RoboAssessDBTableColumn.tableDynamicQuestion} where ${RoboAssessDBTableColumn.colDynamicQuestionCode} = '$questionCode'";
    await db.rawQueryRows(query);

  }


  static Future<void> updateIsDownloadQuestionState(int? onlineStudentAssignmentID) async{
    RoboAssessDBManager db = await RoboAssessDBManager.getInstance();

     try {
       Map<String, dynamic> cv =
       {
         RoboAssessDBTableColumn.colDynamicIsDownloadQuestions: 1
       };

       String whereClause = "${RoboAssessDBTableColumn
           .colDynamicTestOnlineStudentAssignmentId}= $onlineStudentAssignmentID";

       await db.updateWithConfig(
         RoboAssessDBTableColumn.tableDynamicTest,
         cv,
         whereClause,
       );
     }catch(e)
    {

    }
  }

  static updateReportSolutionViewStatus(TestTileModel? testTile) async{
    RoboAssessDBManager db = await RoboAssessDBManager.getInstance();

     try{
       Map<String,dynamic> cv={
         RoboAssessDBTableColumn.colDynamicIsViewSolution:  testTile?.isViewSolution==true?1:0,
         RoboAssessDBTableColumn.colDynamicViewSolution:testTile?.viewSolution,
         RoboAssessDBTableColumn.colDynamicIsViewReport:  testTile?.isViewReport==true?1:0,
         RoboAssessDBTableColumn.colDynamicViewReport:testTile?.viewReport,
         RoboAssessDBTableColumn.colDynamicIsViewDiagnostic:  testTile?.isViewDiagnostic==true?1:0,
         RoboAssessDBTableColumn.colDynamicViewDiagnostic:testTile?.viewDiagnostic,
         RoboAssessDBTableColumn.colDynamicIsEmailDiagnostic:  testTile?.isEmailDiagnostic==true?1:0,
         RoboAssessDBTableColumn.colDynamicEmailDiagnostic:testTile?.emailDiagnostic,
         RoboAssessDBTableColumn.colDynamicIsDownloadDiagnostic:  testTile?.isDownloadDiagnostic==true?1:0,
         RoboAssessDBTableColumn.colDynamicDownloadDiagnostic:testTile?.downloadDiagnostic,

       };


       String whereClause = "${RoboAssessDBTableColumn.colDynamicTestOnlineStudentAssignmentId} = ${testTile?.onlineStudentAssignmentID}";

       await db.updateWithConfig(
         RoboAssessDBTableColumn.tableDynamicTest,
         cv,
         whereClause,
       );

     }catch(e)
    {

    }

  }
static Future<String>getSubjectivePaperData(String? onlineStudentAssignmentID)
async{
  String subjectivePaper = "";
try {
  RoboAssessDBManager db = await RoboAssessDBManager.getInstance();
  String query = "SELECT ${RoboAssessDBTableColumn
      .colDynamicTestSubjectivePaperHtml} FROM ${RoboAssessDBTableColumn
      .tableDynamicTest} WHERE ${RoboAssessDBTableColumn
      .colDynamicTestOnlineStudentAssignmentId} = '${onlineStudentAssignmentID}'";

  var contentList = await db.rawQueryRows(query);
  var content = contentList?.firstOrNull;
  subjectivePaper = content?[0];
}catch(e)
  {

  }

  return subjectivePaper;
}

  static  Future<void>  insertSubjectivePaperData(String html, String? onlineStudentAssignmentID)
  async{
    RoboAssessDBManager db = await RoboAssessDBManager.getInstance();
    try{
      Map<String,dynamic> cv={
        RoboAssessDBTableColumn.colDynamicTestSubjectivePaperHtml:  html,

      };


      String whereClause = "${RoboAssessDBTableColumn.colDynamicTestOnlineStudentAssignmentId}= '${onlineStudentAssignmentID}'";

      await db.updateWithConfig(
        RoboAssessDBTableColumn.tableDynamicTest,
        cv,
        whereClause,
      );

    }catch(e)
    {

    }
  }
  static  Future<String> getCompletedTestAssignmentPaperID(int? lastAttemptNumber, int? onlineStudentAssignmentID) async{
    RoboAssessDBManager db = await RoboAssessDBManager.getInstance();

 String? strReturn='';
    try{
       String query = 'SELECT  OnlineStudentAssignmentPaperId FROM DynamicTestIndividualDetails WHERE AttemptNumber = ${lastAttemptNumber??-1} AND OnlineStudentAssignmentId = ${onlineStudentAssignmentID};';

          /* "SELECT  ${RoboAssessDBTableColumn.colDynamicTestIndividualStudentAssignmentPaperId}"
           " FROM  ${RoboAssessDBTableColumn.tableDynamicTestIndividualDetails}"
           " WHERE ${RoboAssessDBTableColumn.colDynamicTestIndividualAttemptNumber } =  ${ lastAttemptNumber??-1 }"
           " AND ${ RoboAssessDBTableColumn.colDynamicTestIndividualStudentAssignmentPaperId }  = $onlineStudentAssignmentID ";*/

        var contentList= await db.rawQueryRows(query);
         var content=contentList?.firstOrNull;
         strReturn=content?.values.first?.toString();

     }catch(e) {}

     return strReturn ??'';
  }

  static  Future<bool> checkIfSolutionAvailableOrNot(String startedDeviceID) async{
    String whereClause = "${RoboAssessDBTableColumn.colDynamicTestQuestionStudentAssignmentPaperId}= ${startedDeviceID}";

    return _isRecordExists(RoboAssessDBTableColumn.tableDynamicTestQuestionDetails,columnName:RoboAssessDBTableColumn.colDynamicTestQuestionQuestionId, where: whereClause);
  }

  static  Future<String> getSubjectiveSolutionData(String onlineStudentAssignmentPaperId) async{
    RoboAssessDBManager db = await RoboAssessDBManager.getInstance();
    String subjectivePaperSolution = "";

    try{
       String query = "Select ${RoboAssessDBTableColumn.colDynamicTestSubjectivePaperHtml} from ${RoboAssessDBTableColumn.tableDynamicTest} WHERE ${RoboAssessDBTableColumn.colDynamicTestOnlineStudentAssignmentId} = '$onlineStudentAssignmentPaperId'";

       var contentList= await db.rawQueryRows(query);
       var content=contentList?.firstOrNull;
       subjectivePaperSolution=content!.values.first!.toString();
     }catch(e)
    {

    }
     return subjectivePaperSolution;
  }

  static Future<void> insertSubjectiveSolutionData(String data, String? onlineStudentAssignmentID) async{
    RoboAssessDBManager db = await RoboAssessDBManager.getInstance();

    try{
       Map<String,dynamic> cv={
         RoboAssessDBTableColumn.colDynamicTestSubjectiveSolutionHtml :data
       };

       String whereClause = "${RoboAssessDBTableColumn
           .colDynamicTestOnlineStudentAssignmentId}= '${onlineStudentAssignmentID}'";

       await db.updateWithConfig(
         RoboAssessDBTableColumn.tableDynamicTest,
         cv,
         whereClause,
       );

     }catch(e)
    {

    }
  }

  static  Future<bool> getIsDownloadOmrPdf(int? onlineStudentAssignmentID) async{
 try {
   String whereClause = "${RoboAssessDBTableColumn
       .colDynamicTestOnlineStudentAssignmentId}= ${onlineStudentAssignmentID}  "
       " AND  "
       " ${RoboAssessDBTableColumn.colDynamicIsDownloadOmrPdf}= 1";

   return _isRecordExists(RoboAssessDBTableColumn.tableDynamicTest,
       columnName: RoboAssessDBTableColumn
           .colDynamicTestOnlineStudentAssignmentId, where: whereClause);
 }catch(e)
    {
       return false;
    }
  }

  static  Future<void> updateIsDownloadOmrPdf(int? onlineStudentAssignmentID) async{
    RoboAssessDBManager db = await RoboAssessDBManager.getInstance();

    try{
      Map<String,dynamic> cv={
        RoboAssessDBTableColumn.colDynamicIsDownloadOmrPdf :1
      };

      String whereClause = "${RoboAssessDBTableColumn
          .colDynamicTestOnlineStudentAssignmentId}= ${onlineStudentAssignmentID}";

      await db.updateWithConfig(
        RoboAssessDBTableColumn.tableDynamicTest,
        cv,
        whereClause,
      );

    }catch(e)
    {

    }
  }

  static Future< String> checkAnyStartedTest(int? onlineStudentAssignmentID) async{
    RoboAssessDBManager db = await RoboAssessDBManager.getInstance();
    String strReturn = "";

    try{
      String query = "SELECT ${RoboAssessDBTableColumn.colDynamicTestIndividualDeviceUniqueId}"
          " FROM ${RoboAssessDBTableColumn.tableDynamicTestIndividualDetails} "
          "WHERE ${ RoboAssessDBTableColumn.colDynamicTestOnlineStudentAssignmentId } = $onlineStudentAssignmentID "
          " AND ${RoboAssessDBTableColumn.colDynamicTestIndividualTestSubmitted} = ${0} "
          "ORDER BY ${RoboAssessDBTableColumn.colDynamicTestIndividualAttemptNumber} "
          " DESC LIMIT  ${1};";

      var contentList= await db.rawQueryRows(query);
      if (contentList?.isNotEmpty==true) {
        strReturn = contentList!.first.values.first.toString();
      }
    }catch(e)
    {

    }
    return strReturn;

  }

  static  Future<List<QuestionModel>> getDynamicQuestionListForSubmitNow(String testStartedDeviceID, String? testCode, int? onlineStudentAssignmentID) async{
    List<QuestionModel> questionList=[];
    RoboAssessDBManager db = await RoboAssessDBManager.getInstance();

    try{
      String query = "SELECT * FROM  ${ RoboAssessDBTableColumn.tableDynamicQuestion} a left join DynamicTestQuestionDetails b on a.QuestionID = b.QuestionID And b.DeviceUniqueID = ' ${testStartedDeviceID}' WHERE a. ${RoboAssessDBTableColumn.colDynamicQuestionTestCode } =  '${testCode}'   And a. ${RoboAssessDBTableColumn.colDynamicQuestionOnlineStudentAssignmentId } = ${ onlineStudentAssignmentID} order by a. ${RoboAssessDBTableColumn.colDynamicQuestionNumber }  ";

      var contentList= await db.rawQueryRows(query);

       for( var content in contentList??[])
         {
           QuestionModel  questionModel=QuestionModel.fromDbJson(content);

if(questionModel.questionType?.equalsIgnoreCase("QTY002")==true)
  {
    String userSelectedOption=questionModel.selectedOptionNo??"";


    if(userSelectedOption.isNotEmpty)
      {
        List<String> arrIndMultiChoice=userSelectedOption.split(",");

        questionModel.multipleSelectedOption=arrIndMultiChoice;
      }
  }
           questionList.add(questionModel);
         }
    }catch(e)
    {

    }


     return  questionList;

  }

  static Future< String> getQuestionProperties(String testStartedDeviceID) async{
    RoboAssessDBManager db = await RoboAssessDBManager.getInstance();
    String strReturn = "";


    int totalTimeSpent = 0, answerCount = 0, UnAnsweredCount = 0;
    String query = "Select * from  ${RoboAssessDBTableColumn.tableDynamicTestQuestionDetails} WHERE ${RoboAssessDBTableColumn.colDynamicTestQuestionUniqueDeviceId} =  '${testStartedDeviceID}'";
     try {
       var contentList = await db.rawQueryRows(query);


        for( var content in contentList??[])
          {
            String? strSelectedOption=content["StudentAnswer"];
            int? timeSpent=content["TimeSpent"];
            totalTimeSpent = totalTimeSpent + (timeSpent??0);

            if (!(strSelectedOption?.isEmpty == true)) {
              answerCount=answerCount+1;
            }
             else
               {
                 UnAnsweredCount = UnAnsweredCount + 1;
               }
                    }


     }catch(e)
    {
AppLogger.log(e.toString());
    }
    strReturn=  "${totalTimeSpent}_${answerCount}_${UnAnsweredCount}";
     return strReturn;


  }
  static Future< DynamicTestActivityModel>  getCurrentAttemptedTestDataForSync({required int onlineAssignmentId, required String deviceUniqueId}) async{
    RoboAssessDBManager db = await RoboAssessDBManager.getInstance();
    DynamicTestActivityModel?  testModel=DynamicTestActivityModel();

    String query = "SELECT * FROM  ${RoboAssessDBTableColumn.tableDynamicTestIndividualDetails} WHERE ${RoboAssessDBTableColumn.colDynamicTestIndividualIsSync}  = 0 AND ${RoboAssessDBTableColumn.colDynamicTestIndividualStudentAssignmentId }  =  ${ onlineAssignmentId } And  ${RoboAssessDBTableColumn.colDynamicTestIndividualDeviceUniqueId} ='${deviceUniqueId}'";
    if (onlineAssignmentId == 0) {
      query = "SELECT * FROM  ${RoboAssessDBTableColumn.tableDynamicTestIndividualDetails} WHERE ${ RoboAssessDBTableColumn.colDynamicTestIndividualIsSync } = 0 ;";
    }
    try{
      var contentList=  await db.rawQueryRows(query);

      for( var content in contentList??[])
      {
        DynamicTestActivityModel test =DynamicTestActivityModel();

        DynamicTestIndividualModel testIndividual=DynamicTestIndividualModel.fromJson(content);

        test.individualModel=testIndividual;
        test.testList= await getUserActivityQuestionList(testIndividual.deviceUniqueID??"");
        testIndividual.testPaperId=content["TestPaperId"];
        testIndividual.isAutoSubmitted=content["IsAutoSubmitted"]==1?true:false;

      }
    }catch(e)
    {
    }
    return testModel;
  }
  static  Future<void> updateDynamicTestData({required int? finalRightAnswerCount,required int? finalSkipQuestionCount,required double? finalObtainedMarks,
    required int? finalwrongAnsCount,required String? mTestCode,required int? onlineStudentAssignmentID,required String? mDeviceUniqueId,
    required String oldBestAttempt,required int? noofAttempt,required String? attemptedTime,required String? testAttemtedDate,required bool? isAutoSubmitted})  async{

    RoboAssessDBManager db = await RoboAssessDBManager.getInstance();


    String marksToUpdate = finalObtainedMarks.toString();

     if((finalObtainedMarks??0)< (double.tryParse(oldBestAttempt)??0))
       {
         marksToUpdate= oldBestAttempt;

       }

     Map<String,dynamic> cv=
         {
           RoboAssessDBTableColumn.colDynamicTestLastAttemptNumber:noofAttempt,
           RoboAssessDBTableColumn.colDynamicTestTestCompletedDate:testAttemtedDate,
         };
     if((noofAttempt??0)<2)
       {
         cv[RoboAssessDBTableColumn.colDynamicTestFirstAttempt]=finalObtainedMarks.toString();
         cv[RoboAssessDBTableColumn.colDynamicTestMarksObtained]=finalObtainedMarks.toString();
         cv[RoboAssessDBTableColumn.colDynamicTestLastAttempt]=finalObtainedMarks.toString();
         cv[RoboAssessDBTableColumn.colDynamicTestBestAttempt]=finalObtainedMarks.toString();
       }else
         {
           cv[RoboAssessDBTableColumn.colDynamicTestLastAttempt]=finalObtainedMarks.toString();
           cv[RoboAssessDBTableColumn.colDynamicTestBestAttempt]=marksToUpdate;
         }


      try{

        String whereClause1 = "${RoboAssessDBTableColumn
            .colDynamicTestOnlineStudentAssignmentId}= ${onlineStudentAssignmentID}";

        await db.updateWithConfig(
          RoboAssessDBTableColumn.tableDynamicTest,
          cv,
          whereClause1,
        );
        Map<String,dynamic> updateCV={
          RoboAssessDBTableColumn.colDynamicTestIndividualAttemptNumber:
              noofAttempt,
          RoboAssessDBTableColumn.colDynamicTestIndividualTestSubmitted : 1 ,
         RoboAssessDBTableColumn.colDynamicTestIndividualIsStartedByUser:
          0,
          RoboAssessDBTableColumn.colDynamicTestIndividualRightAnswerCount :
              finalRightAnswerCount.toString(),
          RoboAssessDBTableColumn
              .colDynamicTestIndividualSkipQuestionCount :
              finalSkipQuestionCount.toString(),
          RoboAssessDBTableColumn.colDynamicTestIndividualWrongAnswerCount :
              finalwrongAnsCount.toString(),
          RoboAssessDBTableColumn.colDynamicTestIndividualMarksObtained :
              finalObtainedMarks.toString(),
          RoboAssessDBTableColumn.colDynamicTestIndividualCompletedDate :
              testAttemtedDate,
          RoboAssessDBTableColumn.colDynamicTestIndividualTotalTimeConsume :
              attemptedTime,
          RoboAssessDBTableColumn.colDynamicTestIndividualIsSync : 0,
          RoboAssessDBTableColumn.colDynamicTestIndividualIsTestAutoSubmitted : isAutoSubmitted == true ? 1 : 0
        };

        String whereClause2 = "${RoboAssessDBTableColumn
            .colDynamicTestIndividualDeviceUniqueId}= '${mDeviceUniqueId}'";

        await db.updateWithConfig(
          RoboAssessDBTableColumn.tableDynamicTestIndividualDetails,
          updateCV,
          whereClause2,
        );
 var query="UPDATE ${RoboAssessDBTableColumn.tableDynamicTestQuestionDetails} SET ${RoboAssessDBTableColumn.colDynamicTestQuestionSkipped} = ${1} WHERE ${RoboAssessDBTableColumn.colDynamicTestQuestionUniqueDeviceId} ='${mDeviceUniqueId}' AND  (${RoboAssessDBTableColumn.colDynamicTestQuestionStudentAnswer} = '' OR ${RoboAssessDBTableColumn.colDynamicTestQuestionStudentAnswer} IS NULL) AND ${RoboAssessDBTableColumn.colDynamicTestQuestionSkipped} <> ${1}";

        await db. rawQueryRows(
          query
        );
      }catch(e)
    {
AppLogger.log(e.toString());
    }
  }

  static Future<bool> updateTestStatus(String status, int onlineStudentAssignmentID) async{
    RoboAssessDBManager db = await RoboAssessDBManager.getInstance();

    try{
      Map<String,dynamic> cv={
        RoboAssessDBTableColumn.colDynamicTestStatus :status
      };

      String whereClause = "${RoboAssessDBTableColumn
          .colDynamicTestOnlineStudentAssignmentId}= ${onlineStudentAssignmentID}";

      await db.updateWithConfig(
        RoboAssessDBTableColumn.tableDynamicTest,
        cv,
        whereClause,
      );

    }catch(e)
    {
      AppLogger.log(e.toString());
    }

     return false ;

  }

  static  Future<List<DynamicTestActivityModel>> getDynamicTestActivityDataForSync(int? onlineStudentAssignmentID) async{
    RoboAssessDBManager db = await RoboAssessDBManager.getInstance();

 List<DynamicTestActivityModel>  testList=[];

    String query = "SELECT * FROM  ${RoboAssessDBTableColumn.tableDynamicTestIndividualDetails} WHERE ${RoboAssessDBTableColumn.colDynamicTestIndividualIsSync}  = 0 AND ${RoboAssessDBTableColumn.colDynamicTestIndividualStudentAssignmentId } = ${ onlineStudentAssignmentID };";
    if ( onlineStudentAssignmentID==null ||  onlineStudentAssignmentID == 0) {
      query = "SELECT * FROM  ${RoboAssessDBTableColumn.tableDynamicTestIndividualDetails} WHERE ${ RoboAssessDBTableColumn.colDynamicTestIndividualIsSync } = 0 ;";
    }
 try{
    var contentList=  await db.rawQueryRows(query);

      for( var content in contentList??[])
        {
          DynamicTestActivityModel test =DynamicTestActivityModel();

          DynamicTestIndividualModel testIndividual=DynamicTestIndividualModel.fromJson(content);

          test.individualModel=testIndividual;
          test.testList= await getUserActivityQuestionList(testIndividual.deviceUniqueID??"");
          testList.add(test);
          testIndividual.isAutoSubmitted=content["IsAutoSubmitted"]==1?true:false;
        }
 }catch(e)
    {
AppLogger.log(e.toString());
    }
 return testList;
  }

   static Future<List<DynamicTestQuestionDetailModel>> getUserActivityQuestionList(String deviceUniqueID) async{
    RoboAssessDBManager db = await RoboAssessDBManager.getInstance();
    List<DynamicTestQuestionDetailModel> testList=[];

    String query = "SELECT * FROM ${RoboAssessDBTableColumn.tableDynamicTestQuestionDetails} WHERE ${RoboAssessDBTableColumn.colDynamicTestQuestionUniqueDeviceId} = '$deviceUniqueID'";

     try{
        var contentList= await db.rawQueryRows(query);
    for(var content in contentList??[])
      {
        DynamicTestQuestionDetailModel test =DynamicTestQuestionDetailModel.fromJson(content);
        testList.add(test);
      }

     }catch(e)
    {

    }

     return  testList;
  }

  static Future<void> updateSyncStatus(DynamicTestIndividualModel? individualModel) async{
    RoboAssessDBManager db = await RoboAssessDBManager.getInstance();

    try{
      Map<String,dynamic> cv={
        RoboAssessDBTableColumn.colDynamicTestIndividualIsSync :1,
        RoboAssessDBTableColumn.colDynamicTestIndividualTestSubmitted :individualModel?.isTestSubmitted==true?1:0,
      };

      String whereClause = "${RoboAssessDBTableColumn.colDynamicTestIndividualDeviceUniqueId}= '${individualModel?.deviceUniqueID}'";

      await db.updateWithConfig(
        RoboAssessDBTableColumn.tableDynamicTestIndividualDetails,
        cv,
        whereClause,
      );
     }catch(e)
    {

    }
  }
  static Future<List<QuestionModel>> getQuestionLists({required String? questionCode}) async{
    RoboAssessDBManager db = await RoboAssessDBManager.getInstance();

    List<QuestionModel> questionList=[];
    try
    {
      String query = '''
    SELECT DISTINCT
      ${RoboAssessDBTableColumn.colDynamicQuestionCode},  ${RoboAssessDBTableColumn.colDynamicQuestionText}, ${RoboAssessDBTableColumn.colDynamicQuestionType}, 
      ${RoboAssessDBTableColumn.colDynamicQuestionOption1}, ${RoboAssessDBTableColumn.colDynamicQuestionOption2}, ${RoboAssessDBTableColumn.colDynamicQuestionOption3}, 
      ${RoboAssessDBTableColumn.colDynamicQuestionOption4}, ${RoboAssessDBTableColumn.colDynamicQuestionOption5}, ${RoboAssessDBTableColumn.colDynamicQuestionOption6}, 
      ${RoboAssessDBTableColumn.colDynamicQuestionRightAns}, ${RoboAssessDBTableColumn.colDynamicQuestionWrongAns}, ${RoboAssessDBTableColumn.colDynamicQuestionSkipMarks}, 
      ${RoboAssessDBTableColumn.colDynamicQuestionParagraphText}, ${RoboAssessDBTableColumn.colDynamicQuestionIsTextualExpl}, ${RoboAssessDBTableColumn.colDynamicQuestionIsAVExpl},
      ${RoboAssessDBTableColumn.colDynamicQuestionAnswerText}, ${RoboAssessDBTableColumn.colDynamicQuestionExplanation}, 
      ${RoboAssessDBTableColumn.colDynamicQuestionProductContentCodeAV}, ${RoboAssessDBTableColumn.colDynamicQuestionProductContentCodeTAT}, 
      ${RoboAssessDBTableColumn.colDynamicQuestionStartTime},${RoboAssessDBTableColumn.colDynamicQuestionEndTime}, 
      ${RoboAssessDBTableColumn.colDynamicQuestionInsturction}, ${RoboAssessDBTableColumn.colDynamicQuestionMatchA}, 
       ${RoboAssessDBTableColumn.colDynamicQuestionMatchB},  ${RoboAssessDBTableColumn.colDynamicQuestionMatchC} 
    FROM   ${RoboAssessDBTableColumn.tableDynamicQuestion} 
    WHERE  ${RoboAssessDBTableColumn.colDynamicQuestionCode} IN ($questionCode)
  ''';

      final contentList = await db.rawQueryRows(query);
      List<QuestionModel>? questionList=[];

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

          String queryQuestionImage = " SELECT ImageName, DataUri FROM ${RoboAssessDBTableColumn
              .tableDynamicQuestionImage} WHERE ${RoboAssessDBTableColumn
              .colDynamicQuestionImageCode} = '${model.questionCode}'";

          final imageContentList = await db.rawQueryRows(queryQuestionImage);
          if (imageContentList != null) {
            for (var imageContent in imageContentList) {
              String imageName = imageContent['ImageName'] ?? "";
              String dataUri = imageContent['DataUri'] ?? "";

              if (model.paragraphText != null &&
                  model.paragraphText!.contains(imageName ?? "")) {
                var seperateIt = dataUri.split("\"");
                try {
                  String generateIt = model.paragraphText!.replaceAll(
                      imageName, seperateIt[1]);
                  model.paragraphText = generateIt;
                } catch (e) {
                  AppLogger.log("error in paragraphText --> ${e.toString()}");
                }
              }
              if (model.questionText != null &&
                  model.questionText!.contains(imageName)) {
                var seperateIt = dataUri.split("\"");
                String generateIt = model.questionText!.replaceAll(
                    imageName, seperateIt[1]);
                model.questionText = generateIt;
              }

              if (model.option1 != null && model.option1!.contains(imageName)) {
                var seperateIt = dataUri.split("\"");
                String generateIt = model.option1!.replaceAll(
                    imageName, seperateIt[1]);
                model.option1 = generateIt;
              }
              if (model.option2 != null && model.option2!.contains(imageName)) {
                var seperateIt = dataUri.split("\"");
                String generateIt = model.option2!.replaceAll(
                    imageName, seperateIt[1]);
                model.option2 = generateIt;
              }
              if (model.option3 != null && model.option3!.contains(imageName)) {
                var seperateIt = dataUri.split("\"");
                String generateIt = model.option3!.replaceAll(
                    imageName, seperateIt[1]);
                model.option3 = generateIt;
              }
              if (model.option4 != null && model.option4!.contains(imageName)) {
                var seperateIt = dataUri.split("\"");
                String generateIt = model.option4!.replaceAll(
                    imageName, seperateIt[1]);
                model.option4 = generateIt;
              }
              if (model.option5 != null && model.option5!.contains(imageName)) {
                var seperateIt = dataUri.split("\"");
                String generateIt = model.option5!.replaceAll(
                    imageName, seperateIt[1]);
                model.option5 = generateIt;
              }
              if (model.option6 != null && model.option6!.contains(imageName)) {
                var seperateIt = dataUri.split("\"");
                String generateIt = model.option6!.replaceAll(
                    imageName, seperateIt[1]);
                model.option6 = generateIt;
              }
              if (model.explanation != null &&
                  model.explanation!.contains(imageName)) {
                var seperateIt = dataUri.split("\"");
                String generateIt = model.explanation!.replaceAll(
                    imageName, seperateIt[1]);
                model.explanation = generateIt;
              }
              if (model.matchA != null && model.matchA!.contains(imageName)) {
                var seperateIt = dataUri.split("\"");
                String generateIt = model.matchA!.replaceAll(
                    imageName, seperateIt[1]);
                model.matchA = generateIt;
              }
              if (model.matchB != null && model.matchB!.contains(imageName)) {
                var seperateIt = dataUri.split("\"");
                String generateIt = model.matchB!.replaceAll(
                    imageName, seperateIt[1]);
                model.matchB = generateIt;
              }
              if (model.matchC != null && model.matchC!.contains(imageName)) {
                var seperateIt = dataUri.split("\"");
                String generateIt = model.matchC!.replaceAll(
                    imageName, seperateIt[1]);
                model.matchC = generateIt;
              }
            }
          }

          questionList.add(model);
        }
      }
    }catch(e)
    {

    }

    return questionList;
  }


  static Future<bool> getIsDownloadQuestions(int? onlineStudentAssignmentID) async{
     try {
       String whereClause = "${RoboAssessDBTableColumn
           .colDynamicTestOnlineStudentAssignmentId}= $onlineStudentAssignmentID  "
           " AND  "
           " ${RoboAssessDBTableColumn.colDynamicIsDownloadQuestions}= 1";

       bool isAvailable = await _isRecordExists(
           RoboAssessDBTableColumn.tableDynamicTest,
           columnName: RoboAssessDBTableColumn
               .colDynamicTestOnlineStudentAssignmentId,
           where: whereClause);
        if(isAvailable)
          {
             return true;
          }

     }catch(e)
    {

    }
     return false;
  }

  static Future<List<DynamicTestQuestionDetailModel>> getDynamicQuestionDetailList(String? code, String? deviceUniqueID, String? uniquePaperID)
  async{
    List<DynamicTestQuestionDetailModel> questionList = [];
    RoboAssessDBManager db = await RoboAssessDBManager.getInstance();
try {
  String query = '''
      SELECT * FROM ${RoboAssessDBTableColumn.tableDynamicQuestion} 
      WHERE ${RoboAssessDBTableColumn.colDynamicQuestionTestCode} = '$code' 
      ORDER BY ${RoboAssessDBTableColumn.colDynamicQuestionNumber};
    ''';
  final contentList = await db.rawQueryRows(query);

  if (contentList != null) {

    for(var content in  contentList)
      {
        DynamicTestQuestionDetailModel model=DynamicTestQuestionDetailModel()  ;
        model.questionId=content[RoboAssessDBTableColumn.colDynamicQuestionId];
        model.paperId=content[RoboAssessDBTableColumn.colDynamicPaperId];
        model.paperQuestionId=content[RoboAssessDBTableColumn.colDynamicPaperQuestionId];
        model.paperSectionId=content[RoboAssessDBTableColumn.colDynamicQuestionSectionId];
        model.answerSelected='';
        model.studentAnswer='';
        model.deviceUniqueID=deviceUniqueID;
        model.onlineStudentAssignmentPaperID=uniquePaperID;
        model.bonusMark=0;
        questionList.add(model);
      }

  }
}catch(e) {}
return  questionList;

  }

   static Future<String>  getCompletedTestUniqueID(int? lastAttemptTestNumber, int? studentAssignmentID) async{
     String strReturn = "";
     RoboAssessDBManager db = await RoboAssessDBManager.getInstance();

     String query = '''
      SELECT ${RoboAssessDBTableColumn.colDynamicTestIndividualDeviceUniqueId} 
      FROM ${RoboAssessDBTableColumn.tableDynamicTestIndividualDetails} 
      WHERE ${RoboAssessDBTableColumn.colDynamicTestIndividualAttemptNumber} = '$lastAttemptTestNumber' 
      AND ${RoboAssessDBTableColumn.colDynamicTestIndividualStudentAssignmentId} = '$studentAssignmentID' ;
    ''';

      try
          {
            var contentList = await db.rawQueryRows(query);
             for(var content in contentList??[] ){
              strReturn = content[RoboAssessDBTableColumn.colDynamicTestIndividualDeviceUniqueId] as String;
            }

          }catch(e)
     {

     }
      return  strReturn;

   }

    static Future<List<QuestionModel>> getQuestionList({
    required String testCode,
    required String uniqueTestAssignmentPaperID,
    required int onlineAssignmentID,
    required bool isOMR,
    required bool isRandom})
    async {
      RoboAssessDBManager db = await RoboAssessDBManager.getInstance();
      List<QuestionModel> questionList = [];
      String query;

      if (isRandom) {
        query = '''
      SELECT * FROM ${RoboAssessDBTableColumn.tableDynamicQuestion} a 
      LEFT JOIN ${RoboAssessDBTableColumn.tableDynamicTestQuestionDetails} b 
      ON a.QuestionID = b.QuestionID 
      AND b.OnlineStudentAssignmentPaperId = '$uniqueTestAssignmentPaperID' 
      LEFT JOIN ${RoboAssessDBTableColumn.tableDynamicTestRandomSequence} x 
      ON a.QuestionCode = x.${RoboAssessDBTableColumn
            .colDynamicTestRandomSequenceQuestionId} 
      AND a.DynamicQuestionOnlineassgnID = x.RandomSeqUserAssignmentID 
      WHERE a.${RoboAssessDBTableColumn
            .colDynamicQuestionTestCode} = '$testCode' 
      AND a.${RoboAssessDBTableColumn
            .colDynamicQuestionOnlineStudentAssignmentId} = $onlineAssignmentID
      ORDER BY x.${RoboAssessDBTableColumn.colDynamicTestRandomSequenceNumber};
    ''';
      } else {
        query = '''
      SELECT * FROM ${RoboAssessDBTableColumn.tableDynamicQuestion} a 
      LEFT JOIN ${RoboAssessDBTableColumn.tableDynamicTestQuestionDetails} b 
      ON a.QuestionID = b.QuestionID 
      AND b.OnlineStudentAssignmentPaperId = '$uniqueTestAssignmentPaperID' 
      WHERE a.${RoboAssessDBTableColumn
            .colDynamicQuestionTestCode} = '$testCode' 
      AND a.${RoboAssessDBTableColumn
            .colDynamicQuestionOnlineStudentAssignmentId} = $onlineAssignmentID 
      ORDER BY a.${RoboAssessDBTableColumn.colDynamicQuestionNumber};
    ''';
      }
      try {
        var contentList = await db.rawQueryRows(query);
        for (var content in contentList ?? []) {
          QuestionModel model = QuestionModel();
          model.questionCode =
          (content[RoboAssessDBTableColumn.colDynamicQuestionCode]);
          var questionCode = content[RoboAssessDBTableColumn
              .colDynamicQuestionCode];
          model.questionText =
          content[RoboAssessDBTableColumn.colDynamicQuestionText];
          bool isEncrypted = content[RoboAssessDBTableColumn
              .colDynamicIsEncrypted] == 1 ? true : false;
          if (isEncrypted) {
            if ((model.questionText?.isNotEmpty == true) &&
                (model.questionText != null)) {
              String key = Keys.adminTempKey; // Retrieve key from resources
              String? strIV;
              if (questionCode == null ||
                  (questionCode?.length ?? 0) < 16) {
                strIV = key;
              } else {
                strIV = questionCode?.substring(0, 16);
              }
              var strEncResponse = model.questionText.toString();
              var strDecResponse = await Base64Utils.callDartEncryption(
                  strEncResponse, strIV ?? "", key);
              model.questionText = strDecResponse;
            }
          }
          model.maxAnswers =
          content[RoboAssessDBTableColumn.colDynamicMaxAnswerAllowed];
          model.hasOptionalQuestion =
          content[RoboAssessDBTableColumn.colDynamicHasOptionalQuestions];
          model.questionType =
          content[RoboAssessDBTableColumn.colDynamicQuestionType];
          model.option1 =
          content[RoboAssessDBTableColumn.colDynamicQuestionOption1];
          model.option2 =
          content[RoboAssessDBTableColumn.colDynamicQuestionOption2];
          model.option3 =
          content[RoboAssessDBTableColumn.colDynamicQuestionOption3];
          model.option4 =
          content[RoboAssessDBTableColumn.colDynamicQuestionOption4];
          model.option5 =
          content[RoboAssessDBTableColumn.colDynamicQuestionOption5];
          model.option6 =
          content[RoboAssessDBTableColumn.colDynamicQuestionOption6];
          model.answerText =
          content[RoboAssessDBTableColumn.colDynamicQuestionAnswerText];
          model.rightAns =
          content[RoboAssessDBTableColumn.colDynamicQuestionRightAns];
          model.wrongAns =
          content[RoboAssessDBTableColumn.colDynamicQuestionWrongAns];
          model.skipMarks =
          content[RoboAssessDBTableColumn.colDynamicQuestionSkipMarks];
          model.productContentCodeAV = content[RoboAssessDBTableColumn
              .colDynamicQuestionProductContentCodeAV];
          model.startTime =
          content[RoboAssessDBTableColumn.colDynamicQuestionStartTime];
          model.endTime =
          content[RoboAssessDBTableColumn.colDynamicQuestionEndTime];
          model.explanation =
          content[RoboAssessDBTableColumn.colDynamicQuestionExplanation];
          model.paragraphText =
          content[RoboAssessDBTableColumn.colDynamicQuestionParagraphText];
          model.paragraphCode =
          content[RoboAssessDBTableColumn.colDynamicQuestionParagraphCode];
          model.instructions =
          content[RoboAssessDBTableColumn.colDynamicQuestionInsturction];
          model.matchA =
          content[RoboAssessDBTableColumn.colDynamicQuestionMatchA];
          model.matchB =
          content[RoboAssessDBTableColumn.colDynamicQuestionMatchB];
          model.matchC =
          content[RoboAssessDBTableColumn.colDynamicQuestionMatchC];
          model.sectionSequence =
          content[RoboAssessDBTableColumn.colDynamicQuestionSectionSeq];
          model.questionId =
          content[RoboAssessDBTableColumn.colDynamicQuestionId];
          model.paperQuestionId =
          content[RoboAssessDBTableColumn.colDynamicPaperQuestionId];
          model.paperId = content[RoboAssessDBTableColumn.colDynamicPaperId];
          model.sectionId =
          content[RoboAssessDBTableColumn.colDynamicQuestionSectionId];
          model.isEncrypted = isEncrypted;
          model.isFIBInteger =
          content[RoboAssessDBTableColumn.colDynamicQuestionFibType] == 1
              ? true
              : false;
          model.isTextualExpl =
          content[RoboAssessDBTableColumn.colDynamicQuestionIsTextualExpl] == 1
              ? true
              : false;

          // excute only if this is omr test
          if (isOMR) {
            if ((model.questionType?.equalsIgnoreCase(
                QuestionType.booleanChoice.value) == true)) {
              String? userOptions = content[RoboAssessDBTableColumn
                  .colDynamicTestQuestionStudentAnswer];
              model.selectedOptionNo = userOptions;
              if (userOptions?.isNotEmpty == true && userOptions != null) {
                String userBooleanAns = userOptions.equalsIgnoreCase("1")
                    ? "1"
                    : "0";
                model.selectedOptionNo = userBooleanAns;
              }
            }
            if ((model.questionType?.equalsIgnoreCase(
                QuestionType.multipleChoice.value) == true)) {
              String? strUserSelectedOption = model.selectedOptionNo;
              if (strUserSelectedOption != null &&
                  strUserSelectedOption.isNotEmpty) {
                List<String> arrIndMultiChoice = strUserSelectedOption.split(
                    ',');
                model.multipleSelectedOption = arrIndMultiChoice;
              }
            }
            if (isOMR &&
                (model.questionType?.equalsIgnoreCase(QuestionType.fib.value) ==
                    true)) {
              String? strUserSelectedOptions = model.selectedOptionNo;
              if (strUserSelectedOptions != null &&
                  strUserSelectedOptions.isNotEmpty) {
                List<String> userOptions = strUserSelectedOptions.split(',');
                HashMap<int, int> values = HashMap<int, int>();
                for (int j = 0; j < userOptions.length; j++) {
                  values[j] = int.parse(userOptions[j]);
                }
                model.hashMapFIBValues = values;
                model.selectedOptionNo =
                    strUserSelectedOptions.replaceAll(",", "");
              }
            }
            if (isOMR && (model.questionType?.equalsIgnoreCase(
                QuestionType.matchColumn.value) == true)) {
              String? strUserSelectedOptions = model.selectedOptionNo;
              if (strUserSelectedOptions != null &&
                  strUserSelectedOptions.isNotEmpty) {
                List<String> userOptions = strUserSelectedOptions.split(',');
                HashMap<int, List<String>> values = HashMap<int,
                    List<String>>();

                for (int j = 0; j < userOptions.length; j++) {
                  if (userOptions[j].isNotEmpty) {
                    List<String> strInnerOptions = userOptions[j].split(':');
                    if (strInnerOptions.isNotEmpty) {
                      values[j + 1] = List<String>.from(strInnerOptions);
                    }
                  }
                }
                model.hashMapMatchColumnValues = values;
              }
            }
          } else {
            model.selectedOptionNo = content[RoboAssessDBTableColumn
                .colDynamicTestQuestionStudentAnswer];
          }

          model.userAnswerOrder =
          content[RoboAssessDBTableColumn.colDynamicTestQuestionAnswerSelected];
          model.isSkip =
          content[RoboAssessDBTableColumn.colDynamicTestQuestionSkipped] == 1
              ? true
              : false;
           var duration =content[RoboAssessDBTableColumn.colDynamicTestQuestionTimeSpent];
           if(duration!="null") {
             model.questionDuration =duration;
           }
          model.isAnswerCorrect = content[RoboAssessDBTableColumn
              .colDynamicTestQuestionAnsweredCorrect] == 1 ? true : false;
          model.isMarkForReview = content[RoboAssessDBTableColumn
              .colDynamicTestQuestionMarkForReview] == 1 ? true : false;
          model.isSubmit = content[RoboAssessDBTableColumn
              .colDynamicTestQuestionQuestionSubmitted] == 1 ? true : false;


          model.optionCount =
          content[RoboAssessDBTableColumn.colDynamicOptionCount];
          model.columnACount =
          content[RoboAssessDBTableColumn.colDynamicColumnACount];
          model.columnBCount =
          content[RoboAssessDBTableColumn.colDynamicColumnBCount];
          model.columnCCount =
          content[RoboAssessDBTableColumn.colDynamicColumnCCount];

          if (!isOMR) {
            String queryQuestionImage = " SELECT ImageName, DataUri FROM ${RoboAssessDBTableColumn
                .tableDynamicQuestionImage} WHERE ${RoboAssessDBTableColumn
                .colDynamicQuestionImageCode} = '${model.questionCode}'";

            final imageContentList = await db.rawQueryRows(queryQuestionImage);
            if (imageContentList != null) {
              for (var imageContent in imageContentList) {
                String imageName = imageContent['ImageName'] ?? "";
                String dataUri = imageContent['DataUri'] ?? "";

                if (model.paragraphText != null &&
                    model.paragraphText!.contains(imageName ?? "")) {
                  var seperateIt = dataUri.split("\"");
                  try {
                    String generateIt = model.paragraphText!.replaceAll(
                        imageName, seperateIt[1]);
                    model.paragraphText = generateIt;
                  } catch (e) {
                    AppLogger.log(
                        "error in paragraphText --> ${e.toString()}");
                  }
                }
                if (model.questionText != null &&
                    model.questionText!.contains(imageName)) {
                  var seperateIt = dataUri.split("\"");
                  String generateIt = model.questionText!.replaceAll(
                      imageName, seperateIt[1]);
                  model.questionText = generateIt;
                }

                if (model.option1 != null &&
                    model.option1!.contains(imageName)) {
                  var seperateIt = dataUri.split("\"");
                  String generateIt = model.option1!.replaceAll(
                      imageName, seperateIt[1]);
                  model.option1 = generateIt;
                }
                if (model.option2 != null &&
                    model.option2!.contains(imageName)) {
                  var seperateIt = dataUri.split("\"");
                  String generateIt = model.option2!.replaceAll(
                      imageName, seperateIt[1]);
                  model.option2 = generateIt;
                }
                if (model.option3 != null &&
                    model.option3!.contains(imageName)) {
                  var seperateIt = dataUri.split("\"");
                  String generateIt = model.option3!.replaceAll(
                      imageName, seperateIt[1]);
                  model.option3 = generateIt;
                }
                if (model.option4 != null &&
                    model.option4!.contains(imageName)) {
                  var seperateIt = dataUri.split("\"");
                  String generateIt = model.option4!.replaceAll(
                      imageName, seperateIt[1]);
                  model.option4 = generateIt;
                }
                if (model.option5 != null &&
                    model.option5!.contains(imageName)) {
                  var seperateIt = dataUri.split("\"");
                  String generateIt = model.option5!.replaceAll(
                      imageName, seperateIt[1]);
                  model.option5 = generateIt;
                }
                if (model.option6 != null &&
                    model.option6!.contains(imageName)) {
                  var seperateIt = dataUri.split("\"");
                  String generateIt = model.option6!.replaceAll(
                      imageName, seperateIt[1]);
                  model.option6 = generateIt;
                }
                if (model.explanation != null &&
                    model.explanation!.contains(imageName)) {
                  var seperateIt = dataUri.split("\"");
                  String generateIt = model.explanation!.replaceAll(
                      imageName, seperateIt[1]);
                  model.explanation = generateIt;
                }
                if (model.matchA != null &&
                    model.matchA!.contains(imageName)) {
                  var seperateIt = dataUri.split("\"");
                  String generateIt = model.matchA!.replaceAll(
                      imageName, seperateIt[1]);
                  model.matchA = generateIt;
                }
                if (model.matchB != null &&
                    model.matchB!.contains(imageName)) {
                  var seperateIt = dataUri.split("\"");
                  String generateIt = model.matchB!.replaceAll(
                      imageName, seperateIt[1]);
                  model.matchB = generateIt;
                }
                if (model.matchC != null &&
                    model.matchC!.contains(imageName)) {
                  var seperateIt = dataUri.split("\"");
                  String generateIt = model.matchC!.replaceAll(
                      imageName, seperateIt[1]);
                  model.matchC = generateIt;
                }
              }
            }

            questionList.add(model);
          }
        }


      }catch(e)
      {
AppLogger.log(e.toString());
      }

 return questionList;

    }

static Future<void> updateTestStatedStatus(String deviceUniqId)
async{
  RoboAssessDBManager db = await RoboAssessDBManager.getInstance();
  try{
    Map<String,dynamic> cv={
      RoboAssessDBTableColumn.colDynamicTestIndividualIsStartedByUser:1
    };

    String whereClause = "${RoboAssessDBTableColumn
        .colDynamicTestIndividualDeviceUniqueId}= '${deviceUniqId}'";

    await db.updateWithConfig(
      RoboAssessDBTableColumn.tableDynamicTestIndividualDetails,
      cv,
      whereClause,
    );

  }catch(e)
  {
    AppLogger.log(e.toString());
  }
}

static  Future<void> updateDynamicTestQuestionDetails(DynamicTestQuestionDetailModel model)async{
  RoboAssessDBManager db = await RoboAssessDBManager.getInstance();
  try {
    Map<String, dynamic> cv = {
      RoboAssessDBTableColumn.colDynamicTestQuestionStudentAnswer: model.studentAnswer,
      RoboAssessDBTableColumn.colDynamicTestQuestionAnswerSelected: model.answerSelected,
      RoboAssessDBTableColumn.colDynamicTestQuestionTimeSpent: model.timeSpent.toString(),
      RoboAssessDBTableColumn.colDynamicTestQuestionSkipped: model.studentAnswer != null?0:model.isQuestionSkipped==true?1:0,
      RoboAssessDBTableColumn.colDynamicTestQuestionAttemptedAnswer: model.attemptedAnswer,
      RoboAssessDBTableColumn.colDynamicTestQuestionAnsweredCorrect: model.isAnsweredCorrect==true?1:0,
      RoboAssessDBTableColumn.colDynamicTestQuestionMarks: model.questionMarks.toString(),
      RoboAssessDBTableColumn.colDynamicTestQuestionMarksObtained: model.questionMarksObtained,
      RoboAssessDBTableColumn.colDynamicTestQuestionTextualSolutionViewed: model.isTextualSolnViewed,
      RoboAssessDBTableColumn.colDynamicTestQuestionAvSolutionView: model.isAVSolnViewed,
      RoboAssessDBTableColumn.colDynamicTestQuestionTaTsolutionViewed: model.isTATSolnViewed,
      RoboAssessDBTableColumn.colDynamicTestQuestionQuestionSubmitted: model.isQuestonSubmitted,
      RoboAssessDBTableColumn.colDynamicTestQuestionCorrectToIncorrect: model.correctToIncorrect,
      RoboAssessDBTableColumn.colDynamicTestQuestionIncorrectToCorrect: model.incorrectToCorrect,
      RoboAssessDBTableColumn.colDynamicTestQuestionIncorrectToIncorrect: model.incorrectToIncorrect,
      RoboAssessDBTableColumn.colDynamicTestQuestionCorrectToUnanswered: model.correctToUnanswered,
      RoboAssessDBTableColumn.colDynamicTestQuestionIncorrectToUnanswered: model.inCorrectToUnanswered,
      RoboAssessDBTableColumn.colDynamicTestQuestionMarkForReview: model.markforReview==true?1:0,
      RoboAssessDBTableColumn.colDynamicTestQuestionAnsweredMarkedForReview: model.answeredMarkedforReview==true?1:0,
      RoboAssessDBTableColumn.colDynamicTestQuestionBonusMark: model.bonusMark,
    };
    String whereClause = "${RoboAssessDBTableColumn
        .colDynamicTestQuestionQuestionId}= '${model.questionId}' AND ${RoboAssessDBTableColumn.colDynamicTestQuestionStudentAssignmentPaperId} = '${model.onlineStudentAssignmentPaperID}' ";

    await db.updateWithConfig(
      RoboAssessDBTableColumn.tableDynamicTestQuestionDetails,
      cv,
      whereClause,
    );

  }catch(e)
  {
    AppLogger.log(e.toString());

  }
}

  static  Future<void> insertDynTestDetailIfRecordNotExists({required List<QuestionModel> question, required String deviceUniqueId, required String testStudentAssignmentPaperID, required bool isUpdate})async{
    RoboAssessDBManager db = await RoboAssessDBManager.getInstance();
 try{
    for( var model in question){
      Map<String, dynamic> cv = {
        RoboAssessDBTableColumn.colDynamicTestQuestionUniqueDeviceId: deviceUniqueId,
        RoboAssessDBTableColumn.colDynamicTestQuestionStudentAssignmentPaperId: testStudentAssignmentPaperID,
        RoboAssessDBTableColumn.colDynamicTestQuestionPaperQuestionId: model.paperQuestionId,
        RoboAssessDBTableColumn.colDynamicTestQuestionPaperId: model.paperId,
        RoboAssessDBTableColumn.colDynamicTestQuestionQuestionId: model.questionId,
        RoboAssessDBTableColumn.colDynamicTestQuestionPaperSectionId: model.sectionId,
        RoboAssessDBTableColumn.colDynamicTestQuestionBonusMark: "0",
        RoboAssessDBTableColumn.colDynamicTestQuestionStudentAnswer: model.selectedOptionNo,
        RoboAssessDBTableColumn.colDynamicTestQuestionAnswerSelected: model.userAnswerOrder,
        RoboAssessDBTableColumn.colDynamicTestQuestionTimeSpent: model.questionDuration,
        RoboAssessDBTableColumn.colDynamicTestQuestionSkipped: model.isSkip,
        RoboAssessDBTableColumn.colDynamicTestQuestionAttemptedAnswer: "0",
        RoboAssessDBTableColumn.colDynamicTestQuestionAnsweredCorrect: model.isAnswerCorrect,
        RoboAssessDBTableColumn.colDynamicTestQuestionMarks: model.rightAns,
        RoboAssessDBTableColumn.colDynamicTestQuestionMarksObtained: model.skipMarks,
        RoboAssessDBTableColumn.colDynamicTestQuestionTextualSolutionViewed: "0",
        RoboAssessDBTableColumn.colDynamicTestQuestionAvSolutionView: "0",
        RoboAssessDBTableColumn.colDynamicTestQuestionTaTsolutionViewed:"0",
        RoboAssessDBTableColumn.colDynamicTestQuestionQuestionSubmitted:"0",
        RoboAssessDBTableColumn.colDynamicTestQuestionCorrectToIncorrect:"0",
        RoboAssessDBTableColumn.colDynamicTestQuestionIncorrectToCorrect:"0",
        RoboAssessDBTableColumn.colDynamicTestQuestionIncorrectToIncorrect: "0",
        RoboAssessDBTableColumn.colDynamicTestQuestionCorrectToUnanswered:"0",
        RoboAssessDBTableColumn.colDynamicTestQuestionIncorrectToUnanswered: "0",
        RoboAssessDBTableColumn.colDynamicTestQuestionMarkForReview: "0",
        RoboAssessDBTableColumn.colDynamicTestQuestionAnsweredMarkedForReview: (model.selectedOptionNo!=null && (model.selectedOptionNo?.isNotEmpty==true) && model.isMarkForReview==true ) ? true :false,
      };

      String whereClause = "${RoboAssessDBTableColumn
          .colDynamicTestQuestionQuestionId}= '${model.questionId}'  "
          " AND  "
          " ${RoboAssessDBTableColumn.colDynamicTestQuestionUniqueDeviceId}= '$deviceUniqueId'";

      bool isAvailable = await _isRecordExists(
          RoboAssessDBTableColumn.tableDynamicTestQuestionDetails,
          columnName: RoboAssessDBTableColumn
              .colDynamicTestQuestionQuestionId,
          where: whereClause);
      if(isAvailable){
        if(isUpdate){
         await db.updateWithConfig(RoboAssessDBTableColumn.tableDynamicTestQuestionDetails, cv, whereClause);
        }
      }else{
        await  db.insertWithConfig( RoboAssessDBTableColumn.tableDynamicTestQuestionDetails, cv);
      }
    }

 }catch(e){
   AppLogger.log(e.toString());

 }
  }


}

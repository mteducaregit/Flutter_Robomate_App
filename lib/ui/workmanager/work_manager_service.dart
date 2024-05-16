import 'dart:convert';
import 'dart:io';

import 'package:dio/src/response.dart';
import 'package:path_provider/path_provider.dart';
import 'package:robomate/helpers/app_common.dart';
import 'package:robomate/models/lecture_model.dart';
import 'package:robomate/models/questiom_image_model.dart';
import 'package:robomate/models/question_model.dart';
import 'package:robomate/models/test_model.dart';
import 'package:robomate/repository/sync_repo.dart';
import 'package:robomate/storage/db_manager.dart';
import 'package:robomate/utils/course_db_table_column.dart';
import 'package:robomate/utils/utils.dart';
import 'package:sqflite/sqflite.dart';
import 'package:workmanager/workmanager.dart';
import '../../helpers/db_helper/course_db_helper.dart';
import '../../models/VNoteModel.dart';
import '../../models/lesson_plan_model.dart';
import '../../models/lms_model.dart';
import '../../models/product_content_details_model.dart';
import '../../models/user_activity_content_details_model.dart';
import '../../models/user_activity_lecture_details_model.dart';
import '../../models/user_activity_test_details_model.dart';
import '../../storage/app_shared_pref.dart';
import '../../utils/enums/question_type.dart';
import '../../utils/service_action.dart';
import '../../utils/session_manager.dart';

class WorkManagerService {
  AppSharedPref pref = AppSharedPref.instance;

  static final WorkManagerService instance = WorkManagerService();
  SyncRepository syncRepository = SyncRepository();
  static void setupWorkManager() {
    final workManagerService = WorkManagerService();
    workManagerService.initializeWorkManager();
  }

  void initializeWorkManager() {
    Workmanager().initialize(
      callBackDispatcher,
      isInDebugMode: true,
    );
  }

  Future<String?> getProductDatabasePath() async {
    try {
      String? externalDir = await getDatabasesPath();
      if (Platform.isIOS) {
        externalDir = (await getApplicationSupportDirectory()).path;
      }
      String directory =
          "$externalDir${Platform.pathSeparator}${SessionManager.instance.selectedProduct.productCode}";
      AppLogger.log("getProductDatabasePath directory:$directory");
      return directory;
    } catch (e) {
      AppLogger.log(e.toString());
      return null;
    }
  }

  __handleActionUploadUserActivity({
    String? productContentCode,
    String? productCode,
    String? userCode,
  }) async {
    try {
      CourseDBHelper.dbPath = await getProductDatabasePath() ?? '';
      CourseDBHelper.dbName =
          '${SessionManager.instance.selectedProduct.productCode}.db';
      List<UserActivityContentDetailModel>? activityList = [];
      await CourseDBHelper.getStudentActivityDetails(
              userCode ?? "", productContentCode ?? "")
          .then((value) {
        activityList = value;
      });
      for (UserActivityContentDetailModel data in activityList ?? []) {
        syncRepository.sendContentAccessDetails(data).then((value) async {
          Map<String, dynamic> obj = value.data[0];
          if (obj.toString().contains("Success")) {
            String oldSummeryID =
                obj.containsKey("OldSummaryID") ? obj["OldSummaryID"] : "";
            await CourseDBHelper.updateSyncStatus(
                    CourseDBTableColumn.tableStudentConActIndDetails,
                    CourseDBTableColumn
                        .columnStudentConActIndDetailsIndividualId,
                    data.userActivityIndividualID ?? "",
                    CourseDBTableColumn.columnStudentConActIndDetailsIsSync)
                .then((value) {
              if (value) {
                pref.activityUploadDiff = 0;
              }
            });

            if (oldSummeryID.isNotEmpty) {
              await CourseDBHelper.updateSummeryID(
                      CourseDBTableColumn.tableStudentConActSumDetails,
                      CourseDBTableColumn.columnStudentConActSummaryId,
                      data.userActivitySummaryID ?? "",
                      CourseDBTableColumn.columnStudentConActSummaryId,
                      oldSummeryID)
                  .then((value) {
                if (value) {
                  pref.activityUploadDiff = 0;
                }
              });
            }
          }
        });
      }
    } catch (e) {}
  }

  _handleActionUploadUserLecture({
    String? lectureCode,
    String? userCode,
  }) async {
    try {
      CourseDBHelper.dbPath = await getProductDatabasePath() ?? '';
      CourseDBHelper.dbName =
          '${SessionManager.instance.selectedProduct.productCode}.db';

      List<UserActivityLectureDetailModel>? contentList =
          await CourseDBHelper.getLectureDetails(
              lectureCode: lectureCode ?? "", userCode: userCode ?? "");
      for (UserActivityLectureDetailModel data in contentList ?? []) {
        syncRepository
            .sendStudentLectureActivityDetails(data)
            .then((value) async {
          Map<String, dynamic> obj = value.data[0];
          if (obj.toString().contains("Success")) {
            String oldSummeryID =
                obj.containsKey("OldSummaryID") ? obj["OldSummaryID"] : "";
            await CourseDBHelper.updateSyncStatus(
                    CourseDBTableColumn.tableStudentConActIndDetails,
                    CourseDBTableColumn
                        .columnStudentConActIndDetailsIndividualId,
                    data.lectureID ?? "",
                    CourseDBTableColumn.columnStudentConActIndDetailsIsSync)
                .then((value) {
              if (value) {
                pref.lectureUploadDiff = 0;
              }
            });
          }
        });
      }
    } catch (e) {}
  }

  _handleActionUploadUserTest({
    String? testCode,
    String? userCode,
  }) async {
    try {
      CourseDBHelper.dbPath = await getProductDatabasePath() ?? '';
      CourseDBHelper.dbName =
          '${SessionManager.instance.selectedProduct.productCode}.db';

      List<UserActivityTestDetailModel>? contentList =
          await CourseDBHelper.getStudentTestDetails(
              testCode: testCode ?? "", userCode: userCode ?? "");

      for (UserActivityTestDetailModel data in contentList ?? []) {
        syncRepository.sendTestActivityDetails(data).then((value) async {
          Map<String, dynamic> obj = value.data[0];
          if (obj.toString().contains("Success")) {
            String oldSummeryID =
                obj.containsKey("OldSummaryID") ? obj["OldSummaryID"] : "";
            await CourseDBHelper.updateSyncStatusOfObjectiveTest(
                    data, oldSummeryID)
                .then((value) {
              if (value) {
                pref.testScoreUploadDiff = 0;
              }
            });
          }
        });
      }
    } catch (e) {}
  }

  _handleActionVNoteUpload({
    String? courseCode,
    String? productCode,
    String? userCode,
  }) async {
    try {
      CourseDBHelper.dbPath = await getProductDatabasePath() ?? '';
      CourseDBHelper.dbName =
          '${SessionManager.instance.selectedProduct.productCode}.db';

      List<VNotesModel>? contentList = await CourseDBHelper.getVNoteData(
          courseCode: courseCode ?? "",
          productCode: productCode ?? "",
          userCode: userCode ?? "");

      syncRepository
          .sendVNoteList(
              contentList ?? [],
              SessionManager.instance.userModel.userCode ?? "",
              SessionManager.instance.selectedProduct.courseCode ?? "")
          .then((value) async {
        Map<String, dynamic> _obj = value.data[0];
        try {
          Map<String, dynamic> obj = jsonDecode(_obj.toString());
          List<dynamic> arrVNoteIDs = obj['VNoteIDs'];
          if (arrVNoteIDs.isNotEmpty) {
            for (int i = 0; i < arrVNoteIDs.length; i++) {
              String vNoteID = arrVNoteIDs[i];
              await CourseDBHelper.updateVNoteSyncStatus(vNoteId: vNoteID);
            }
          }
        } catch (e) {
          print(e);
        }
      });
    } catch (e) {}
  }

  _handleActionDownloadContentStructure({
    String? courseCode,
    String? productCode,
    String? userCode,
  }) async {
    try {
      CourseDBHelper.dbPath = await getProductDatabasePath() ?? '';
      CourseDBHelper.dbName =
          '${SessionManager.instance.selectedProduct.productCode}.db';

      String strLastModDate = pref.contentStructureLastDownloadDate ?? "";
      if (strLastModDate.isNotEmpty) {
        syncRepository
            .getContentStructure(
                date: strLastModDate,
                courseId: courseCode,
                productId: productCode)
            .then((value) async {
          try {
            LMSModel model = LMSModel.fromJson(value.data);
            CourseDBHelper.insertContentStructure(model);
            if (model.ludt != null) {
              pref.contentStructureLastDownloadDate = model.ludt;
            }

            pref.contentStructureDownloadDiff = 0;
          } catch (e) {
            AppLogger.log(e.toString());
          }
        });
      }
    } catch (e) {}
  }

  handleActionDownloadTest({
    String? courseCode,
    String? productCode,
    String? userCode,
  }) async {
    try {
      CourseDBHelper.dbPath = await getProductDatabasePath() ?? '';
      CourseDBHelper.dbName =
          '${SessionManager.instance.selectedProduct.productCode}.db';
      List<TestModel> testList = [];

      syncRepository
          .getTestDetails(
        date: pref.testLastDownloadDate,
        courseId: courseCode,
      )
          .then((value) async {
        /*    List<TestModel> addTestList = List<TestModel>.from(
            value.data["add"].map((x) => TestModel.fromJson(x)));*/
        for (var data in value.data["add"]) {
          TestModel test = TestModel();

          test.testTypeCode = data["TestTypeCode"];
          test.subjectiveTestHtml = data["SubjectiveTestHtml"];
          test.isPPTSolution = data["IsPPTSolution"];
          test.paperQuestionCode = data["PaperQuestionCode"];
          test.testName = data["TestName"];
          test.paperTotalMarks = data["PaperTotalMarks"];
          test.paperName = data["PaperName"];
          test.testCode = data["TestCode"];
          test.testDirections = data["TestDirections"];
          test.paperTotalQuestion = data["PaperTotalQuestion"];
          test.testTypeName = data["TestTypeName"];
          test.isAVSolution = data["IsAVSolution"];
          test.isTextSolution = data["IsTextSolution"];
          test.paperTotalDuration = data["PaperTotalDuration"];
          test.instructions = data["Instructions"];
          test.difficultyLevel = data["DifficultyLevel"];
          test.testCategoryCode = data["TestCategoryCode"];
          test.pQMarks = data["PQMarks"];
          test.paperCode = data["PaperCode"];
          test.isQuestionUpdate = data["QuestionUpdate"];

          testList.add(test);
        }
        // TestModel addTest = value.data['add'].map((x) => TestModel.fromMap(x));
        //  testList.addAll(addTestList);
        /*  List<TestModel> updTestList = List<TestModel>.from(
            value.data["upd"].map((x) => TestModel.fromJson(x)));*/

        for (var data in value.data["upd"]) {
          TestModel test = TestModel();

          test.testTypeCode = data["TestTypeCode"];
          test.subjectiveTestHtml = data["SubjectiveTestHtml"];
          test.isPPTSolution = data["IsPPTSolution"];
          test.paperQuestionCode = data["PaperQuestionCode"];
          test.testName = data["TestName"];
          test.paperTotalMarks = data["PaperTotalMarks"];
          test.paperName = data["PaperName"];
          test.testCode = data["TestCode"];
          test.testDirections = data["TestDirections"];
          test.paperTotalQuestion = data["PaperTotalQuestion"];
          test.testTypeName = data["TestTypeName"];
          test.isAVSolution = data["IsAVSolution"];
          test.isTextSolution = data["IsTextSolution"];
          test.paperTotalDuration = data["PaperTotalDuration"];
          test.instructions = data["Instructions"];
          test.difficultyLevel = data["DifficultyLevel"];
          test.testCategoryCode = data["TestCategoryCode"];
          test.pQMarks = data["PQMarks"];
          test.paperCode = data["PaperCode"];
          test.isQuestionUpdate = data["QuestionUpdate"];

          testList.add(test);
        }
        //   TestModel updTest = value.data['upd'].map((x) => TestModel.fromMap(x));
        // testList.addAll(updTestList);

        List<String> deleteList = value.data['del'].map((x) => x.toString());

        for (String testCode in deleteList) {
          await CourseDBHelper.deleteTestDetails(testCode);
        }
        if (value.data['del'].toString().isNotEmpty) {
          pref.testLastDownloadTempDate = value.data['del'];
        }

        if (testList.isNotEmpty) {
          await CourseDBHelper.manipulateTestData(testList);
        }

        if (!(SessionManager.instance.selectedProduct.isOnline == false)) {
          for (int i = 0; i < testList.length; i++) {
            try {
              syncRepository
                  .getTestQuestionDetails(
                      date: "Downloading Test ${i + 1} of ${testList.length}",
                      testCode: testList.elementAtOrNull(i)?.testCode)
                  .then((value) {
                testList.removeLast();
                setUserTestQuestionData(value);
                if (testList.length > 0) {
                  String? tempDate = pref.testLastDownloadTempDate;
                  if (tempDate != null) {
                    pref.testLastDownloadDate = tempDate;
                    pref.testDownloadDiff = 0;
                  }
                }
              });
            } catch (e) {
              testList.removeLast();
              if (testList.length > 0) {
                String? tempDate = pref.testLastDownloadTempDate;
                if (tempDate != null) {
                  pref.testLastDownloadDate = tempDate;
                  pref.testDownloadDiff = 0;
                }
              }
            }
          }
        }
      });
    } catch (e) {}
  }

  handleActionDownloadLectureSchedule({
    String? courseCode,
    String? productCode,
    String? userCode,
  }) async {
    try {
      CourseDBHelper.dbPath = await getProductDatabasePath() ?? '';
      CourseDBHelper.dbName =
          '${SessionManager.instance.selectedProduct.productCode}.db';

      syncRepository
          .getUserLectureScheduleDetails(
              date: pref.lectureLastDownloadDate,
              userCode: SessionManager.instance.userModel.userCode,
              courseCode: SessionManager.instance.selectedProduct.courseCode)
          .then((value) {
        setUserLectureDetails(value.data);
      });
    } catch (e) {}
  }

  handleActionTestActivation({
    String? courseCode,
    String? productCode,
    String? userCode,
  }) async {
    try {
      CourseDBHelper.dbPath = await getProductDatabasePath() ?? '';
      CourseDBHelper.dbName =
          '${SessionManager.instance.selectedProduct.productCode}.db';

      syncRepository
          .getTestActivation(
              date: pref.testActivationLastDownloadDate,
              userCode: SessionManager.instance.userModel.userCode,
              courseCode: SessionManager.instance.selectedProduct.courseCode)
          .then((value) {
        setUserTestActivationDetails(value.data);
      });
    } catch (e) {}
  }

  setUserLectureDetails(data) async {
    List<LectureModel> lectureList = [];

    List<LectureModel> addLectureList = List<LectureModel>.from(
        data["add"].map((x) => LectureModel.fromJson(x)));
    lectureList.addAll(addLectureList);
    List<LectureModel> updLectureList = List<LectureModel>.from(
        data["upd"].map((x) => LectureModel.fromJson(x)));
    lectureList.addAll(updLectureList);

    List<String> deleteList = data['del'].map((x) => x.toString());

    for (String testCode in deleteList) {
      await CourseDBHelper.deleteCustomLectureDetails(testCode);
      await CourseDBHelper.deleteLectureDetails(testCode);
    }
    List<LessonPlanModel> lesson = List<LessonPlanModel>.from(
        data["CustomLP"].map((x) => LessonPlanModel.fromJson(x)));

    if (data['lud'].toString().isNotEmpty) {
      pref.lectureLastDownloadDate = data['lud'];
    }
    CourseDBHelper.insertUserLectureDetails(lectureList, lesson);
    pref.lectureDownloadDiff = 0;
  }

  setUserTestActivationDetails(data) async {
    List<String?> testList = [];
    for (var testActivation in data["add"]) {
      List<String?> stringList = [];
      stringList[0] = testActivation["ProductContentCode"];
      stringList[1] = testActivation["TestStatus"];
      stringList[2] = testActivation["SolutionStatus"];
      List<String?>? names =
          await CourseDBHelper.getSubjectNameOfTest(stringList[0] ?? "");
      stringList[3] = names != null ? names[0] ?? "" : "";
      stringList[4] = names != null ? names[1] ?? "" : "";
      stringList[5] = testActivation["BatchCode"];
      stringList[6] = testActivation["CenterCode"];
      testList.addAll(stringList);
    }

    for (var testActivation in data["upd"]) {
      List<String?> stringList = [];
      stringList[0] = testActivation["ProductContentCode"];
      stringList[1] = testActivation["TestStatus"];
      stringList[2] = testActivation["SolutionStatus"];
      List<String?>? names =
          await CourseDBHelper.getSubjectNameOfTest(stringList[0] ?? "");
      stringList[3] = names != null ? names[0] ?? "" : "";
      stringList[4] = names != null ? names[1] ?? "" : "";
      stringList[5] = testActivation["BatchCode"];
      stringList[6] = testActivation["CenterCode"];
      testList.addAll(stringList);
    }

    if (data['lud'].toString().isNotEmpty) {
      pref.testActivationLastDownloadDate = data['lud'];
    }
  }

  setUserTestQuestionData(Response value) async {
    List<QuestionModel> questionList = [];
    List<QuestionImageModel> questionImageList = [];
    String? pdfUrl;

    try {
      pdfUrl = value.data["TestPaperURL"];

      for (var addObjQuestion in value.data["qadd"] ?? []) {
        QuestionModel question = QuestionModel();
        question.questionCode = addObjQuestion["QuestionCode"];
        question.hasOptionalQuestion =
            addObjQuestion["HasOptionalQuestions"] ?? false == true ? 1 : 0;
        question.maxAnswers = addObjQuestion["MaxAnswerallow"];
        question.paperQuestionId = addObjQuestion["PaperQuestionID"];
        question.wrongAns = addObjQuestion["IncorrectMark"];
        question.rightAns = addObjQuestion["CorrectMark"];
        question.questionType = addObjQuestion["QuestionTypeCode"];
        var questionOption = addObjQuestion["Options"];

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

        question.skipMarks = addObjQuestion["SkipMark"];
        question.questionText = addObjQuestion["QuestionText"];
        question.explanation = addObjQuestion["Explanation"];
        question.isAVExpl =
            addObjQuestion["IsAVSolution"] == true ? true : false;
        question.isTextualExpl =
            addObjQuestion["IsTextSolution"] == true ? true : false;

        if (question.questionType
            .toString()
            .equalsIgnoreCase(QuestionType.MATCHCOLUMN.getName)) {
          String answer = addObjQuestion["Answer"];
          if (answer.isNotEmpty) {
            String sortedAnswer = Utils.generateSortedAnswer(answer);
            question.answerText = sortedAnswer;
          }
        } else {
          question.answerText = addObjQuestion["Answer"];
        }

        question.productContentCodeAV = addObjQuestion["ProductContentCodeAV"];
        question.productContentCodeTAT =
            addObjQuestion["ProductContentCodeTAT"];
        question.startTime = addObjQuestion["StartTime"];
        question.endTime = addObjQuestion["EndTime"];
        question.paragraphText = addObjQuestion["ParagraphText"];
        question.paragraphCode = addObjQuestion["ParagraphCode"] ?? "";
        question.instructions = addObjQuestion["Direction"];
        question.matchA = addObjQuestion["ColumnA"];
        question.matchB = addObjQuestion["ColumnB"];
        question.matchC = addObjQuestion["ColumnC"];
        question.sectionId = int.tryParse(addObjQuestion["PaperSectionID"]);
        question.sectionName = addObjQuestion["SectionName"];
        question.sectionSequence = addObjQuestion["SectionSequence"];
        question.questionNo = int.tryParse(addObjQuestion["QuestionNo"]);
        question.paperId = int.tryParse(addObjQuestion["PaperID"]);
        question.isFIBInteger =
            addObjQuestion["IsIntegerType"] == true ? true : false;
        question.optionCount = int.tryParse(addObjQuestion["OptionCount"]);
        question.columnACount = int.tryParse(addObjQuestion["ColumnACount"]);
        question.columnBCount = int.tryParse(addObjQuestion["ColumnBCount"]);
        question.columnCCount = int.tryParse(addObjQuestion["ColumnCCount"]);
        questionList.add(question);
      }

      for (var updObjQuestion in value.data["qupd"] ?? []) {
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

      /* for( var questionCode in value.data["qdel"] ?? [])
        {

        }*/
      for (var imgAdd in value.data["qimgadd"] ?? []) {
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

      for (var imgUpd in value.data["qimgupd"] ?? []) {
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
    } catch (e) {}

    if (questionList.isNotEmpty) {
      CourseDBHelper.dbPath = await getProductDatabasePath() ?? '';
      CourseDBHelper.dbName =
          '${SessionManager.instance.selectedProduct.productCode}.db';
      await CourseDBHelper.manipulateTestQuestionData(questionList);
    }
  }
}

void callBackDispatcher() {
  Workmanager().executeTask((taskName, inputData) {
    AppLogger.log("callBackDispatcher : $taskName");
    switch (taskName) {
      case ServiceAction.actionUserUploadActivity:
        var productContentCode = inputData?["productContentCode"];
        var productCode = inputData?["productCode"];
        var userCode = inputData?["userCode"];
        WorkManagerService.instance.__handleActionUploadUserActivity(
          productContentCode: productContentCode,
          productCode: productCode,
          userCode: userCode,
        );
        break;
      case ServiceAction.actionUserUploadTest:
        var testCode = inputData?["testCode"];
        var userCode = inputData?["userCode"];
        WorkManagerService.instance._handleActionUploadUserTest(
          testCode: testCode,
          userCode: userCode,
        );

        break;

      case ServiceAction.actionUserUploadLecture:
        var lectureCode = inputData?["lectureCode"];
        var userCode = inputData?["userCode"];
        WorkManagerService.instance._handleActionUploadUserLecture(
          lectureCode: lectureCode,
          userCode: userCode,
        );

        break;

      case ServiceAction.actionUserUploadVNote:
        var courseCode = inputData?["courseCode"];
        var productContentCode = inputData?["productContentCode"];
        var userCode = inputData?["userCode"];
        WorkManagerService.instance._handleActionVNoteUpload(
          courseCode: courseCode,
          productCode: productContentCode,
          userCode: userCode,
        );

        break;

      case ServiceAction.actionDownloadUserContentStructure:
        var courseCode = inputData?["courseCode"];
        var productContentCode = inputData?["productContentCode"];
        var userCode = inputData?["userCode"];
        WorkManagerService.instance._handleActionDownloadContentStructure(
          courseCode: courseCode,
          productCode: productContentCode,
          userCode: userCode,
        );

        break;

      case ServiceAction.actionDownloadUserTest:
        var courseCode = inputData?["courseCode"];
        var productContentCode = inputData?["productContentCode"];
        var userCode = inputData?["userCode"];
        WorkManagerService.instance.handleActionDownloadTest(
          courseCode: courseCode,
          productCode: productContentCode,
          userCode: userCode,
        );
        break;

      case ServiceAction.actionDownloadUserLecture:
        var courseCode = inputData?["courseCode"];
        var productContentCode = inputData?["productContentCode"];
        var userCode = inputData?["userCode"];
        WorkManagerService.instance.handleActionDownloadLectureSchedule(
          courseCode: courseCode,
          productCode: productContentCode,
          userCode: userCode,
        );
        break;
      case ServiceAction.actionDownloadUserTestActivation:
        var courseCode = inputData?["courseCode"];
        var productContentCode = inputData?["productContentCode"];
        var userCode = inputData?["userCode"];
        WorkManagerService.instance.handleActionTestActivation(
          courseCode: courseCode,
          productCode: productContentCode,
          userCode: userCode,
        );
        break;

      default:
    }
    return Future.value(true);
  });
}

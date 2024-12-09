import 'dart:io';

import 'package:dio/dio.dart';
import 'package:intl/intl.dart';
import 'package:path_provider/path_provider.dart';
import 'package:robomate/helpers/app_helper.dart';
import 'package:robomate/klt/features/upload/model/subjective_test_delete_summary_model.dart';
import 'package:robomate/klt/features/welcome/model/question_details_response.dart';
import 'package:robomate/klt/repository/test_module_repo.dart';
import 'package:robomate/klt/util/constants.dart';
import 'package:robomate/models/product_content_details_model.dart';
import 'package:robomate/models/question_model.dart';
import 'package:robomate/models/subjective_answer_sheet_model.dart';
import 'package:robomate/models/test_model.dart';
import 'package:sprintf/sprintf.dart';
import 'package:sqflite/sqflite.dart';

import '../../helpers/app_logger.dart';
import '../../helpers/db_helper/course_db_helper.dart';
import '../../models/subject_test_summary_model.dart';
import '../../network/app_exceptions.dart';
import '../../network/endpoints.dart';
import '../../repository/test_repo.dart';
import '../../storage/app_shared_pref.dart';
import '../../utils/enums/sub_scription_type.dart';
import '../../utils/session_manager.dart';

class TestModuleRepositoryImpl extends TestModuleRepository {
  Dio dio;
  AppSharedPref pref;

  TestModuleRepositoryImpl({required this.dio, required this.pref});

  @override
  Future<List<QuestionModel>> loadQuestionsFromDb(
      {required String questionCode}) async {
    final questions =
        await CourseDBHelper.getQuestions(questionCode: questionCode);
    return questions ?? [];
  }

  @override
  Future<TestModel?> loadTestModelFromDb({required String testCode}) {
    return CourseDBHelper.getTestCodeWiseTestList(testCode);
  }

  @override
  Future<String?> getProductDbPath() async {
    try {
      String? externalDir = await getDatabasesPath();
      if (Platform.isIOS) {
        externalDir = (await getApplicationSupportDirectory()).path;
      }
      String directory =
          "$externalDir${Platform.pathSeparator}${SessionManager.instance.selectedProduct.productCode}";
      return directory;
    } catch (e) {
      return null;
    }
  }

  @override
  Future<List<ProductContentDetailModel>> getTestListFromDb(
      {required String userCode,
      required String productCode,
      required String chapterCode,
      required String contentTypeCode,
      required String centerCode,
      required String batchCode}) async {
    AppLogger.debug(
        tag: "db.modules - ",
        message: "userCode : $userCode , "
            "productCode : $productCode , "
            "chapterCode : $chapterCode , "
            "contentTypeCode : $contentTypeCode , "
            "centerCode : $centerCode , "
            "batchCode : $batchCode");

    final tests = await CourseDBHelper.getContentChapterWiseTestList(
        userCode: userCode,
        productCode: productCode,
        chapterCode: chapterCode,
        contentTypeCode: contentTypeCode,
        centerCode: centerCode,
        batchCode: batchCode);

    AppLogger.debug(tag: "k.test.module.repo", message: tests);

    return tests ?? [];
  }

  @override
  Future<bool> fetchQuestions(
      {required String date, required String testCode}) async {
    try {
      final sharedPref = AppSharedPref.instance;
      await dio
          .get(Endpoints.questionsUrl + testCode,
              options: Options(headers: {
                "appversion": AppHelper.instance.getVersionNumber(),
                "AppId": "1",
                "DeviceCode": sharedPref.deviceCode,
                "Token": sharedPref.token,
                "InstitutionId": '',
              }))
          .then((response) async {
        try {
          List<QuestionModel> questions = [];
          final data = QuestionDetailsResponse.fromJson(response.data);
          for (Qadd question in data.qadd ?? []) {
            final model = QuestionModel(
              questionCode: question.questionCode,
              questionText: question.questionText,
              questionType: question.questionTypeCode,
              rightAns: question.correctMark?.toString(),
              wrongAns: question.incorrectMark?.toString(),
              skipMarks: response.data['SkipMark'],
              explanation: question.explanation,
              isAVExpl: question.isAVSolution,
              isTextualExpl: question.isTextSolution,
              answerText: question.answer,
              productContentCodeAV: response.data['ProductContentCodeAV'],
              productContentCodeTAT: response.data['ProductContentCodeTAT'],
              startTime: response.data['StartTime'],
              endTime: response.data['EndTime'],
              paragraphText: response.data['ParagraphText'],
              paragraphCode: response.data['ParagraphCode'],
              instructions: response.data['Direction'],
              matchA: question.columnA,
              matchB: response.data['MatchB'],
              //added for handling question image issue for column B ,Because of bse 64 image containes comma.
              matchC: question.columnC,
            );
            for (OptionItems option in question.options?.optionItems ?? []) {
              switch (int.tryParse(option.id ?? "0")) {
                case 1:
                  model.option1 = option.value;
                case 2:
                  model.option2 = option.value;
                case 3:
                  model.option3 = option.value;
                case 4:
                  model.option4 = option.value;
                case 5:
                  model.option5 = option.value;
                case 6:
                  model.option6 = option.value;
              }
            }
            questions.add(model);
          }

          await CourseDBHelper.saveQuestions(questions: questions);
          // Map<String, List<String>> headers = response.headers.map;
          // AppLogger.d(tag: "home.course.res", data: response.data);
          // final categoryResponse = CourseCategoryResponse.fromJson(response.data);
          // AppLogger.d(tag: "home.course.obj", data: categoryResponse.toJson());
          // final add = categoryResponse.add ?? [];
          // AppLogger.d(tag: "home.course.add", data: add.length);
          // AppLogger.d(
          //     tag: "home.course.session.before",
          //     data: SessionManager.instance.listCourseCategory.length);
          // SessionManager.instance.listCourseCategory = add;
          // AppLogger.d(
          //     tag: "home.course.session.after",
          //     data: SessionManager.instance.listCourseCategory.length);
          // save db
          // MTPreferenceUtils.putString(MTConstants.KEY_DYNAMIC_USER_COURSE_UPDATE_TIME, obj.getString("ludt"), context);
          return true;
        } catch (e) {
          return false;
        }
      });

      return true;
    } on DioException catch (error) {
      // throw AppExceptions.fromDioError(error).errorMessage();
      return false;
    } catch (error) {
      // rethrow;
      return false;
    }
  }

  bool? compareDates(String dateString1, String dateString2) {
    try {
      // Parse the date strings into DateTime objects
      DateFormat dateFormat = DateFormat("yyyy-MM-dd HH:mm:ss");
      DateTime dateTime1 = dateFormat.parse(dateString1);
      DateTime dateTime2 = dateFormat.parse(dateString2);

      // Compare the DateTime objects
      return dateTime1.isAfter(dateTime2);
    } catch (e) {
      return null;
    }
  }

  @override
  Future<(bool, String)> postUserSyncConfig(
      {required String userCode, required String productCode}) async {
    try {
      final sharedPref = AppSharedPref.instance;
      final session = SessionManager.instance;
      await dio
          .get(
              "${Endpoints.postUserSyncConfig}userCode=$userCode&productCode=$productCode",
              options: Options(headers: {
                "appversion": AppHelper.instance.getVersionNumber(),
                "AppId": "1",
                "DeviceCode": sharedPref.deviceCode,
                "Token": sharedPref.token,
                "InstitutionId": '',
              }))
          .then((response) async {
        try {
          final json = response.data;
          AppLogger.debug(tag: 'ky.sync', message: json);
          String newContentDate = json['ContentMaster']?.toString() ?? "";
          String newTestDate = json['TestMaster']?.toString() ?? "";
          String newLectureDate = json['LectureDetails']?.toString() ?? "";
          String newTestActivationDate =
              json['TestActivation']?.toString() ?? "";
          String newChapterActivationDate =
              json['ChapterActivation']?.toString() ?? "";
          String newMessageDate = json['Message']?.toString() ?? "";
          String newBannerDate = json['Banner']?.toString() ?? "";

          String contentMasterOldDate = pref.getStringFromPref(
                  key: pref.KEY_CONTENT_STRUCTURE_LAST_DOWNLOAD_DATE) ??
              "";
          String testMasterOldDate =
              pref.getStringFromPref(key: pref.KEY_TEST_LAST_DOWNLOAD_DATE) ??
                  "";
          String lectureDetailOldDate = pref.getStringFromPref(
                  key: pref.KEY_LECTURE_SCHEDULE_LAST_DOWNLOAD_DATE) ??
              "";
          String testActivationOldDate = pref.getStringFromPref(
                  key: pref.KEY_TEST_ACTIVATION_LAST_DOWNLOAD_DATE) ??
              "";
          String chapterActivationOldDate = pref.getStringFromPref(
                  key: pref.KEY_LAST_CHAPTER_ACTIVATION_DATE) ??
              "";
          String messageOldDate = pref.getStringFromPref(
                  key: pref.KEY_IS_MESSAGE_LAST_DOWNLOAD_DATE) ??
              "";
          String bannerOldDate =
              pref.getStringFromPref(key: pref.KEY_BANNER_LAST_DOWNLOAD_DATE) ??
                  "";

          bool? isTestDate = compareDates(newTestDate, testMasterOldDate);
          bool? isContentDate =
              compareDates(newContentDate, contentMasterOldDate);
          bool? isLectureDate =
              compareDates(newLectureDate, lectureDetailOldDate);
          bool? isTestActivationDate =
              compareDates(newTestActivationDate, testActivationOldDate);
          bool? isChapterActivationDate =
              compareDates(newChapterActivationDate, chapterActivationOldDate);
          bool? isMessageDate = compareDates(newMessageDate, messageOldDate);
          bool? isBannerDate = compareDates(newBannerDate, bannerOldDate);

          isContentDate != null
              ? isContentDate
                  ? sharedPref.setDateDiffToPref(
                      key: sharedPref.KEY_CONTENT_STRUCTURE_DOWNLOAD_DIFF,
                      value: 1)
                  : sharedPref.setDateDiffToPref(
                      key: sharedPref.KEY_CONTENT_STRUCTURE_DOWNLOAD_DIFF,
                      value: -1)
              : "";
          isTestDate != null
              ? isTestDate
                  ? sharedPref.setDateDiffToPref(
                      key: sharedPref.KEY_TEST_DOWNLOAD_DIFF, value: 1)
                  : sharedPref.setDateDiffToPref(
                      key: sharedPref.KEY_TEST_DOWNLOAD_DIFF, value: -1)
              : "";
          isLectureDate != null
              ? isLectureDate
                  ? sharedPref.setDateDiffToPref(
                      key: sharedPref.KEY_LECTURE_SCHEDULE_DOWNLOAD_DIFF,
                      value: 1)
                  : sharedPref.setDateDiffToPref(
                      key: sharedPref.KEY_LECTURE_SCHEDULE_DOWNLOAD_DIFF,
                      value: -1)
              : "";
          isTestActivationDate != null
              ? isTestActivationDate
                  ? sharedPref.setDateDiffToPref(
                      key: sharedPref.KEY_TEST_ACTIVATION_DOWNLOAD_DIFF,
                      value: 1)
                  : sharedPref.setDateDiffToPref(
                      key: sharedPref.KEY_TEST_ACTIVATION_DOWNLOAD_DIFF,
                      value: -1)
              : "";
          isChapterActivationDate != null
              ? isChapterActivationDate
                  ? sharedPref.setDateDiffToPref(
                      key: sharedPref.KEY_CHAPTER_ACTIVATION_DOWNLOAD_DIFF,
                      value: 1)
                  : sharedPref.setDateDiffToPref(
                      key: sharedPref.KEY_CHAPTER_ACTIVATION_DOWNLOAD_DIFF,
                      value: -1)
              : "";
          isMessageDate != null
              ? isMessageDate
                  ? sharedPref.setDateDiffToPref(
                      key: sharedPref.KEY_MESSAGE_DOWNLOAD_DIFF, value: 1)
                  : sharedPref.setDateDiffToPref(
                      key: sharedPref.KEY_MESSAGE_DOWNLOAD_DIFF, value: -1)
              : "";
          isBannerDate != null
              ? isBannerDate
                  ? sharedPref.setDateDiffToPref(
                      key: sharedPref.KEY_BANNER_DOWNLOAD_DIFF, value: 1)
                  : sharedPref.setDateDiffToPref(
                      key: sharedPref.KEY_BANNER_DOWNLOAD_DIFF, value: -1)
              : "";

          if ((session.selectedProduct.getSubscriptionType() ==
                  SubScriptionType.PRIMIUM.name) ||
              (session.selectedProduct.getSubscriptionType() ==
                  SubScriptionType.PRIMIUMPLUS.name)) {
            sharedPref.setDateDiffToPref(
                key: sharedPref.KEY_LECTURE_SCHEDULE_DOWNLOAD_DIFF, value: 0);
          }
        } catch (e) {
          return (false, "Something went wrong!");
        }
      });
      return (true, "Saving data successfully!");
    } on DioException catch (error) {
      final errorMessage = AppExceptions.fromDioError(error).errorMessage();
      return (false, errorMessage);
    } catch (error) {
      // rethrow;
      return (false, "Something went wrong!");
    }
  }

  @override
  Future<bool> insertTestResult({required TestModel testModel}) async {
    try {
      final individualId = CourseDBHelper.getUniqueID(
        testModel.studentUserCode ?? '',
        AppConstants.USER_ACTIVITY_TEST_INDIVIDUAL_ID,
      );
      await CourseDBHelper.saveTestIndividualResult(
        testModel: testModel,
        individualId: individualId,
      );
      await CourseDBHelper.saveTestResult(
        testVo: testModel,
        individualId: individualId,
      );
      await CourseDBHelper.updateBestScore(
        testModel: testModel,
        individualId: individualId,
      );
      return true;
    } catch (e) {
      return false;
    }
  }

  @override
  Future<List<dynamic>> getTestSummaryDetails(
      {required String productContentCode, required String userCode}) async {
    final tests = await CourseDBHelper.getTestSummaryDetails(
      userCode: userCode,
      productContentCode: productContentCode,
    );
    return tests;
  }

  @override
  Future<void> updateSolutionViewCount(
      {required String userCode,
      required String productContentCode,
      required String testCategory // "Objective"
      }) async {
    await CourseDBHelper.updateSolutionViewCount(
        userCode: userCode,
        productContentCode: productContentCode,
        testCategory: testCategory);
  }

  @override
  Future<TestModel> getQuestionListWithSolution({
    required String firstIndividualId,
    required String lastIndividualId,
    required String questionPaperCode,
    required String testTypeCode,
  }) async {
    final tests = await CourseDBHelper.getQuestionsWithSolution(
        firstIndividualId: firstIndividualId,
        lastIndividualId: lastIndividualId,
        questionPaperCode: questionPaperCode,
        testTypeCode: testTypeCode);
    return tests;
  }

  @override
  Future<List<QuestionModel>> getQuestionFirstAttemptList(
      {required String firstIndividualId,
      required String questionPaperCode,
      required String testTypeCode}) async {
    final tests = await CourseDBHelper.getQuestionsFirstAttempts(
        firstIndividualId: firstIndividualId,
        questionPaperCode: questionPaperCode,
        testTypeCode: testTypeCode);
    return tests;
  }

  @override
  Future<List<QuestionModel>> getQuestionLastAttemptList(
      {required String lastIndividualId,
      required String questionPaperCode,
      required String testTypeCode}) async {
    final tests = await CourseDBHelper.getQuestionsLastAttempts(
        lastIndividualId: lastIndividualId,
        questionPaperCode: questionPaperCode,
        testTypeCode: testTypeCode);
    return tests;
  }

  @override
  Future<String> getTimeTableIdForTest(
      {required String productContentCode}) async {
    return await CourseDBHelper.getTimeTableIdForTest(
        productContentCode: productContentCode);
  }

  @override
  Future<List<String>> getContentType({required String moduleCode}) async {
    return await CourseDBHelper.getContentType(moduleCode: moduleCode);
  }

  @override
  Future<List<ProductContentDetailModel>> getContentList(
      {required String moduleCode,
      required String contentTypeCode,
      required String userCode}) async {
    return await CourseDBHelper.getContentsList(
        moduleCode: moduleCode,
        contentTypeCode: contentTypeCode,
        userCode: userCode);
  }

  @override
  Future<String> getHtmlData({required String productContentCode}) async {
    return await CourseDBHelper.getHtmlData(productContentCode);
  }

  @override
  Future<void> updateRating(
      {required String userCode,
      required String productCode,
      required String productContentCode,
      required String rating}) async {}

  @override
  Future<String> getSubjectiveTest({required String testCode}) async {
    return await CourseDBHelper.getSubjectiveTest(testCode: testCode);
  }

  @override
  Future<List<SubjectiveTestDeleteSummaryModel>>
      getSubjectiveTestDeleteSummaryDetails() async {
    CourseDBHelper.dbPath = await getProductDatabasePath() ?? '';
    CourseDBHelper.dbName =
        '${SessionManager.instance.selectedProduct.productCode}.db';
    return await CourseDBHelper.getSubjectiveTestDeleteSummaryDetails(
        SessionManager.instance.userModel.userCode);
  }

  @override
  Future<List<SubjectiveAnswerSheetModel>> getSubjectivePaperImageDetails(
      {required String testTypeCode, required String summaryID}) async {
    CourseDBHelper.dbPath = await getProductDatabasePath() ?? '';
    CourseDBHelper.dbName =
        '${SessionManager.instance.selectedProduct.productCode}.db';
    return await CourseDBHelper.getSubjectivePaperImageDetails(
        testTypeCode: testTypeCode, summaryID: summaryID);
  }

  @override
  Future<String> manipulateSubjectiveTestSummaryDetails(
      {required SubjectiveTestSummaryModel model}) async {
    CourseDBHelper.dbPath = await getProductDatabasePath() ?? '';
    CourseDBHelper.dbName =
        '${SessionManager.instance.selectedProduct.productCode}.db';
    return await CourseDBHelper.manipulateSubjectiveTestSummaryDetails(
        model: model);
  }

  @override
  Future<int> manipulateIndSubjectiveAnswerSheetPaper(
      {required SubjectiveAnswerSheetModel model}) async {
    CourseDBHelper.dbPath = await getProductDatabasePath() ?? '';
    CourseDBHelper.dbName =
        '${SessionManager.instance.selectedProduct.productCode}.db';
    return await CourseDBHelper.manipulateIndSubjectiveAnswerSheetPaper(
        model: model);
  }

  @override
  Future<List<SubjectiveAnswerSheetModel>?> getSubjectiveAnswerSheetList(
      {required String testTypeCode,
      required String testCode,
      required String userCode}) async {
    CourseDBHelper.dbPath = await getProductDatabasePath() ?? '';
    CourseDBHelper.dbName =
        '${SessionManager.instance.selectedProduct.productCode}.db';
    return await CourseDBHelper.getSubjectiveAnswersheetList(
        testTypeCode: testTypeCode, testCode: testCode, userCode: userCode);
  }

  @override
  Future<bool> getServiceData({required String url}) async {
    try {
      await dio.get(url).then((value) async {
        TestModel test = TestModel();
        test.testTypeCode = value.data["TestTypeCode"];
        test.subjectiveTestHtml = value.data["SubjectiveTestHtml"];
        test.isPPTSolution = value.data["IsPPTSolution"];
        test.paperQuestionCode = value.data["PaperQuestionCode"];
        test.testName = value.data["TestName"];
        test.paperTotalMarks = value.data["PaperTotalMarks"];
        test.paperName = value.data["PaperName"];
        test.testCode = value.data["TestCode"];
        test.testDirections = value.data["TestDirections"];
        test.paperTotalQuestion = value.data["PaperTotalQuestion"];
        test.testTypeName = value.data["TestTypeName"];
        test.isAVSolution = value.data["IsAVSolution"];
        test.isTextSolution = value.data["IsTextSolution"];
        test.paperTotalDuration = value.data["PaperTotalDuration"];
        test.instructions = value.data["Instructions"];
        test.difficultyLevel = value.data["DifficultyLevel"];
        test.testCategoryCode = value.data["TestCategoryCode"];
        test.pQMarks = value.data["PQMarks"];
        test.paperCode = value.data["PaperCode"];
        test.isQuestionUpdate = value.data["QuestionUpdate"];
        CourseDBHelper.dbPath = await getProductDatabasePath() ?? '';
        CourseDBHelper.dbName =
            '${SessionManager.instance.selectedProduct.productCode}.db';
        await CourseDBHelper.updateTestDetails(test);
      });
      return true;
    } on DioException catch (error) {
      //   throw AppExceptions.fromDioError(error).errorMessage();
      return false;
    } catch (e) {
      // rethrow;
      return false;
    }
  }

  Future<String?> getProductDatabasePath() async {
    try {
      String? externalDir = await getDatabasesPath();
      if (Platform.isIOS) {
        externalDir = (await getApplicationSupportDirectory()).path;
      }
      String directory =
          "$externalDir${Platform.pathSeparator}${SessionManager.instance.selectedProduct.productCode}";
      return directory;
    } catch (e) {
      AppLogger.log(e.toString());
      return null;
    }
  }

  @override
  Future<bool> sendVideoAccessCountDetails(
      {required String userCode,
      required String courseCode,
      required bool isAv}) async {
    try {
      await dio
          .post(
              sprintf(
                  "product/setUserFreeAVAccess?usercode=%1\$s&;courseCode=%2\$s&;isAV=%3\$s",
                  [userCode, courseCode, isAv]),
              options: Options(headers: {
                "appversion": AppHelper.instance.getVersionNumber(),
                "AppId": "1",
                "DeviceCode": pref.deviceCode,
                "Token": pref.token,
                "InstitutionId": '',
              }))
          .then((response) async {
        return true;
      });
    } catch (e) {}
    return false;
  }

  @override
  Future<String?> sendSubjectiveTestDetails(
      {required SubjectiveTestSummaryModel model}) async {
    try {
      final TestRepository testRepository = TestRepository();
      var response = await testRepository.sendSubjectiveTestDetails(model);

      return response.data['SubjectivePaperCorrectionSummaryId'];
    } catch (e) {
      return null;
    }
  }

  @override
  Future<List<SubjectiveTestSummaryModel>> getSubjectiveTestSummaryDetails(
      {required String userCode, required String productContentCode}) async {
    CourseDBHelper.dbPath = await getProductDatabasePath() ?? '';
    CourseDBHelper.dbName =
        '${SessionManager.instance.selectedProduct.productCode}.db';

    return await CourseDBHelper.getSubjectiveTestSummaryDetails(
        userCode: userCode, productContentCode: productContentCode);
  }

  @override
  Future<String?> updateSummaryIdToPaperAnswerSheet(
      {String? SummaryId,
      required String TestCode,
      required String TestTypeCode,
      required String userCode}) async {
    CourseDBHelper.dbPath = await getProductDatabasePath() ?? '';
    CourseDBHelper.dbName =
        '${SessionManager.instance.selectedProduct.productCode}.db';

    return await CourseDBHelper.updateSummaryIdToPaperAnswerSheet(
        SummaryId: SummaryId,
        TestCode: TestCode,
        TestTypeCode: TestTypeCode,
        userCode: userCode);
  }

  @override
  Future<String?> sendSubjectivePaperImageDetails(
      {required SubjectiveAnswerSheetModel model}) async {
    try {
      final TestRepository testRepository = TestRepository();
      var response =
          await testRepository.sendSubjectivePaperImageDetails(model);

      return response.data["SubjectivePaperCorrectionAnswerSheetId"];
    } catch (e) {
      throw e.toString();
    }
  }

  @override
  Future<String?> setServerAnswerSheetIdToPaper(
      {String? summaryId,
      int? answerId,
      String? answerServerId,
      required String testTypeCode}) async {
    CourseDBHelper.dbPath = await getProductDatabasePath() ?? '';
    CourseDBHelper.dbName =
        '${SessionManager.instance.selectedProduct.productCode}.db';
    return await CourseDBHelper.setServerAnswerSheetIdToPaper(
      SummaryId: summaryId,
      answerId: answerId,
      answerServerId: answerServerId,
      testTypeCode: testTypeCode,
    );
  }

  @override
  Future<void> isSubjectiveTestUploadComplete(
      {String? serverSummaryId, required String testTypeCode}) async {
    CourseDBHelper.dbPath = await getProductDatabasePath() ?? '';
    CourseDBHelper.dbName =
        '${SessionManager.instance.selectedProduct.productCode}.db';
    await CourseDBHelper.isSubjectiveTestUploadComplete(
        serverSummaryId: serverSummaryId, testTypeCode: testTypeCode);
  }

  @override
  Future<SubjectiveTestSummaryModel>
      getSummaryIdWiseSubjectiveTestSummaryDetails(
          {String? serverSummaryId}) async {
    CourseDBHelper.dbPath = await getProductDatabasePath() ?? '';
    CourseDBHelper.dbName =
        '${SessionManager.instance.selectedProduct.productCode}.db';
    return await CourseDBHelper.getSummaryIdWiseSubjectiveTestSummaryDetails(
        serverSummaryId: serverSummaryId);
  }

  @override
  Future<void> sendSubjectiveTestSummeryStatusDetails(
      {required SubjectiveTestSummaryModel model}) async {
    final TestRepository testRepository = TestRepository();
    await testRepository.sendSubjectiveTestSummeryStatusDetails(model);
    pref.disableAppCode = false;
  }

  @override
  Future<void> updateSyncStatus(
      {required String tableName,
      required String columnName,
      required String columnValue,
      required String coCoulumnIsSync}) async {
    CourseDBHelper.dbPath = await getProductDatabasePath() ?? '';
    CourseDBHelper.dbName =
        '${SessionManager.instance.selectedProduct.productCode}.db';
    await CourseDBHelper.updateSyncStatus(
        tableName, columnName, columnValue, coCoulumnIsSync);
  }

  @override
  Future<bool?> isSubjectiveTestUploaded({String? testCode}) async {
    try {
      CourseDBHelper.dbPath = await getProductDatabasePath() ?? '';
      CourseDBHelper.dbName =
          '${SessionManager.instance.selectedProduct.productCode}.db';
      var userCode = SessionManager.instance.userModel.userCode;

      return await CourseDBHelper.isSubjectiveTestUploaded(
          testCode: testCode, userCode: userCode);
    } catch (e) {
      return null;
    }
  }
}

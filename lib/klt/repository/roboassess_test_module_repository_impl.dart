import 'dart:io';

import 'package:dio/dio.dart';
import 'package:intl/intl.dart';
import 'package:path_provider/path_provider.dart';
import 'package:robomate/helpers/app_helper.dart';
import 'package:robomate/helpers/db_helper/test_db_helper.dart';
import 'package:robomate/klt/features/welcome/model/question_details_response.dart';
import 'package:robomate/klt/repository/roboassess_test_module_repository.dart';
import 'package:robomate/klt/util/constants.dart';
import 'package:robomate/models/dynamic_test_Individual_model.dart';
import 'package:robomate/models/dynamic_test_question_details_model.dart';
import 'package:robomate/models/product_content_details_model.dart';
import 'package:robomate/models/question_model.dart';
import 'package:robomate/models/test_model.dart';
import 'package:sqflite/sqflite.dart';

import '../../helpers/app_logger.dart';
import '../../helpers/db_helper/course_db_helper.dart';
import '../../models/dynamic_test_activity_model.dart';
import '../../network/app_exceptions.dart';
import '../../network/endpoints.dart';
import '../../repository/test_repo.dart';
import '../../storage/app_shared_pref.dart';
import '../../utils/enums/sub_scription_type.dart';
import '../../utils/session_manager.dart';

class RoboAssessTestModuleRepositoryImpl
    extends RoboAssessTestModuleRepository {
  Dio dio;
  AppSharedPref pref;

  RoboAssessTestModuleRepositoryImpl({required this.dio, required this.pref});

  @override
  Future<List<QuestionModel>> loadQuestionSectionFromDb(
      {required int? onlineAssignmentId}) async {
    final questions =
        await TestDBHelper.getDynamicSectionList(onlineAssignmentId);
    return questions ?? [];
  }

  @override
  Future<List<QuestionModel>> loadQuestionsFromDb(
      {required String testCode,
      required String testStudentAssignmentId,
      required int onlineAssignmentId,
      required bool isOMR,
      required bool isRandom}) async {
    final questions = await TestDBHelper.getQuestionList(
        testCode: testCode,
        uniqueTestAssignmentPaperID: testStudentAssignmentId,
        onlineAssignmentID: onlineAssignmentId,
        isOMR: isOMR,
        isRandom: isRandom);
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
  Future<bool> insertTestResult(
      {required TestModel testModel,
      required int onlineAssignmentId,
      required int attempt}) async {
    try {
      DateFormat formatYYYYMMDD = DateFormat("yyyy-MM-dd HH:mm");

      /*  final individualId = CourseDBHelper.getUniqueID(
        testModel.studentUserCode ?? '',
        AppConstants.USER_ACTIVITY_TEST_INDIVIDUAL_ID,
      );*/
      String testStartedDeviceID =
          await TestDBHelper.checkAnyStartedTest(onlineAssignmentId);

      await TestDBHelper.updateDynamicTestData(
          finalRightAnswerCount: testModel.rightAnswerCount,
          finalSkipQuestionCount: testModel.skipQuestionCount,
          finalObtainedMarks: testModel.obtainedMarks,
          finalwrongAnsCount: testModel.wrongAnswerCount,
          mTestCode: testModel.testCode ?? "",
          onlineStudentAssignmentID: onlineAssignmentId,
          mDeviceUniqueId: testStartedDeviceID,
          oldBestAttempt: "0",
          noofAttempt: attempt,
          attemptedTime: testModel.testAttemptDuration,
          testAttemtedDate: formatYYYYMMDD.format(DateTime.now()),
          isAutoSubmitted: false);

      await TestDBHelper.updateTestStatus("finished", onlineAssignmentId);

      /*await TestDBHelper.saveTestResult(
        testVo: testModel,
        individualId: individualId,
      );
      await TestDBHelper.updateBestScore(
        testModel: testModel,
        individualId: individualId,
      );*/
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
  Future<List<QuestionModel>> getQuestionList(String? QuestionCode) async {
    return await TestDBHelper.getQuestionLists(questionCode: QuestionCode);
  }

  @override
  Future<bool> updateTestStatus(
      {required String status, required int onlineAssignmentId}) async {
    return await TestDBHelper.updateTestStatus(status, onlineAssignmentId);
  }

  @override
  Future<void> updateTestStatedStatus({required String deviceUniqueId}) async {
    await TestDBHelper.updateTestStatedStatus(deviceUniqueId);
  }

  @override
  Future<String> getQuestionProperties({required String deviceUniqueId}) async {
    return await TestDBHelper.getQuestionProperties(deviceUniqueId);
  }

  @override
  Future<DynamicTestActivityModel> getCurrentAttemptedTestDataForSync(
      {required int onlineAssignmentId, required String deviceUniqueId}) async {
    return await TestDBHelper.getCurrentAttemptedTestDataForSync(
        onlineAssignmentId: onlineAssignmentId, deviceUniqueId: deviceUniqueId);
  }

  @override
  Future<bool> sendDynamicTestDetails(DynamicTestActivityModel model) async {
    final TestRepository testRepository = TestRepository();
    var response = await testRepository.sendDynamicTestDetails(
        individualTest: model.individualModel, question: model.testList);
    return response.statusCode == 200 ? true : false;
  }

  @override
  Future<void> updateSyncStatus(DynamicTestIndividualModel model) async {
    await TestDBHelper.updateSyncStatus(model);
  }

  @override
  Future<bool> sendUserTestEventStatus(
      {required String userCode,
      required String onlineStudentAssignmentID,
      required String screenName,
      required String appName,
      required String eventName}) async {
    final TestRepository testRepository = TestRepository();
    var response = await testRepository.sendUserTestEventStatus(
        userCode: userCode,
        onlineStudentAssignmentID: onlineStudentAssignmentID,
        screenName: screenName,
        appName: appName,
        eventName: eventName);
    return response.statusCode == 200 ? true : false;
  }

  @override
  Future<Response> getServiceData({required String url}) async {
    final TestRepository testRepository = TestRepository();
    return await testRepository.getServiceData(url);
  }

  @override
  Future<void> updateDynamicTestQuestionDetails(
      DynamicTestQuestionDetailModel model) async {
    await TestDBHelper.updateDynamicTestQuestionDetails(model);
  }

  @override
  Future<void> insertDynTestDetailIfRecordNotExists(
      {required List<QuestionModel> question,
      required String deviceUniqueId,
      required String testStudentAssignmentPaperID,
      required bool isUpdate}) async {
    await TestDBHelper.insertDynTestDetailIfRecordNotExists(
        question: question,
        deviceUniqueId: deviceUniqueId,
        testStudentAssignmentPaperID: testStudentAssignmentPaperID,
        isUpdate: isUpdate);
  }
}

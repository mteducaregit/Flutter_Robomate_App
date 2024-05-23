import 'dart:io';

import 'package:dio/dio.dart';
import 'package:path_provider/path_provider.dart';
import 'package:robomate/helpers/app_helper.dart';
import 'package:robomate/klt/features/welcome/model/question_details_response.dart';
import 'package:robomate/klt/repository/test_module_repo.dart';
import 'package:robomate/klt/util/constants.dart';
import 'package:robomate/models/product_content_details_model.dart';
import 'package:robomate/models/question_model.dart';
import 'package:robomate/models/test_model.dart';
import 'package:sqflite/sqflite.dart';

import '../../helpers/app_logger.dart';
import '../../helpers/db_helper/course_db_helper.dart';
import '../../network/app_exceptions.dart';
import '../../network/endpoints.dart';
import '../../storage/app_shared_pref.dart';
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
    AppLogs.debug(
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
      throw AppExceptions.fromDioError(error).errorMessage();
      return false;
    } catch (error) {
      rethrow;
      return false;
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
      // todo : this makes ContentDetailModel json serialization got error.
      // await CourseDBHelper.updateBestScore(
      //   testModel: testModel,
      //   individualId: individualId,
      // );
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
      required String lastIndividualId,
      required String questionPaperCode,
      required String testTypeCode}) async {
    final tests = await CourseDBHelper.getQuestionsFirstAttempts(
        firstIndividualId: firstIndividualId,
        lastIndividualId: lastIndividualId,
        questionPaperCode: questionPaperCode,
        testTypeCode: testTypeCode);
    return tests;
  }

  @override
  Future<List<QuestionModel>> getQuestionLastAttemptList(
      {required String firstIndividualId,
      required String lastIndividualId,
      required String questionPaperCode,
      required String testTypeCode}) async {
    final tests = await CourseDBHelper.getQuestionsLastAttempts(
        firstIndividualId: firstIndividualId,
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
}

import 'package:dio/dio.dart';
import 'package:robomate/models/subject_test_summary_model.dart';
import 'package:sprintf/sprintf.dart';

import '../models/dynamic_test_Individual_model.dart';
import '../models/dynamic_test_question_details_model.dart';
import '../network/app_exceptions.dart';
import '../network/endpoints.dart';
import 'base_repo.dart';

class TestRepository extends BaseRepository {
  Future<Response> getDynamicTestTile(
      String userCode, String productCode, String type, String date) async {
    try {
      if (date.trim().isNotEmpty) {
        return await dio.get(sprintf(Endpoints.dynamicTestTileWithDate,
            [userCode, productCode, type, date]));
      } else {
        return await dio.get(
            sprintf(Endpoints.dynamicTestTile, [userCode, productCode, type]));
      }
    } on DioException catch (error) {
      throw AppExceptions.fromDioError(error).errorMessage();
    } catch (e) {
      rethrow;
    }
  }

  Future<Response> getCorrectSubjectAnswerSheet(
      SubjectiveTestSummaryModel? testSummary) async {
    try {
      return await dio.get(sprintf(Endpoints.correctPaperDetails,
          [testSummary?.subjPaperCorrectionSummaryId ?? ""]));
    } on DioException catch (error) {
      throw AppExceptions.fromDioError(error).errorMessage();
    } catch (e) {
      rethrow;
    }
  }

  Future<Response> getAttemptedTestData(
      {String? userCode,
      String? onlineAssignmentID,
      bool? isFirst,
      bool? isLast,
      int? isSolution}) async {
    pref.testAttemptAPICalled = true;
    pref.isSolution = isSolution;
    try {
      return await dio
          .get(sprintf(Endpoints.dynamicTestGetAttemptedTestData, [userCode]));
    } on DioException catch (error) {
      pref.testAttemptAPICalled = false;
      pref.isSolution = 0;
      throw AppExceptions.fromDioError(error).errorMessage();
    } catch (e) {
      pref.testAttemptAPICalled = false;
      pref.isSolution = 0;
      rethrow;
    }
  }

  Future<Response> getDynamicTestQuestionDetails({String? testCode}) async {
    try {
      return await dio
          .get(sprintf(Endpoints.dynamicTestQuestionDetails, [testCode]));
    } on DioException catch (error) {
      throw AppExceptions.fromDioError(error).errorMessage();
    } catch (e) {
      rethrow;
    }
  }

  Future<Response> getDynamicTestInfo(
      {String? userCode, String? onlineAssignmentTestID}) async {
    try {
      return await dio.get(sprintf(
          Endpoints.dynamicTestInfo, [userCode, onlineAssignmentTestID]));
    } on DioException catch (error) {
      throw AppExceptions.fromDioError(error).errorMessage();
    } catch (e) {
      rethrow;
    }
  }

  Future<Response> getDynamicTestReport(
      {String? userID,
      String? testID,
      String? onlineAssignmentTestID,
      String? onlineAssignmentStudentID,
      String? reportType}) async {
    try {
      return await dio.post(sprintf(Endpoints.dynamicTestReport, [
        userID,
        testID,
        onlineAssignmentTestID,
        onlineAssignmentStudentID,
        reportType
      ]));
    } on DioException catch (error) {
      throw AppExceptions.fromDioError(error).errorMessage();
    } catch (e) {
      rethrow;
    }
  }

  Future<Response> getDynamicSubjectiveTestSolutionHtml(
      String? testCode) async {
    try {
      return await dio.get(
          sprintf(Endpoints.dynamicTestSubjectSolutionDetails, [testCode]));
    } on DioException catch (error) {
      throw AppExceptions.fromDioError(error).errorMessage();
    } catch (e) {
      rethrow;
    }
  }

  Future<Response> getDynamicTestOMRQuestionDetails(String testCode) async {
    try {
      return await dio.get(sprintf(Endpoints.dynamicTestOMRQuestionDetails,
          [testCode]));
    } on DioException catch (error) {
      throw AppExceptions.fromDioError(error).errorMessage();
    } catch (e) {
      rethrow;
    }
  }
  Future<Response> getDynamicSubjectiveTestHtml(String? testCode) async{

    try {
      return await dio.get(sprintf(Endpoints.dynamicTestSubjectPaperDetails,
          [testCode]));
    } on DioException catch (error) {
      throw AppExceptions.fromDioError(error).errorMessage();
    } catch (e) {
      rethrow;
    }
  }


  Future<Response> sendOMRDynamicTestDetails(
      {DynamicTestIndividualModel? individualTest,
      List<DynamicTestQuestionDetailModel>? question}) async {
    try {
      final requestData = getRequestJson(
          individualTest ?? DynamicTestIndividualModel(), question ?? []);
      return await dio.post(Endpoints.submitDynamicOMRTestDetails,
          data: requestData);
    } on DioException catch (error) {
      throw AppExceptions.fromDioError(error).errorMessage();
    } catch (e) {
      rethrow;
    }
  }
  Future<Response> sendDynamicTestDetails(
      {DynamicTestIndividualModel? individualTest,
        List<DynamicTestQuestionDetailModel>? question}) async {
    try {
      final requestData = getRequestJson(
          individualTest ?? DynamicTestIndividualModel(), question ?? []);
      return await dio.post(Endpoints.submitDynamicTestDetails,
          data: requestData);
    } on DioException catch (error) {
      throw AppExceptions.fromDioError(error).errorMessage();
    } catch (e) {
      rethrow;
    }
  }

  String getRequestJson(
    DynamicTestIndividualModel dynamicTestIndividualVo,
    List<DynamicTestQuestionDetailModel> questionList,
  ) {
    final Map<String, dynamic> mainObj = {};
    final Map<String, dynamic> individualObj = {
      'OnlineStudentAssignmentPaperID':
          dynamicTestIndividualVo.onlineStudentAssignmentPaperID,
      'DeviceUniqueID': dynamicTestIndividualVo.deviceUniqueID,
      'OnlineStudentAssignmentId':
          dynamicTestIndividualVo.onlineStudentAssignmentID,
      'TestPaperId': dynamicTestIndividualVo.testPaperId,
      'AttemptNumber': dynamicTestIndividualVo.attemptNumber,
      'TotalMarks': dynamicTestIndividualVo.totalMarks,
      'TotalQuestion': dynamicTestIndividualVo.totalQuestion,
      'AttemptedDate': dynamicTestIndividualVo.attemptedDate,
      'CompletedDate': dynamicTestIndividualVo.completedDate,
      'IsTestSubmitted': dynamicTestIndividualVo.isTestSubmitted,
      'TestTime': dynamicTestIndividualVo.testTime,
      'TotalTimeConsume': dynamicTestIndividualVo.totalTimeConsume,
      'AutoSubmit': dynamicTestIndividualVo.isAutoSubmitted,
      'ForcefulSubmit': dynamicTestIndividualVo.isForcefulSubmit,
    };

    mainObj['OTSAP'] = individualObj;

    final List<Map<String, dynamic>> arrQuestion = questionList.map((vo) {
      return {
        'DeviceUniqueID': vo.deviceUniqueID,
        'PaperQuestionId': vo.paperQuestionId,
        'PaperId': vo.paperId,
        'PaperSectionId': vo.paperSectionId,
        'QuestionId': vo.questionId,
        'StudentAnswer': vo.studentAnswer ?? "",
        'AnswerSelected': vo.answerSelected,
        'timespent': vo.timeSpent,
      };
    }).toList();

    mainObj['OTSAPD'] = arrQuestion;

    return mainObj.toString();
  }
}

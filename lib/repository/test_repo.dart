import 'dart:convert';
import 'dart:io';
import 'dart:typed_data' as typed_data; // Alias for Uint8List

import 'package:dio/dio.dart';
import 'package:intl/intl.dart';
import 'package:mtcomman/models/subject_test_summary_model.dart';
import 'package:sprintf/sprintf.dart';

import 'package:mtcomman/helpers/app_helper.dart';
import 'package:mtcomman/models/dynamic_test_Individual_model.dart';
import 'package:mtcomman/models/dynamic_test_question_details_model.dart';
import 'package:mtcomman/models/subjective_answer_sheet_model.dart';
import 'package:mtcomman/network/app_exceptions.dart';
import 'package:mtcomman/network/endpoints.dart';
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
      return await dio.get(
          sprintf(Endpoints.dynamicTestGetAttemptedTestData,
              [userCode, onlineAssignmentID, isFirst, isLast]),
          options: Options(headers: {
            "appversion": AppHelper.instance.getVersionNumber(),
            "AppId": "1",
            "DeviceCode": pref.deviceCode,
            "Token": pref.token,
            "IsSolution": isSolution?.toString(),
            "InstitutionId": '${pref.userModel?.institutionId ?? 0}',
          }));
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
      return await dio
          .get(sprintf(Endpoints.dynamicTestOMRQuestionDetails, [testCode]));
    } on DioException catch (error) {
      throw AppExceptions.fromDioError(error).errorMessage();
    } catch (e) {
      rethrow;
    }
  }

  Future<Response> getDynamicSubjectiveTestHtml(String? testCode) async {
    try {
      return await dio
          .get(sprintf(Endpoints.dynamicTestSubjectPaperDetails, [testCode]));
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
      final requestData = getOMRRequestJson(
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
      final requestData = getDynamicTestDetailsRequestJson(
          individualTest ?? DynamicTestIndividualModel(), question ?? []);
      return await dio.post(Endpoints.submitDynamicTestDetails,
          data: requestData);
    } on DioException catch (error) {
      throw AppExceptions.fromDioError(error).errorMessage();
    } catch (e) {
      rethrow;
    }
  }

  String getOMRRequestJson(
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

  String getDynamicTestDetailsRequestJson(
    DynamicTestIndividualModel dynamicTestIndividualVo,
    List<DynamicTestQuestionDetailModel> questionList,
  ) {
    Map<String, dynamic> mainObj = {};
    Map<String, dynamic> individualObj = {};
    try {
      individualObj["OnlineStudentAssignmentPaperID"] =
          dynamicTestIndividualVo.onlineStudentAssignmentPaperID;
      individualObj["DeviceUniqueID"] =
          "'${dynamicTestIndividualVo.deviceUniqueID}'";
      individualObj["OnlineStudentAssignmentId"] =
          dynamicTestIndividualVo.onlineStudentAssignmentID;
      individualObj["TestPaperId"] = dynamicTestIndividualVo.testPaperId;
      individualObj["AttemptNumber"] = dynamicTestIndividualVo.attemptNumber;
      individualObj["TotalMarks"] = dynamicTestIndividualVo.totalMarks?.toInt();
      individualObj["MarksObtained"] =
          dynamicTestIndividualVo.marksObtained?.toInt();
      individualObj["TotalQuestion"] = dynamicTestIndividualVo.totalQuestion;
      individualObj["SkipQuestionCount"] =
          dynamicTestIndividualVo.skipQuestionCount;
      individualObj["RightAnswerCount"] =
          dynamicTestIndividualVo.rightAnswerCount;
      individualObj["WrongAnswerCount"] =
          dynamicTestIndividualVo.wrongAnswerCount;
      individualObj["AttemptedDate"] =
          "'${dynamicTestIndividualVo.attemptedDate}'";
      individualObj["CompletedDate"] =
          "'${dynamicTestIndividualVo.completedDate ?? " "}'";
      individualObj["IsSolutionViewed"] =
          dynamicTestIndividualVo.isSolutionViewed;
      individualObj["IsTestSubmitted"] =
          dynamicTestIndividualVo.isTestSubmitted;
      individualObj["TestTime"] = dynamicTestIndividualVo.testTime;
      individualObj["TotalTimeConsume"] =
          dynamicTestIndividualVo.totalTimeConsume;
      individualObj["AutoSubmit"] = dynamicTestIndividualVo.isAutoSubmitted;
      individualObj["ForcefulSubmit"] =
          dynamicTestIndividualVo.isForcefulSubmit;
      if (dynamicTestIndividualVo.randomSequence != null &&
          (dynamicTestIndividualVo.randomSequence?.isNotEmpty == true)) {
        individualObj["QuestionSequence"] =
            dynamicTestIndividualVo.randomSequence;
      }
      mainObj["OTSAP"] = individualObj;

      List<Map<String, dynamic>> questionArray = [];
      for (var vo in questionList) {
        Map<String, dynamic> questionObj = {};
        questionObj["DeviceUniqueID"] = dynamicTestIndividualVo.deviceUniqueID;
        questionObj["PaperQuestionId"] =
            dynamicTestIndividualVo.paperQuestionId;
        questionObj["PaperId"] = vo.paperId;
        questionObj["PaperSectionId"] = vo.paperSectionId;
        questionObj["QuestionId"] = vo.questionId;
        questionObj["StudentAnswer"] =
            vo.studentAnswer?.isEmpty == true ? "" : vo.studentAnswer;
        questionObj["AnswerSelected"] = vo.answerSelected;
        questionObj["timespent"] = vo.timeSpent;
        questionObj["IsQuestionSkipped"] = vo.isQuestionSkipped;
        questionObj["AttemptedAnswer"] = vo.attemptedAnswer;
        questionObj["IsAnsweredCorrect"] = vo.isAnsweredCorrect;
        questionObj["QuestionMarks"] = vo.questionMarks;
        questionObj["QuestionMarksObtained"] = vo.questionMarksObtained;
        questionObj["IsTextualSolnViewed"] = vo.isTextualSolnViewed;
        questionObj["IsAVSolnViewed"] = vo.isAVSolnViewed;
        questionObj["IsTATSolnViewed"] = vo.isTATSolnViewed;
        questionObj["IsQuestonSubmitted"] = vo.isQuestonSubmitted;
        questionObj["CorrectToIncorrect"] = vo.correctToIncorrect;
        questionObj["IncorrectToCorrect"] = vo.incorrectToCorrect;
        questionObj["IncorrectToIncorrect"] = vo.incorrectToIncorrect;
        questionObj["CorrectToUnanswered"] = vo.correctToUnanswered;
        questionObj["InCorrectToUnanswered"] = vo.inCorrectToUnanswered;
        questionObj["MarkforReview"] = vo.markforReview;
        questionObj["AnsweredMarkedforReview"] = vo.answeredMarkedforReview;
        questionObj["BonusMark"] = vo.bonusMark;

        questionArray.add(questionObj);
      }
      mainObj["OTSAPD"] = questionArray;
    } catch (_) {}

    mainObj.toString();

    String jsonString = '''
{
  "OTSAP": {
    "DeviceUniqueID": "ADT48FA0E91-915A-4DC2-A831-B8B144FCE159-r00Tyk7fIZ_aa932afb-c2ce-4b7f-ab38-0d053d97c92e",
    "OnlineStudentAssignmentId": 34410362,
    "TestPaperId": 166864,
    "AttemptNumber": 1,
    "TotalMarks": 80,
    "MarksObtained": 0,
    "TotalQuestion": 25,
    "SkipQuestionCount": 0,
    "RightAnswerCount": 0,
    "WrongAnswerCount": 0,
    "AttemptedDate": "2024-11-04 14:54",
    "CompletedDate": "",
    "IsSolutionViewed": false,
    "IsTestSubmitted": false,
    "TestTime": 6000,
    "TotalTimeConsume": 0,
    "AutoSubmit": false,
    "ForcefulSubmit": false
  },
  "OTSAPD": []
}
''';

    return jsonString;
  }

  Future<Response> sendUserTestEventStatus(
      {required String userCode,
      required String onlineStudentAssignmentID,
      required String screenName,
      required String appName,
      required String eventName}) async {
    try {
      final requestData = getTestEventStatusJson(
          userCode: userCode,
          onlineStudentAssignmentID: onlineStudentAssignmentID,
          screenName: screenName,
          appName: appName,
          eventName: eventName);
      return await dio.post(Endpoints.dynamicTestEventStatus,
          data: requestData);
    } on DioException catch (error) {
      throw AppExceptions.fromDioError(error).errorMessage();
    } catch (e) {
      rethrow;
    }
  }

  String getTestEventStatusJson({
    required String userCode,
    required String onlineStudentAssignmentID,
    required String screenName,
    required String appName,
    required String eventName,
  }) {
    final Map<String, dynamic> obj = {};

    if (userCode.isNotEmpty) {
      obj['UserCode'] = userCode;
    }
    if (onlineStudentAssignmentID.isNotEmpty) {
      obj['OnlineStudentAssignmentID'] = onlineStudentAssignmentID;
    }
    if (screenName.isNotEmpty) {
      obj['Screen'] = screenName;
    }
    if (appName.isNotEmpty) {
      obj['AppName'] = appName;
    }
    if (eventName.isNotEmpty) {
      obj['EventName'] = eventName;
    }

    return jsonEncode(obj);
  }

  Future<Response> getServiceData(String url) async {
    try {
      return await dio.get(url);
    } on DioException catch (error) {
      throw AppExceptions.fromDioError(error).errorMessage();
    } catch (e) {
      rethrow;
    }
  }

  Future<Response> sendSubjectiveTestDetails(
      SubjectiveTestSummaryModel model) async {
    try {
      var url = Endpoints.subjectivePaperDetails;
      final requestData = getSubjectiveTestActivityJSON(model);

      return await dio.post(url, data: requestData);
    } on DioException catch (error) {
      throw AppExceptions.fromDioError(error).errorMessage();
    } catch (e) {
      rethrow;
    }
  }

  String getSubjectiveTestActivityJSON(
      SubjectiveTestSummaryModel subjectiveTestDetail) {
    final Map<String, dynamic> obj = {};
    try {
      obj["SubjectivePaperCorrectionSummaryId"] =
          (subjectiveTestDetail.subjPaperCorrectionSummaryId?.isEmpty ?? true)
              ? ""
              : subjectiveTestDetail.subjPaperCorrectionSummaryId;

      obj["UserCode"] = subjectiveTestDetail.studentUserCode;
      obj["ProductCode"] = subjectiveTestDetail.productCode;
      obj["ProductContentCode"] = subjectiveTestDetail.productContentCode;
      obj["TestCode"] = subjectiveTestDetail.testCode;

      obj["SubmissionDate"] =
          (subjectiveTestDetail.submissionDate?.isEmpty ?? true)
              ? DateFormat("yyyy-MM-dd HH:mm").format(DateTime.now())
              : subjectiveTestDetail.submissionDate;

      obj["CorrectionStatus"] =
          (subjectiveTestDetail.correctionStatus?.isEmpty ?? true)
              ? "Uploading"
              : subjectiveTestDetail.correctionStatus;

      if (subjectiveTestDetail.totalPaperMark?.isNotEmpty ?? false) {
        final totalMark = double.tryParse(subjectiveTestDetail.totalPaperMark!);
        obj["TotalPaperMarks"] =
            totalMark != null ? totalMark.toStringAsFixed(2) : "";
      }

      if (subjectiveTestDetail.totalMarksScored?.isNotEmpty ?? false) {
        final totalMarkScored =
            double.tryParse(subjectiveTestDetail.totalMarksScored!);
        obj["TotalMarksScored"] =
            totalMarkScored != null ? totalMarkScored.toStringAsFixed(2) : "";
      }

      if (subjectiveTestDetail.correctBy?.isNotEmpty ?? false) {
        obj["CorrectedBy"] = subjectiveTestDetail.correctBy;
      }

      if (subjectiveTestDetail.correctionDate?.isNotEmpty ?? false) {
        obj["CorrectionDate"] = subjectiveTestDetail.correctionDate;
      }

      if (subjectiveTestDetail.createdOn?.isNotEmpty ?? false) {
        obj["CreatedOn"] = subjectiveTestDetail.createdOn;
      }

      if (subjectiveTestDetail.createdBy?.isNotEmpty ?? false) {
        obj["CreatedBy"] = subjectiveTestDetail.createdBy;
      }

      if (subjectiveTestDetail.modifiedOn?.isNotEmpty ?? false) {
        obj["ModifiedOn"] = subjectiveTestDetail.modifiedOn;
      }

      if (subjectiveTestDetail.modifiedBy?.isNotEmpty ?? false) {
        obj["ModifiedBy"] = subjectiveTestDetail.modifiedBy;
      }

      obj["IsDeleted"] = subjectiveTestDetail.isDeleted ?? false;
    } catch (e) {
      print("Error while creating JSON: $e");
    }
    return jsonEncode(obj);
  }

  Future<Response> sendSubjectivePaperImageDetails(
      SubjectiveAnswerSheetModel model) async {
    try {
      var url = Endpoints.subjectivePaperImageDetails;
      final requestData = getSubAnswersheetJSON(model);
      return await dio.post(url, data: requestData);
    } on DioException catch (error) {
      throw AppExceptions.fromDioError(error).errorMessage();
    } catch (e) {
      rethrow;
    }
  }

  String getSubAnswersheetJSON(
      SubjectiveAnswerSheetModel subAnswersheetDetail) {
    Map<String, dynamic> obj = {};
    String encodedImage = "";

    try {
      obj["SubjectivePaperCorrectionAnswerSheetId"] =
          subAnswersheetDetail.answerSheetId != null
              ? subAnswersheetDetail.answerSheetId.toString()
              : "";

      obj["SubjectivePaperCorrectionSummaryId"] =
          subAnswersheetDetail.subjPaperCorrectionSummaryId?.isEmpty ?? true
              ? ""
              : subAnswersheetDetail.subjPaperCorrectionSummaryId;

      if (subAnswersheetDetail.answerSheetImagePath?.isNotEmpty ?? false) {
        // Read the image file
        File imageFile = File(subAnswersheetDetail.answerSheetImagePath!);
        if (imageFile.existsSync()) {
          typed_data.Uint8List imageBytes = imageFile.readAsBytesSync();
          encodedImage = "data:image/jpeg;base64,${base64Encode(imageBytes)}";
          obj["AnswerSheetImage"] = encodedImage;
        }
      } else {
        obj["AnswerSheetImage"] = "";
      }

      obj["CorrectionDetails"] =
          subAnswersheetDetail.correctionDetails?.isEmpty ?? true
              ? ""
              : subAnswersheetDetail.correctionDetails;
      obj["SheetSequenceNo"] = subAnswersheetDetail.sheetSequenceNo ?? 0;
      obj["CreatedOn"] = subAnswersheetDetail.createdOn?.isEmpty ?? true
          ? ""
          : subAnswersheetDetail.createdOn;
      obj["CreatedBy"] = subAnswersheetDetail.createdBy?.isEmpty ?? true
          ? ""
          : subAnswersheetDetail.createdBy;
      obj["ModifiedOn"] = subAnswersheetDetail.modifiedOn?.isEmpty ?? true
          ? ""
          : subAnswersheetDetail.modifiedOn;
      obj["ModifiedBy"] = subAnswersheetDetail.modifiedBy?.isEmpty ?? true
          ? ""
          : subAnswersheetDetail.modifiedBy;
      obj["IsDeleted"] = subAnswersheetDetail.isDeleted ?? false;
    } catch (e) {
      print("Error while generating JSON: $e");
    }

    return jsonEncode(obj);
  }

  Future<Response> sendSubjectiveTestSummeryStatusDetails(
      SubjectiveTestSummaryModel model) async {
    try {
      pref.disableAppCode = true;
      var url = sprintf(Endpoints.subjectivePaperUploadStatusDetails,
          [model.subjPaperCorrectionSummaryId, model.correctionStatus]);
      return await dio.post(url,
          options: Options(headers: {
            "appversion": AppHelper.instance.getVersionNumber(),
            "AppId": "1",
            "DeviceCode": pref.deviceCode,
            "Token": pref.token,
            "InstitutionId": '${pref.userModel?.institutionId ?? 0}',
          }));
    } on DioException catch (error) {
      pref.disableAppCode = false;

      throw AppExceptions.fromDioError(error).errorMessage();
    } catch (e) {
      pref.disableAppCode = false;
      rethrow;
    }
  }
}

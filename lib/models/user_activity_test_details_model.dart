import 'package:flutter/foundation.dart';
import 'package:robomate/models/question_model.dart';

class UserActivityTestDetailModel {
  String? testType;
  String? testScoreIndividualID;
  String? userCode;
  String? centerCode;
  String? batchCode;
  String? productCode;
  String? productContentCode;
  String? testCode;
  String? testActualDuration;
  String? testAttemptedDuration;
  String? testTotalMarks;
  String? marksObtained;
  String? totalQuestion;
  String? skipQuestionCount;
  String? rightAnswerCount;
  String? wrongAnswerCount;
  String? percentage;
  String? attemptedTestDate;
  String? attemptCount;
  List<QuestionModel>? questionList;
  String? testSummeryDetailID;

  UserActivityTestDetailModel({
    this.testType,
    this.testScoreIndividualID,
    this.userCode,
    this.centerCode,
    this.batchCode,
    this.productCode,
    this.productContentCode,
    this.testCode,
    this.testActualDuration,
    this.testAttemptedDuration,
    this.testTotalMarks,
    this.marksObtained,
    this.totalQuestion,
    this.skipQuestionCount,
    this.rightAnswerCount,
    this.wrongAnswerCount,
    this.percentage,
    this.attemptedTestDate,
    this.attemptCount,
    this.questionList,
    this.testSummeryDetailID,
  });

  factory UserActivityTestDetailModel.fromJson(Map<String, dynamic> json) {
    return UserActivityTestDetailModel(
      testType: json['TestType'],
      testScoreIndividualID: json['TestScoreIndividualDetailsId'] ??
          json['ObjTestScoreIndividualDetailsId'],
      userCode: json["StudentUserCode"] ?? json['UserCode'],
      centerCode: json['CenterCode'],
      batchCode: json['BatchCode'],
      productCode: json['ProductCode'],
      productContentCode: json['ProductContentCode'],
      testCode: json['TestCode'],
      testActualDuration: json['TestActualDuration'],
      testAttemptedDuration: json['TestAttemptedDuration'],
      testTotalMarks: json['TestTotalMarks'],
      marksObtained: json['MarksObtained'],
      totalQuestion: json["TestTotalMarks"] ?? json['TotalQuestion'],
      skipQuestionCount: json['SkipQuestionCount'],
      rightAnswerCount: json['RightAnswerCount'],
      wrongAnswerCount: json['WrongAnswerCount'],
      percentage: json['Percentage'],
      attemptedTestDate: json['AttemptedTestDate'],
      attemptCount: json["TestAttemptedCount"],
      questionList: (json['Question'] as List<dynamic>?)
          ?.map((e) => QuestionModel.fromJson(e))
          .toList(),
      testSummeryDetailID: json['TestScoreSummaryDetailsId'] ??
          json["ObjTestScoreSummaryDetailsId"],
    );
  }
  Map<String, dynamic> toMap() {
    final Map<String, dynamic> data = <String, dynamic>{};
    data['TestType'] = testType;
    data['ObjTestScoreIndividualDetailsId'] = testScoreIndividualID;
    data['UserCode'] = userCode;
    data['CenterCode'] = centerCode;
    data['BatchCode'] = batchCode;
    data['ProductCode'] = productCode;
    data['ProductContentCode'] = productContentCode;
    data['TestCode'] = testCode;
    data['TestActualDuration'] = testActualDuration;
    data['TestAttemptedDuration'] = testAttemptedDuration;
    data['TestTotalMarks'] = testTotalMarks;
    data['MarksObtained'] = marksObtained;
    data['TotalQuestion'] = totalQuestion;
    data['SkipQuestionCount'] = skipQuestionCount;
    data['RightAnswerCount'] = rightAnswerCount;
    data['WrongAnswerCount'] = wrongAnswerCount;
    data['Percentage'] = percentage;
    data['AttemptedTestDate'] = attemptedTestDate;
    data['TestAttemptedCount'] = attemptCount;
    data['ObjTestScoreSummaryDetailsId'] = testSummeryDetailID;
    return data;
  }

  Map<String, dynamic> toJson() {
    final Map<String, dynamic> data = <String, dynamic>{};
    data['TestType'] = testType;
    data['TestScoreIndividualID'] = testScoreIndividualID;
    data['UserCode'] = userCode;
    data['CenterCode'] = centerCode;
    data['BatchCode'] = batchCode;
    data['ProductCode'] = productCode;
    data['ProductContentCode'] = productContentCode;
    data['TestCode'] = testCode;
    data['TestActualDuration'] = testActualDuration;
    data['TestAttemptedDuration'] = testAttemptedDuration;
    data['TestTotalMarks'] = testTotalMarks;
    data['MarksObtained'] = marksObtained;
    data['TotalQuestion'] = totalQuestion;
    data['SkipQuestionCount'] = skipQuestionCount;
    data['RightAnswerCount'] = rightAnswerCount;
    data['WrongAnswerCount'] = wrongAnswerCount;
    data['Percentage'] = percentage;
    data['AttemptedTestDate'] = attemptedTestDate;
    data['TestSummeryDetailID'] = testSummeryDetailID;
    return data;
  }
}

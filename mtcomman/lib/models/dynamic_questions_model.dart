// i.putExtra("QuestionCode", QuestionPaperCode);
// i.putExtra("Duration", duration);
// i.putExtra("isTest", isTest);
// i.putExtra("TestCode", mTestCode);
// i.putExtra("ProductContentCode", mProductContentCode);
// i.putExtra("NoofQuestion", NoofQuestion);
// i.putExtra("TotalMarks", TotalMarks);
// i.putExtra("testTypeCode", mTestTypeCode);
// i.putExtra("isAvSolution", mIsAvSol);
// i.putExtra("isTextSolution", mIsTestSol);
// i.putExtra("testDisplayName", mTestDisplayName);
// i.putExtra("solutionStatus", mSolutionStatus);
// i.putExtra("noofattempts", Utility.Donullcheck(mAttempt.getText().toString().trim()));
// i.putExtra("isRandom", mIsRandom);

// Duration = extras.getInt("Duration");
// testDisplayName = extras.getString("testDisplayName");
// mTotalMarks = extras.getString("TotalMarks");
// mQuestionPaperCode = extras.getString("QuestionCode");
// isTest = extras.getBoolean("isTest");
// mProductContentCode = extras.getString("ProductContentCode");
// mTestCode = extras.getString("TestCode");
// mNoofQuestion = extras.getString("NoofQuestion");
// mTestTypeCode = extras.getString("testTypeCode");
// mSolutionStatus = extras.getString("solutionStatus");
// isAvSol = extras.getBoolean("isAvSolution");
// isTexttSol = extras.getBoolean("isTextSolution");
// mNoOfAttempts = extras.getInt("noofattempts");

import 'package:mtcomman/models/dynamic_welcome_model.dart';
import 'package:mtcomman/models/welcome_model.dart';

class KTDynamicQuestionsModel {
  final String questionCode;
  final int duration;
  final String testCode;
  final int noOfQuestion;
  final String productContentCode;
  final String totalMarks;
  final String testTypeCode;
  final bool isAvSolution;
  final bool isTestSolution;
  final String testDisplayName;
  final String solutionStatus;
  final int noOfAttempts;
  final bool isRandom;
final String? testStartedPaperId;
  final String deviceUniqueId;

  KTDynamicQuestionsModel({
    required this.questionCode,
    required this.duration,
    required this.testCode,
    required this.noOfQuestion,
    required this.productContentCode,
    required this.totalMarks,
    required this.testTypeCode,
    required this.isAvSolution,
    required this.isTestSolution,
    required this.testDisplayName,
    required this.solutionStatus,
    required this.noOfAttempts,
    required this.isRandom,
      this.testStartedPaperId,
     required this.deviceUniqueId
  });

  factory KTDynamicQuestionsModel.initial() => KTDynamicQuestionsModel(
      questionCode: '',
      duration: 0,
      testCode: '',
      noOfQuestion: 0,
      productContentCode: '',
      totalMarks: '',
      testTypeCode: '',
      isAvSolution: false,
      isTestSolution: false,
      testDisplayName: '',
      solutionStatus: '',
      noOfAttempts: 0,
      isRandom: false,
      testStartedPaperId:'',
      deviceUniqueId:''

  );

  factory KTDynamicQuestionsModel.wrap({
    required KTDynamicWelcomeModel data,
    required String color,
    required String questionCode,
    required String totalMarks,
    required bool isAvSolution,
    required bool isTestSolution,
    required int attempt,
    required String testStartedPaperId,
    required String deviceUniqueId
  }) =>
      KTDynamicQuestionsModel(
          questionCode: questionCode,
          duration: data.duration,
          testCode: data.testCode,
          noOfQuestion: data.noOfQuestion??0,
          totalMarks: totalMarks,
          testTypeCode: data.testTypeCode,
          isAvSolution: isAvSolution,
          isTestSolution: isTestSolution,
          testDisplayName: data.testDisplayName,
          noOfAttempts: attempt,
          isRandom: false,
          productContentCode: data.productContentCode,
          solutionStatus: data.solutionStatus,
          testStartedPaperId:testStartedPaperId,
          deviceUniqueId: deviceUniqueId
      );
}

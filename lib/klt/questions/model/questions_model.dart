import 'package:robomate/klt/welcome/model/welcome_model.dart';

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

class KTQuestionsModel {
  final String questionCode;
  final String duration;
  final String testCode;
  final String noOfQuestion;
  final String productContentCode;
  final String totalMarks;
  final String testTypeCode;
  final String isAvSolution;
  final String isTestSolution;
  final String testDisplayName;
  final String solutionStatus;
  final String noOfAttempts;
  final bool isRandom;

  KTQuestionsModel({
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
  });

  factory KTQuestionsModel.initial() => KTQuestionsModel(
      questionCode: '',
      duration: '',
      testCode: '',
      noOfQuestion: '',
      productContentCode: '',
      totalMarks: '',
      testTypeCode: '',
      isAvSolution: '',
      isTestSolution: '',
      testDisplayName: '',
      solutionStatus: '',
      noOfAttempts: '',
      isRandom: false);

  factory KTQuestionsModel.wrap(
          {
            required KTWelcomeModel data,
            required String color,
            required String questionCode,
            required String totalMarks,
            required String isAvSolution,
            required String isTestSolution,
            required String attempt,

          }) =>
      KTQuestionsModel(
          questionCode: questionCode,
          duration: data.duration,
          testCode: data.testCode,
          noOfQuestion: data.noOfQuestion,
          totalMarks: totalMarks,
          testTypeCode: data.testTypeCode,
          isAvSolution: isAvSolution,
          isTestSolution: isTestSolution,
          testDisplayName: data.testDisplayName,
          noOfAttempts: attempt,
          isRandom: false,
          productContentCode: data.productContentCode,
          solutionStatus: data.solutionStatus);
}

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

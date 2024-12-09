

import 'package:robomate/klt/features/summary/model/summary_model.dart';

class DynamicSummaryModel {
  final String totalMarks;
  final double obtainedMarks;
  final int numberOfQuestions;
  final int numberOfAttempts;
  final int skippedCount;
  final String timeSpent;
  final int rightAnswerCounts;
  final int wrongAnswerCounts;
  final String testTypeCode;
  final String testCode;
  final String solutionStatus;
  final String questionPaperCode;
  final int duration;
  final String productContentCode;
  final String testDisplayName;
  final bool isAvSolution;
  final bool isTextSolution;
  final int onlineAssignmentId;
  final String deviceUniqueId;
  final String testStartedPaperId ;

  DynamicSummaryModel(
      {required this.totalMarks,
        required this.obtainedMarks,
        required this.numberOfQuestions,
        required this.numberOfAttempts,
        required this.skippedCount,
        required this.timeSpent,
        required this.rightAnswerCounts,
        required this.wrongAnswerCounts,
        required this.duration,
        required this.testTypeCode,
        required this.testCode,
        required this.solutionStatus,
        required this.questionPaperCode,
        required this.productContentCode,
        required this.testDisplayName,
        required this.isAvSolution,
        required this.isTextSolution,
        required this.onlineAssignmentId ,
        required this.deviceUniqueId,
        required this.testStartedPaperId,


      });

  factory DynamicSummaryModel.initial() => DynamicSummaryModel(
      testTypeCode: '',
      testCode: '',
      solutionStatus: '',
      questionPaperCode: '',
      productContentCode: '',
      testDisplayName: '',
      isAvSolution: false,
      isTextSolution: false,
      totalMarks: '',
      obtainedMarks: 0,
      numberOfQuestions: 0,
      numberOfAttempts: 0,
      skippedCount: 0,
      timeSpent: '',
      rightAnswerCounts: 0,
      wrongAnswerCounts: 0,
      duration: 0,
      onlineAssignmentId: 0,
      deviceUniqueId: '',
      testStartedPaperId:''
  );

  factory DynamicSummaryModel.setData(
      {required String totalMarks,
        required double obtainedMarks,
        required int numberOfQuestions,
        required int numberOfAttempts,
        required int skippedCount,
        required String timeSpent,
        required int rightAnswerCounts,
        required int wrongAnswerCounts,
        required String testTypeCode,
        required String testCode,
        required String solutionStatus,
        required String questionPaperCode,
        required int duration,
        required String productContentCode,
        required String testDisplayName,
        required bool isAvSolution,
        required bool isTextSolution,
        required int onlineAssignmentId,
        required String deviceUniqueId,
        required String testStartedPaperId
      }) =>

      DynamicSummaryModel(
        testTypeCode: testTypeCode,
        testCode: testCode,
        solutionStatus: solutionStatus,
        questionPaperCode: questionPaperCode,
        productContentCode: productContentCode,
        testDisplayName: testDisplayName,
        isAvSolution: isAvSolution,
        isTextSolution: isTextSolution,
        totalMarks: totalMarks,
        obtainedMarks: obtainedMarks,
        numberOfQuestions: numberOfQuestions,
        numberOfAttempts: numberOfAttempts,
        skippedCount: skippedCount,
        timeSpent: timeSpent,
        rightAnswerCounts: rightAnswerCounts,
        wrongAnswerCounts: wrongAnswerCounts,
        duration: duration,
          onlineAssignmentId: onlineAssignmentId,
          deviceUniqueId: deviceUniqueId,
          testStartedPaperId:testStartedPaperId
      );

}

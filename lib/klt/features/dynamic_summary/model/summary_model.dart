// i.putExtra("total_marks", mTotalMarks);
// i.putExtra("obtained_marks", String.valueOf(finalObtainedMarks));
// i.putExtra("no_of_question", String.valueOf(MTGlobalDataManager.getInstance().getQuestionList().size()));
// i.putExtra("no_of_attempts", String.valueOf(mNoOfAttempts));
// i.putExtra("skipped", String.valueOf(finalSkipQuestionCount));
// i.putExtra("time_spend", attemptedTime);
// i.putExtra("right_ans_count", String.valueOf(finalRightAnswerCount));
// i.putExtra("wrong_ans_count", String.valueOf(finalwrongAnsCount));
// i.putExtra("testTypeCode", mTestTypeCode);
// i.putExtra("testCode", mTestCode);
// i.putExtra("solutionStatus", mSolutionStatus);
// i.putExtra("QuestionPaperCode", mQuestionPaperCode);
// i.putExtra("Duration", Duration);
// i.putExtra("ProductContentCode", mProductContentCode);
// i.putExtra("isAvSolution", isAvSol);
// i.putExtra("isTextSolution", isTexttSol);
// i.putExtra("testDisplayName", testDisplayName);

class SummaryModel {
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

  SummaryModel(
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
      required this.isTextSolution});

  factory SummaryModel.initial() => SummaryModel(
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
      );

  factory SummaryModel.setData(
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
          required bool isTextSolution}) =>

      SummaryModel(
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
      );
}

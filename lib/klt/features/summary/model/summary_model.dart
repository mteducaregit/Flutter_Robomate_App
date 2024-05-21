// mTestTypeCode = extras.getString("testTypeCode");
// mTestCode = extras.getString("testCode");
// mSolutionStatus = extras.getString("solutionStatus");
// mQuestionPaperCode = extras.getString("QuestionPaperCode");
// Duration = extras.getInt("Duration");
// mProductContentCode = extras.getString("ProductContentCode");
// isAvSol = extras.getBoolean("isAvSolution");
// isTexttSol = extras.getBoolean("isTextSolution");
// testDisplayName = extras.getString("testDisplayName");

class SummaryModel {
  final String testTypeCode;
  final String testCode;
  final String solutionStatus;
  final String questionPaperCode;
  final String productContentCode;
  final String testDisplayName;
  final int totalSpentTime;
  final bool isAvSolution;
  final bool isTextSolution;

  SummaryModel(
      {required this.testTypeCode,
      required this.testCode,
      required this.solutionStatus,
      required this.questionPaperCode,
      required this.productContentCode,
      required this.testDisplayName,
      required this.totalSpentTime,
      required this.isAvSolution,
      required this.isTextSolution});

  factory SummaryModel.initial() => SummaryModel(
      testTypeCode: '',
      testCode: '',
      solutionStatus: '',
      questionPaperCode: '',
      productContentCode: '',
      testDisplayName: '',
      totalSpentTime: 0,
      isAvSolution: false,
      isTextSolution: false);

  factory SummaryModel.setData({
    required String testTypeCode,
    required String testCode,
    required String solutionStatus,
    required String questionPaperCode,
    required String productContentCode,
    required String testDisplayName,
    required int totalSpentTime,
    required bool isAvSolution,
    required bool isTextSolution,
  }) =>
      SummaryModel(
          testTypeCode: testTypeCode,
          testCode: testCode,
          solutionStatus: solutionStatus,
          questionPaperCode: questionPaperCode,
          productContentCode: productContentCode,
          testDisplayName: testDisplayName,
          totalSpentTime: totalSpentTime,
          isAvSolution: isAvSolution,
          isTextSolution: isTextSolution);
}

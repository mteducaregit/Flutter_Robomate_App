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
  final int duration;
  final bool isAvSolution;
  final bool isTextSolution;

  SummaryModel(
      {required this.testTypeCode,
      required this.testCode,
      required this.solutionStatus,
      required this.questionPaperCode,
      required this.productContentCode,
      required this.testDisplayName,
      required this.duration,
      required this.isAvSolution,
      required this.isTextSolution});

  factory SummaryModel.initial() => SummaryModel(
      testTypeCode: '',
      testCode: '',
      solutionStatus: '',
      questionPaperCode: '',
      productContentCode: '',
      testDisplayName: '',
      duration: 0,
      isAvSolution: false,
      isTextSolution: false);

  factory SummaryModel.debug() => SummaryModel(
      testTypeCode: 'TEST_TYPE_CODE',
      testCode: 'TEST_CODE',
      solutionStatus: 'SOLUTION_STATUS',
      questionPaperCode: 'QUESTION_PAPER_CODE',
      productContentCode: 'PRODUCT_CONTENT_CODE',
      testDisplayName: 'TEST_DISPLAY_NAME',
      duration: 0,
      isAvSolution: false,
      isTextSolution: false);
}

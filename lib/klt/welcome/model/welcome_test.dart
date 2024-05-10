class WelcomeTest {
  final String noOfQuestion;
  final String testCategory;
  final String chapterCode;
  final String testDisplayName;
  final String contentTypeCode;
  final String testCode;
  final String productContentCode;
  final String duration;
  final String testTypeCode;
  final String solutionStatus;
  final bool isQuestionChanged;

  WelcomeTest(
      {this.noOfQuestion = '',
      this.testCategory = '',
      this.chapterCode = '',
      this.testDisplayName = '',
      this.contentTypeCode = '',
      this.testCode = '',
      this.productContentCode = '',
      this.duration = '',
      this.testTypeCode = '',
      this.solutionStatus = '',
      this.isQuestionChanged = false});
}

// i.putExtra("NoofQuestion", vo.getDimension2Value());
// i.putExtra("TestCategory", vo.getTestCategoryName());
// i.putExtra("ChapterCode", vo.getChapterCode());
// i.putExtra("testDisplayName", vo.getProductContentDisplayName());
// i.putExtra("ContentTypeCode", vo.getContentTypeCode());
// i.putExtra("TestCode", vo.getTestCode());
// i.putExtra("ProductContentCode", vo.getProductConentCode());
// i.putExtra("Duration", Integer.parseInt(vo.getDimension3Value()));
// i.putExtra("isTest", isTest);
// i.putExtra("testTypeCode", vo.getContentTypeCode());
// i.putExtra("solutionStatus", vo.getSolutionStatus());
// i.putExtra("isquestionChanged", vo.IsQuestionUpdated());

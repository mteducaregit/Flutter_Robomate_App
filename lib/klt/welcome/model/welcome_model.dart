import '../../../models/product_content_details_model.dart';

class KTWelcomeModel {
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
  final String color;

  KTWelcomeModel(
      {required this.noOfQuestion,
      required this.testCategory,
      required this.chapterCode,
      required this.testDisplayName,
      required this.contentTypeCode,
      required this.testCode,
      required this.productContentCode,
      required this.duration,
      required this.testTypeCode,
      required this.solutionStatus,
      required this.isQuestionChanged,
      required this.color});

  factory KTWelcomeModel.initial() => KTWelcomeModel(
      noOfQuestion: '',
      testCategory: '',
      chapterCode: '',
      testDisplayName: '',
      contentTypeCode: '',
      testCode: '',
      productContentCode: '',
      duration: '',
      testTypeCode: '',
      solutionStatus: '',
      isQuestionChanged: false,
      color: '');

  factory KTWelcomeModel.wrap(
          {required ProductContentDetailModel data, required String color}) =>
      KTWelcomeModel(
          noOfQuestion: data.dimension2Value ?? '',
          testCategory: data.testCategoryName ?? '',
          chapterCode: data.chapterCode ?? '',
          testDisplayName: data.productContentDisplayName ?? '',
          contentTypeCode: data.contentTypeCode ?? '',
          testCode: data.testCode ?? '',
          productContentCode: data.productContentCode ?? '',
          duration: data.dimension3Value ?? '',
          testTypeCode: data.contentTypeCode ?? '',
          solutionStatus: data.solutionStatus ?? '',
          isQuestionChanged: data.isQuestionUpdated ?? false,
          color: color);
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

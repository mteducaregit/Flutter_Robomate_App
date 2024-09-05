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

import '../../../../models/dynamic_test_tile_model.dart';
import '../../../../models/product_content_details_model.dart';

class KTWelcomeModel {
  final int? noOfQuestion;
  final String testCategory;
  final String chapterCode;
  final String testDisplayName;
  final String contentTypeCode;
  final String testCode;
  final String productContentCode;
  final int duration;
  final String testTypeCode;
  final String solutionStatus;
  final bool isQuestionChanged;
  final int? attempts;
  final String? questionCode;
  final String? totalMarks;

  KTWelcomeModel({
    required this.noOfQuestion,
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
      this.attempts,
    this.questionCode,
    this.totalMarks,
  });

  factory KTWelcomeModel.initial() => KTWelcomeModel(
        noOfQuestion: 0,
        testCategory: '',
        chapterCode: '',
        testDisplayName: '',
        contentTypeCode: '',
        testCode: '',
        productContentCode: '',
        duration: 0,
        testTypeCode: '',
        solutionStatus: '',
        isQuestionChanged: false,
       attempts:0,
      questionCode:'',
    totalMarks: ''
      );

  factory KTWelcomeModel.wrap(
      {required ProductContentDetailModel data, required String color}) {
    int durationInt = int.parse(data.dimension3Value ?? '0');
    int noOfQuestionInt = int.parse(data.dimension2Value ?? '0');
    return KTWelcomeModel(
      noOfQuestion: noOfQuestionInt,
      testCategory: data.testCategoryName ?? '',
      chapterCode: data.chapterCode ?? '',
      testDisplayName: data.productContentDisplayName ?? '',
      contentTypeCode: data.contentTypeCode ?? '',
      testCode: data.testCode ?? '',
      productContentCode: data.productContentCode ?? '',
      duration: durationInt,
      testTypeCode: data.contentTypeCode ?? '',
      solutionStatus: data.solutionStatus ?? '',
      isQuestionChanged: data.isQuestionUpdated ?? false);
  }

  factory KTWelcomeModel.testTileWrap(
      {required TestTileModel data, required String color}) {
    int? noOfQuestionInt = int.tryParse(data.paperTotalQuestion ?? '0');
    return KTWelcomeModel(
        noOfQuestion: noOfQuestionInt,
        testCategory: data.testCategoryName ?? '',
        chapterCode: data.chapterCode ?? '',
        testDisplayName: data.productContentDisplayName ?? '',
        contentTypeCode: data.contentTypeCode ?? '',
        testCode: data.testCode ?? '',
        productContentCode:  '',
        duration: data.paperTotalDuration??0,
        testTypeCode: data.contentTypeCode ?? '',
        solutionStatus: data.solutionStatus ?? '',
        isQuestionChanged: data.isQuestionUpdated ?? false,
        attempts:data.lastAttemptNumber??0,
        questionCode: "",
        totalMarks: data.paperTotalMarks,


    );
  }
}

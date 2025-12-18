import 'package:mtcomman/models/product_content_details_model.dart';

class KTAnswerUploadModel {
  final String color;
  final String testName;
  final String testCode;
  final String testTypeCode;
  final String productContentCode;
  final String testTotalMarks;
  final bool isTestUploaded;

  KTAnswerUploadModel({
    required this.color,
    required this.testName,
    required this.testCode,
    required this.testTypeCode,
    required this.productContentCode,
    required this.testTotalMarks,
    required this.isTestUploaded,
  });

  factory KTAnswerUploadModel.initial() => KTAnswerUploadModel(
      color: '',
      testName: '',
      testCode: '',
      testTypeCode: '',
      productContentCode: '',
      testTotalMarks: '',
      isTestUploaded: true);

  factory KTAnswerUploadModel.wrap(
          {required ProductContentDetailModel data,
            required bool? isTestUploaded,
            required String color}) =>
      KTAnswerUploadModel(
          testName: data.productContentDisplayName ?? '',
          testCode: data.testCode ?? '',
          testTypeCode: data.contentTypeCode ?? '',
          productContentCode: data.productContentCode ?? '',
          testTotalMarks: data.paperTotalMarks ?? '',
          isTestUploaded: isTestUploaded ?? false,
          color: color);
}

// i.putExtra("TestName", vo.getProductContentDisplayName());
// i.putExtra("TestCode", vo.getTestCode());
// i.putExtra("testTypeCode", vo.getContentTypeCode());
// i.putExtra("ProductContentCode", vo.getProductConentCode());
// i.putExtra("testTotalMarks", vo.getTotalMarks());
// i.putExtra("isTestUploaded", true);

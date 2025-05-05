// i.putExtra("isRandom", getIntent().getExtras().getBoolean("isRandom"));
// i.putExtra("isTest", false);

// i.putExtra("QuestionCode", mQuestionPaperCode);
// i.putExtra("TestCode", mTestCode);
// i.putExtra("testTypeCode", mTestTypeCode);
// i.putExtra("solutionStatus", mSolutionStatus);
// i.putExtra("Duration", Duration);
// i.putExtra("ProductContentCode", mProductContentCode);
// i.putExtra("isAvSolution", isAvSol);
// i.putExtra("isTextSolution", isTexttSol);
// i.putExtra("testDisplayName", testDisplayName);

// i.putExtra("QuestionCode", QuestionPaperCode);
// i.putExtra("TestCode", vo.getTestCode());
// i.putExtra("testTypeCode", vo.getContentTypeCode());
// i.putExtra("solutionStatus", vo.getSolutionStatus());
// i.putExtra("Duration", Integer.parseInt(vo.getDimension3Value()));
// i.putExtra("ProductContentCode", vo.getProductConentCode());
// i.putExtra("isAvSolution", testVO.IsAVSolution());
// i.putExtra("isTextSolution", testVO.IsTextSolution());
// i.putExtra("testDisplayName", vo.getProductContentDisplayName());

import 'package:robomate/klt/features/summary/model/summary_model.dart';
import 'package:mtcomman/models/test_model.dart';

import 'package:mtcomman/models/product_content_details_model.dart';
import '../../summary/model/dyanmic_summary_model.dart';

class KTDynamicAnswerModel {
  final String questionPaperCode;
  final String testCode;
  final String testTypeCode;
  final String solutionStatus;
  final int duration;
  final String productContentCode;
  final String testDisplayName;
  final bool isAvSolution;
  final bool isTextSolution;
  final bool isRandom;
  final String? testStartedPaperId;
  final String deviceUniqueId;
  final int onlineAssignmentId;

  KTDynamicAnswerModel(
      {required this.questionPaperCode,
      required this.testCode,
      required this.testTypeCode,
      required this.solutionStatus,
      required this.duration,
      required this.productContentCode,
      required this.testDisplayName,
      required this.isAvSolution,
      required this.isTextSolution,
      required this.isRandom,
        this.testStartedPaperId,
        required this.deviceUniqueId,
        required this.onlineAssignmentId,

      });

  factory KTDynamicAnswerModel.initial() => KTDynamicAnswerModel(
      questionPaperCode: "",
      testCode: '',
      testTypeCode: '',
      solutionStatus: '',
      duration: 0,
      productContentCode: '',
      testDisplayName: '',
      isAvSolution: false,
      isTextSolution: false,
      isRandom:false,
      testStartedPaperId:'',
      deviceUniqueId:'',
      onlineAssignmentId:0

  );

  factory KTDynamicAnswerModel.wrap({required DynamicSummaryModel data}) {
    return KTDynamicAnswerModel(
        questionPaperCode: data.questionPaperCode,
        testCode: data.testCode,
        testTypeCode: data.testTypeCode,
        solutionStatus: data.solutionStatus,
        duration: data.duration,
        productContentCode: data.productContentCode,
        testDisplayName: data.testDisplayName,
        isAvSolution: data.isAvSolution,
        isTextSolution: data.isTextSolution,
        isRandom:false,
        testStartedPaperId:data.testStartedPaperId,
        deviceUniqueId:data.deviceUniqueId,
        onlineAssignmentId:data.onlineAssignmentId

    );
  }

  factory KTDynamicAnswerModel.wrapFromChapter(
      {required TestModel test, required ProductContentDetailModel product}) {
    String questionPaperCode = test.paperQuestionCode ?? "";
    int duration = int.parse(product.dimension3Value ?? '0');
    String testCode = product.testCode ?? '';
    String productContentCode = product.productContentCode ?? '';
    String testDisplayName = product.productContentDisplayName ?? "";
    String testTypeCode = product.contentTypeCode ?? "";
    bool isAvSolution = test.isAVSolution ?? false;
    bool isTextSolution = test.isTextSolution ?? false;
    String solutionStatus = product.solutionStatus ?? "";

    return KTDynamicAnswerModel(
        questionPaperCode: questionPaperCode,
        testCode: testCode,
        testTypeCode: testTypeCode,
        solutionStatus: solutionStatus,
        duration: duration,
        productContentCode: productContentCode,
        testDisplayName: testDisplayName,
        isAvSolution: isAvSolution,
        isTextSolution: isTextSolution,
        isRandom:false,
        testStartedPaperId:'',
        deviceUniqueId:'',
        onlineAssignmentId:0
    );
  }
}

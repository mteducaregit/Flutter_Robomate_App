import 'package:robomate/models/product_content_details_model.dart';
import 'package:robomate/models/question_model.dart';

import '../../models/test_model.dart';

abstract class TestModuleRepository {
  Future<TestModel?> loadTestModelFromDb({required String testCode});

  Future<String?> loadTestCompletedDataFromDb(
      {required String userCode, required String productContentCode});

  Future<List<QuestionModel>> loadQuestionsFromDb(
      {required String questionCode});

  Future<String?> getProductDbPath();

  Future<List<ProductContentDetailModel>> getTestListFromDb({
    required String userCode,
    required String productCode,
    required String chapterCode,
    required String contentTypeCode,
    required String centerCode,
    required String batchCode,
  });

  // todo;
  Future<bool> fetchQuestions({
    required String date,
    required String testCode,
  });

  Future<bool> insertTestResult({
    required TestModel testModel,
  });

  Future<String?> getTestSummaryDetails({
  required String productContentCode,
  required String userCode});

  Future<void> updateSolutionViewCount({
    required String userCode,
    required String productContentCode,
    required String testCategory,
});

  Future<TestModel?> getQuestionListWithSolution({
    required String productContentCode,
    required String userCode,
    required String questionPaperCode,
    required String testTypeCode,

  });

}

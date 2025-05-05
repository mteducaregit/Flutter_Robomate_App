import 'package:robomate/klt/features/upload/model/subjective_test_delete_summary_model.dart';
import 'package:mtcomman/models/product_content_details_model.dart';
import 'package:mtcomman/models/question_model.dart';
import 'package:mtcomman/models/subject_test_summary_model.dart';
import 'package:mtcomman/models/subjective_answer_sheet_model.dart';

import 'package:mtcomman/models/test_model.dart';

abstract class TestModuleRepository {
  Future<TestModel?> loadTestModelFromDb({required String testCode});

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

  Future<bool> fetchQuestions({
    required String date,
    required String testCode,
  });

  Future<(bool, String)> postUserSyncConfig({
    required String userCode,
    required String productCode,
  });

  Future<bool> insertTestResult({
    required TestModel testModel,
  });

  Future<List<dynamic>> getTestSummaryDetails(
      {required String productContentCode, required String userCode});

  Future<void> updateSolutionViewCount({
    required String userCode,
    required String productContentCode,
    required String testCategory,
  });

  Future<TestModel> getQuestionListWithSolution({
    required String firstIndividualId,
    required String lastIndividualId,
    required String questionPaperCode,
    required String testTypeCode,
  });

  Future<List<QuestionModel>> getQuestionFirstAttemptList({
    required String firstIndividualId,
    required String questionPaperCode,
    required String testTypeCode,
  });

  Future<List<QuestionModel>> getQuestionLastAttemptList({
    required String lastIndividualId,
    required String questionPaperCode,
    required String testTypeCode,
  });

  Future<String> getTimeTableIdForTest({required String productContentCode});

  Future<List<String>> getContentType({required String moduleCode});

  Future<List<ProductContentDetailModel>> getContentList({
    required String moduleCode,
    required String contentTypeCode,
    required String userCode,
  });

  Future<String> getHtmlData({required String productContentCode});

  Future<void> updateRating({
    required String userCode,
    required String productCode,
    required String productContentCode,
    required String rating,
  });

  Future<String> getSubjectiveTest({required String testCode});

  Future<List<
      SubjectiveTestDeleteSummaryModel>> getSubjectiveTestDeleteSummaryDetails();

  Future<List<SubjectiveAnswerSheetModel>> getSubjectivePaperImageDetails({
    required String testTypeCode,
    required String summaryID });

   Future<String> manipulateSubjectiveTestSummaryDetails({
     required SubjectiveTestSummaryModel model,
    });

   Future<int> manipulateIndSubjectiveAnswerSheetPaper({
     required SubjectiveAnswerSheetModel model
   });
   Future<List<SubjectiveAnswerSheetModel>?> getSubjectiveAnswerSheetList({
     required String testTypeCode,
     required String testCode,
     required String userCode
});

   Future<bool> getServiceData({
     required String url
});

   Future<bool> sendVideoAccessCountDetails({
     required  String userCode, required String courseCode,required  bool isAv,
    });

   Future<String?> sendSubjectiveTestDetails({required SubjectiveTestSummaryModel model});


  Future<List<SubjectiveTestSummaryModel>> getSubjectiveTestSummaryDetails({
     required String userCode,
    required String productContentCode,

  });

  Future<String?> updateSummaryIdToPaperAnswerSheet({
    String? SummaryId,
    required String TestCode,
    required String TestTypeCode,
    required String userCode
  });

   Future<String?> sendSubjectivePaperImageDetails({required SubjectiveAnswerSheetModel model});

  Future<String?>  setServerAnswerSheetIdToPaper({String? summaryId, int? answerId, String? answerServerId, required String testTypeCode});

  Future<void> isSubjectiveTestUploadComplete({String? serverSummaryId, required String testTypeCode});

  Future<SubjectiveTestSummaryModel> getSummaryIdWiseSubjectiveTestSummaryDetails({String? serverSummaryId});

Future<void> sendSubjectiveTestSummeryStatusDetails({required SubjectiveTestSummaryModel model});

  Future<void> updateSyncStatus({required String tableName, required String columnName, required String columnValue, required String coCoulumnIsSync});
  Future<bool?> isSubjectiveTestUploaded({
    String? testCode
});
}
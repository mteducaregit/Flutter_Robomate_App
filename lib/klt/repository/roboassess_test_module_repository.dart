import 'package:mtcomman/models/dynamic_test_Individual_model.dart';
import 'package:mtcomman/models/product_content_details_model.dart';
import 'package:mtcomman/models/question_model.dart';
import 'package:dio/dio.dart';


import 'package:mtcomman/models/dynamic_test_activity_model.dart';
import 'package:mtcomman/models/dynamic_test_question_details_model.dart';
import 'package:mtcomman/models/test_model.dart';

abstract class RoboAssessTestModuleRepository {
  Future<TestModel?> loadTestModelFromDb({required String testCode});

  Future<List<QuestionModel>> loadQuestionSectionFromDb(
      {required int? onlineAssignmentId});

  Future<List<QuestionModel>> loadQuestionsFromDb(
      {required String testCode,
        required String testStudentAssignmentId,
        required int onlineAssignmentId,
        required bool isOMR,
        required bool isRandom  });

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
     required int onlineAssignmentId ,
    required int attempt
  });
  Future<bool> updateTestStatus({
    required String status,
    required int onlineAssignmentId });
  Future<List<dynamic>> getTestSummaryDetails(
      {required String productContentCode, required String userCode});

  Future<void> updateSolutionViewCount({
    required String userCode,
    required String productContentCode,
    required String testCategory,
  });



  Future<String> getTimeTableIdForTest({required String productContentCode});

  Future<List<String>> getContentType({required String moduleCode});

  Future<List<ProductContentDetailModel>> getContentList({
    required String moduleCode,
    required String contentTypeCode,
    required String userCode,
  });

  Future<String > getHtmlData({required String productContentCode});

  Future<void> updateRating({
    required String userCode,
    required String productCode,
    required String productContentCode,
    required String rating,
  });

  Future<String> getSubjectiveTest({required String testCode});

   Future<List<QuestionModel>>getQuestionList( String? QuestionCode);

  Future<void>  updateTestStatedStatus({required String deviceUniqueId});
  Future<String> getQuestionProperties({required String deviceUniqueId});


  Future<DynamicTestActivityModel>getCurrentAttemptedTestDataForSync({required int onlineAssignmentId ,  required String deviceUniqueId});

  Future<bool> sendDynamicTestDetails(DynamicTestActivityModel model);

  Future<void> updateSyncStatus(DynamicTestIndividualModel model);

  Future<bool> sendUserTestEventStatus({required String userCode, required String onlineStudentAssignmentID,required String screenName,
    required  String appName,required String eventName});
  Future<Response>  getServiceData({required String url});
  Future<void> updateDynamicTestQuestionDetails(DynamicTestQuestionDetailModel model);
Future<void> insertDynTestDetailIfRecordNotExists({required List<QuestionModel>  question , required String deviceUniqueId  ,required String testStudentAssignmentPaperID ,required  bool isUpdate});
}

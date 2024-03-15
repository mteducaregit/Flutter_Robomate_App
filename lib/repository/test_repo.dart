import 'package:dio/dio.dart';
import 'package:robomate/models/subject_test_summary_model.dart';
import 'package:robomate/models/subjective_answer_sheet_model.dart';
import 'package:sprintf/sprintf.dart';

import '../network/app_exceptions.dart';
import '../network/endpoints.dart';
import 'base_repo.dart';

class TestRepository extends BaseRepository {
  Future<Response> getDynamicTestTile(
      String userCode, String productCode, String type, String date) async {
    try {
      if (date.trim().isNotEmpty) {
        return await dio.get(sprintf(Endpoints.dynamicTestTileWithDate,
            [userCode, productCode, type, date]));
      } else {
        return await dio.get(
            sprintf(Endpoints.dynamicTestTile, [userCode, productCode, type]));
      }
    } on DioException catch (error) {
      throw AppExceptions.fromDioError(error).errorMessage();
    } catch (e) {
      rethrow;
    }
  }

  Future<Response> getCorrectSubjectAnswerSheet(
      SubjectiveTestSummaryModel? testSummary) async {
    try {
      return await dio.get(sprintf(Endpoints.correctPaperDetails,
          [testSummary?.subjPaperCorrectionSummaryId ?? ""]));
    } on DioException catch (error) {
      throw AppExceptions.fromDioError(error).errorMessage();
    } catch (e) {
      rethrow;
    }
  }
}

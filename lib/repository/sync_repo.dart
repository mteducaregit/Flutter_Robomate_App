import 'dart:convert';

import 'package:dio/dio.dart';
import 'package:mtcomman/models/gamification_model.dart';
import 'package:mtcomman/models/user_activity_content_details_model.dart';
import 'package:mtcomman/models/user_activity_test_details_model.dart';
import 'package:sprintf/sprintf.dart';

import 'package:mtcomman/helpers/app_message.dart';
import 'package:mtcomman/models/VNoteModel.dart';
import 'package:mtcomman/models/user_activity_lecture_details_model.dart';
import 'package:mtcomman/network/app_exceptions.dart';
import 'package:mtcomman/network/endpoints.dart';
import 'base_repo.dart';

class SyncRepository extends BaseRepository {
  Future<Response> getContentStructure(
      {String? date, String? courseId, String? productId}) async {
    try {
      return date != null
          ? await dio.get(
              sprintf(Endpoints.contentStructureWithDate, [courseId, date]))
          : await dio.get(sprintf(Endpoints.contentStructure, [courseId]));
    } on DioException catch (error) {
      throw AppExceptions.fromDioError(error).errorMessage();
    } catch (e) {
      rethrow;
    }
  }

  Future<Response> sendContentAccessDetails(
      UserActivityContentDetailModel data) async {
    try {
      final requestData = data.toJson();
      return await dio.post(Endpoints.userSendContentActivityDetail,
          data: requestData);
    } on DioException catch (error) {
      throw AppExceptions.fromDioError(error).errorMessage();
    } catch (e) {
      rethrow;
    }
  }

  Future<Response> sendStudentLectureActivityDetails(
      UserActivityLectureDetailModel data) async {
    try {
      final requestData = data.toJson();
      return await dio.post(Endpoints.userSendLectureAttendanceDetails,
          data: requestData);
    } on DioException catch (error) {
      throw AppExceptions.fromDioError(error).errorMessage();
    } catch (e) {
      rethrow;
    }
  }

  Future<Response> sendTestActivityDetails(
      UserActivityTestDetailModel data) async {
    try {
      final requestData = data.toJson();
      return await dio.post(Endpoints.userSendTestDetails, data: requestData);
    } on DioException catch (error) {
      throw AppExceptions.fromDioError(error).errorMessage();
    } catch (e) {
      rethrow;
    }
  }

  Future<Response> sendVNoteList(
      List<VNotesModel> data, String userCode, String courseCode) async {
    try {
      final requestData = getJsonArray(data, userCode, courseCode);

      return await dio.post(Endpoints.userSendVNoteDetails, data: requestData);
    } on DioException catch (error) {
      throw AppExceptions.fromDioError(error).errorMessage();
    } catch (e) {
      rethrow;
    }
  }

  Future<Response> getTestDetails({String? date, String? courseId}) async {
    try {
      return date != null
          ? await dio
              .get(sprintf(Endpoints.userTestDetailWithDate, [courseId, date]))
          : await dio.get(sprintf(Endpoints.userTestDetail, [courseId]));
    } on DioException catch (error) {
      throw AppExceptions.fromDioError(error).errorMessage();
    } catch (e) {
      rethrow;
    }
  }

  Future<Response> getTestQuestionDetails(
      {String? date, String? testCode}) async {
    try {
      return await dio
          .get(sprintf(Endpoints.userTestQuestionDetails, [testCode]));
    } on DioException catch (error) {
      throw AppExceptions.fromDioError(error).errorMessage();
    } catch (e) {
      rethrow;
    }
  }

  Future<Response> getUserLectureScheduleDetails(
      {String? date, String? userCode, String? courseCode}) async {
    try {
      return date != null
          ? await dio.get(sprintf(Endpoints.userLectureScheduleWithDate,
              [userCode, courseCode, date]))
          : await dio.get(
              sprintf(Endpoints.userLectureSchedule, [userCode, courseCode]));
    } on DioException catch (error) {
      final errorMessage = error.response!.data['Error'];
      throw AppMessage.errorMessage(errorMessage);
      //throw AppExceptions.fromDioError(error).errorMessage();
    } catch (e) {
      rethrow;
    }
  }

  Future<Response> getTestActivation(
      {String? date, String? userCode, String? courseCode}) async {
    try {
      return date != null
          ? await dio.get(sprintf(Endpoints.userTestActivationDetailsWithDate,
              [userCode, courseCode, date]))
          : await dio.get(sprintf(
              Endpoints.userTestActivationDetails, [userCode, courseCode]));
    } on DioException catch (error) {
      throw AppExceptions.fromDioError(error).errorMessage();
    } catch (e) {
      rethrow;
    }
  }

  String getJsonArray(
      List<VNotesModel> data, String userCode, String courseCode) {
    List<Map<String, dynamic>> jsonArray = [];
    for (var note in data) {
      jsonArray.add(note.toJson());
    }
    Map<String, dynamic> obj = {
      'VNoteList': jsonArray,
      'UserCode': userCode,
      'CourseCode': courseCode,
    };

    return jsonEncode(obj);
  }

  Future<Response> uploadUserGamificationData(GamificationModel model) async {
    try {
      final requestData = model.toJson();
      return await dio.post(Endpoints.sendUserGamification, data: requestData);
    } on DioException catch (error) {
      throw AppExceptions.fromDioError(error).errorMessage();
    } catch (e) {
      rethrow;
    }
  }
}

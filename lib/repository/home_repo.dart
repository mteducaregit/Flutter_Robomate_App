import 'package:dio/dio.dart';

import '../network/app_exceptions.dart';
import '../network/endpoints.dart';
import '../utils/session_manager.dart';
import 'base_repo.dart';

class HomeRepository extends BaseRepository {
  Future<Response> logout() async {
    try {
      return await dio.post(Endpoints.logOut);
    } on DioException catch (error) {
      throw AppExceptions.fromDioError(error).errorMessage();
    } catch (e) {
      rethrow;
    }
  }

  Future<Response> demoYoutubeVideo() async {
    try {
      return await dio.post(Endpoints.demoYoutubeVideo, data: {"coCode": ""});
    } on DioException catch (error) {
      throw AppExceptions.fromDioError(error).errorMessage();
    } catch (e) {
      rethrow;
    }
  }

  Future<Response> getProductBanner(String? productCode) async {
    try {
      return await dio.get(Endpoints.getProductBanners + (productCode ?? ""));
    } on DioException catch (error) {
      throw AppExceptions.fromDioError(error).errorMessage();
    } catch (e) {
      rethrow;
    }
  }

  Future<Response> getAllLMSCourseList() async {
    try {
      return await dio.get(Endpoints.allLMSCourseList);
    } on DioException catch (error) {
      throw AppExceptions.fromDioError(error).errorMessage();
    } catch (e) {
      rethrow;
    }
  }

  Future<Response> getLiveStats() async {
    try {
      return await dio.get(Endpoints.liveStats ?? "");
    } on DioException catch (error) {
      throw AppExceptions.fromDioError(error).errorMessage();
    } catch (e) {
      rethrow;
    }
  }

  Future<Response> getFreeCourseList() async {
    try {
      return await dio.get(Endpoints.freeCourseList +
          (SessionManager.instance.userModel.userCode ?? ""));
    } on DioException catch (error) {
      throw AppExceptions.fromDioError(error).errorMessage();
    } catch (e) {
      rethrow;
    }
  }

  Future<Response> getBookList(String courseCode) async {
    try {
      return await dio.get(Endpoints.bookList + (courseCode));
    } on DioException catch (error) {
      throw AppExceptions.fromDioError(error).errorMessage();
    } catch (e) {
      rethrow;
    }
  }
}

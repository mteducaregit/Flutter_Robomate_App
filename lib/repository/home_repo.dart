import 'dart:io';

import 'package:dio/dio.dart';
import 'package:path_provider/path_provider.dart';
import 'package:sprintf/sprintf.dart';

import '../helpers/app_logger.dart';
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

  Future<Response> getAllLMSCourseList() async {
    try {
      return await dio.get(Endpoints.allLMSCourseList);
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

  Future<Response> getLiveStats() async {
    try {
      return await dio.get(Endpoints.liveStats);
    } on DioException catch (error) {
      throw AppExceptions.fromDioError(error).errorMessage();
    } catch (e) {
      rethrow;
    }
  }

  Future<Response> getFreeCourseList() async {
    try {
      return await dio.get(Endpoints.getFreeCourseList +
          (SessionManager.instance.userModel.userCode ?? ""));
    } on DioException catch (error) {
      throw AppExceptions.fromDioError(error).errorMessage();
    } catch (e) {
      rethrow;
    }
  }

  Future<Response> sendFreeCourseList(
      {required String? usercode,
      required String? courseCode,
      required String? deviceCode}) async {
    try {
      return await dio.post(Endpoints.sendFreeCourseList, data: {
        "userCode": usercode,
        "courseCode": courseCode,
        "deviceCode": deviceCode
      });
    } on DioException catch (error) {
      throw AppExceptions.fromDioError(error).errorMessage();
    } catch (e) {
      rethrow;
    }
  }

  Future<Response> getCoursePath() async {
    try {
      return await dio.get(Endpoints.courseDB +
          (SessionManager.instance.selectedProduct.productCode ?? ""));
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

  Future<Response> getBookToc(String bookWebId) async {
    try {
      return await dio.get(Endpoints.bookToc + (bookWebId));
    } on DioException catch (error) {
      throw AppExceptions.fromDioError(error).errorMessage();
    } catch (e) {
      rethrow;
    }
  }

  Future<Response> downloadTocBook(
    String url,
    String destinationFileName,
    CancelToken? cancelToken,
    ProgressCallback? progressCallback,
  ) async {
    try {
      return await dio.download(url, destinationFileName,
          cancelToken: cancelToken, onReceiveProgress: (received, total) {
        if (total != -1) {
          AppLogger.log((received / total * 100).toStringAsFixed(0) + "%");
          progressCallback?.call(received, total);
        }
      });
    } on DioException catch (error) {
      throw AppExceptions.fromDioError(error).errorMessage();
    } catch (e) {
      rethrow;
    }
  }

  Future<Response> downloadCourseDB(
    String url,
    String destinationFileName,
    ProgressCallback? progressCallback,
  ) async {
    try {
      return await dio.download(url, destinationFileName,
          onReceiveProgress: (received, total) {
        if (total != -1) {
          AppLogger.log((received / total * 100).toStringAsFixed(0) + "%");
          progressCallback?.call(received, total);
        }
      });
    } on DioException catch (error) {
      throw AppExceptions.fromDioError(error).errorMessage();
    } catch (e) {
      rethrow;
    }
  }

  // todo : this api got 404
  Future<Response> getChapterActivation(
      {required String? userCode,
      required String? productCode,
      required String? date}) async {
    try {
      if (date?.isNotEmpty == true) {
        return await dio.get(sprintf(Endpoints.chapterActivationWithDate,
            [userCode, productCode, date]));
      } else {
        return await dio
            .get(sprintf(Endpoints.chapterActivation, [userCode, productCode]));
      }
    } on DioException catch (error) {
      throw AppExceptions.fromDioError(error).errorMessage();
    } catch (e) {
      rethrow;
    }
  }

  Future<Response> getAccessContentUrl(
      String path, String productContentCode) async {
    try {
      if (productContentCode.isNotEmpty) {
        return await dio.get(sprintf(Endpoints.contentAccessUrlWithProductCode,
            [path, productContentCode]));
      } else {
        return await dio.get(sprintf(Endpoints.contentAccessUrl, [path]));
      }
    } on DioException catch (error) {
      throw AppExceptions.fromDioError(error).errorMessage();
    } catch (e) {
      rethrow;
    }
  }

  Future<Response> sendFeedBack(String? featureRequest) async {
    try {
      return await dio.get(sprintf(Endpoints.feedback, [featureRequest]));
    } on DioException catch (error) {
      throw AppExceptions.fromDioError(error).errorMessage();
    } catch (e) {
      rethrow;
    }
  }

  Future<Response> getUpdateVersion(String url) async {
    try {
      return await dio.get(url);
    } on DioException catch (error) {
      throw AppExceptions.fromDioError(error).errorMessage();
    } catch (e) {
      rethrow;
    }
  }

  Future<Response> getServiceData(String url) async {
    try {
      return await dio.get(url);
    } on DioException catch (error) {
      throw AppExceptions.fromDioError(error).errorMessage();
    } catch (e) {
      rethrow;
    }
  }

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

  Future<Response> getVersionUpdate(
      {String? currentVersion, String? productCode}) async {
    try {
      return await dio
          .get(sprintf(Endpoints.versionUpdate, [currentVersion, productCode]));
    } on DioException catch (error) {
      throw AppExceptions.fromDioError(error).errorMessage();
    } catch (e) {
      rethrow;
    }
  }

  Future<Response> sendUserContentRatingDetails({String? userCode, String? productContentCode, String? rating}) async{
    try {

      return await dio.post(sprintf(Endpoints.sendContentRatingDetail, [userCode, productContentCode,rating]), data:"");
    } on DioException catch (error) {
      throw AppExceptions.fromDioError(error).errorMessage();
    } catch (e) {
      rethrow;
    }

  }

  Future<Response>  getUserContentRatingDetailsWithProductContentCode(String? productContentCode) async{
    try {
      return await dio.get(sprintf(Endpoints.sendContentRatingDetailWithProductContentCode, [ productContentCode]));
    } on DioException catch (error) {
      throw AppExceptions.fromDioError(error).errorMessage();
    } catch (e) {
      rethrow;
    }

  }

  Future<Response>  assignVideoDownloadStatus(
  {required String? userCode,required String? productContentCode,required int appAction}) async{

    try{
 var deviceCode=pref.deviceCode;
       Map<String,dynamic> data = {
         "UserCode":userCode,
         "AppAction" :appAction
       };
        if(!isEmpty(productContentCode)) {
          data["ProductContentCode"] = productContentCode;
        }
 if(!isEmpty(deviceCode)) {
   data["DeviceCode"] = deviceCode;
 }

      return await dio.post(Endpoints.contentDownloadStatus,data: data);

    }on DioException catch (error) {
      throw AppExceptions.fromDioError(error).errorMessage();
    } catch (e) {
      rethrow;
    }

  }

  Future<Response>  getVideoDownloadData(String? url, String? authUrl, String? location) async{
    try{
      Map<String,dynamic> data = {
      };

       if(!isEmpty(authUrl))
         {
           data["Authorization"]=authUrl;
         }

      return await dio.get("",options:Options(
        headers: data,
        responseType: ResponseType.bytes, // For InputStream equivalent
      ) );

    }on DioException catch (error) {
      throw AppExceptions.fromDioError(error).errorMessage();
    } catch (e) {
      rethrow;
    }

  }
}

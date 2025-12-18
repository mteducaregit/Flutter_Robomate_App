import 'dart:async';

import 'package:dio/dio.dart';
import 'package:sprintf/sprintf.dart';

import 'package:mtcomman/helpers/app_logger.dart';
import 'package:mtcomman/helpers/app_message.dart';
import 'package:mtcomman/network/app_exceptions.dart';
import 'package:mtcomman/network/endpoints.dart';
import 'package:mtcomman/utils/session_manager.dart';
import 'base_repo.dart';

class HomeRepository extends BaseRepository {
  bool   isEmpty(String? str) {
    return str == null || str.isEmpty;
  }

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
      var response = await dio.get(Endpoints.getProductBanners + (productCode ?? ""));

     return  response;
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
  Future<Response> getPinCodes() async {
    try {
      return await dio.get( Endpoints. baseApp! + Endpoints.pinCode);
    } on DioException catch (error) {
      throw AppExceptions.fromDioError(error).errorMessage();
    } catch (e) {
      rethrow;
    }
  }
  Future<Response> getAppStoreUserDetailsByToken({required String? token}) async {
    try {
      return await dio.get( Endpoints. baseApp! + sprintf(Endpoints.userDetailsByTokenID,[token]));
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
    Completer<void>? completer,
    CancelToken? cancelToken,
    ProgressCallback? progressCallback,
  ) async {
    try {
      return await dio.download(
        url,
        destinationFileName,
        cancelToken: cancelToken,
        onReceiveProgress: (received, total) async {
          if (total != -1) {
            AppLogger.log("${(received / total * 100).toStringAsFixed(0)}%");
            progressCallback?.call(received, total);

            // Check if the completer has been completed (for cancellation)
            if (completer != null && completer.isCompleted) {
              throw Exception("Download canceled.");
            }
          }
        },
      );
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
          AppLogger.log("${(received / total * 100).toStringAsFixed(0)}%");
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
      if (!isEmpty(date) ) {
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
      throw AppMessage.errorMessage(error.response?.data.toString() ?? "");
    } catch (e) {
      rethrow;
    }
  }

  Future<Response> getMKIOAssetName(
      String path, String productContentCode) async {
    try {
      return await dio.get(sprintf(
          Endpoints.getMKIOAssetNameWithProductContentCode,
          [path, productContentCode]));
    } on DioException catch (error) {
      throw AppExceptions.fromDioError(error).errorMessage();
    } catch (e) {
      rethrow;
    }
  }

  Future<Response> getVideoFlag() async {
    try {
      return await dio.get(Endpoints.courseContentVideoFlag);
    } on DioException catch (error) {
      throw AppExceptions.fromDioError(error).errorMessage();
    } catch (e) {
      rethrow;
    }
  }

  Future<Response> getStreamLocator(String assetName) async {
    try {
      var header = {"authorization": "Bearer ${Endpoints.MKIOToken}"};
      return await mkDio.post(
          sprintf(Endpoints.getStreamLocator, ["mkio", assetName]),
          options: Options(headers: header));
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

  Future<Response> sendUserContentRatingDetails(
      {String? userCode, String? productContentCode, String? rating}) async {
    try {
      return await dio.post(
          sprintf(Endpoints.sendContentRatingDetail,
              [userCode, productContentCode, rating]),
          data: "");
    } on DioException catch (error) {
      throw AppExceptions.fromDioError(error).errorMessage();
    } catch (e) {
      rethrow;
    }
  }

  Future<Response> getUserContentRatingDetailsWithProductContentCode(
      String? productContentCode) async {
    try {
      return await dio.get(sprintf(
          Endpoints.sendContentRatingDetailWithProductContentCode,
          [productContentCode]));
    } on DioException catch (error) {
      throw AppExceptions.fromDioError(error).errorMessage();
    } catch (e) {
      rethrow;
    }
  }

  Future<Response> getRetrieveTracksForISM(String assetName) async {
    try {
      var header = {"x-mkio-token": Endpoints.MKIOToken};
      return await mkDio.get(
          sprintf(Endpoints.getRetriveFromISM, ["mkio", assetName]),
          options: Options(headers: header));
    } on DioException catch (error) {
      throw AppExceptions.fromDioError(error).errorMessage();
    } catch (e) {
      rethrow;
    }
  }

  Future<Response> getMP4URLFromStreamLocator(String? locatorName) async {
    try {
      var header = {"x-mkio-token": Endpoints.MKIOToken};
      return await mkDio.post(
          sprintf(Endpoints.mp4fromStreamLocator, ["mkio", locatorName]),
          options: Options(headers: header));
    } on DioException catch (error) {
      throw AppExceptions.fromDioError(error).errorMessage();
    } catch (e) {
      rethrow;
    }
  }

  Future<Response> createLocator(
      String assetName, String? locatorName, bool hasISMFile) async {
    try {
      var header = {"authorization": "Bearer ${Endpoints.MKIOToken}"};

      return await mkDio.put(
          sprintf(Endpoints.createStreamLocator, [locatorName]),
          data: getLocatorBody(assetName, hasISMFile),
          options: Options(
            headers: header,
          ));
    } on DioException catch (error) {
      throw AppExceptions.fromDioError(error).errorMessage();
    } catch (e) {
      rethrow;
    }
  }

  Future<Map<String, dynamic>> getLocatorBody(
      String assetName, bool hasISMFile) async {
    Map<String, dynamic> jsonObject = {};
    Map<String, dynamic> properties = {};

    if (hasISMFile == true) {
      {
        properties = {
          "streamingPolicyName": "Predefined_ClearKey",
          "defaultContentKeyPolicyName": "ckp01",
          "assetName": assetName,
        };
        jsonObject['properties'] = properties;
      }
    } else {
      properties = {
        "streamingPolicyName": "Predefined_DownloadOnly",
        "defaultContentKeyPolicyName": "ckp01",
        "assetName": assetName,
      };

      jsonObject['properties'] = properties;
    }

    return jsonObject;
  }
}

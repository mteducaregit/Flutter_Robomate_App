import 'dart:convert';

import 'package:dio/dio.dart';
import 'package:robomate/helpers/app_common.dart';
import 'package:robomate/helpers/app_helper.dart';
import 'package:robomate/network/endpoints.dart';
import 'package:robomate/utils/session_manager.dart';

import '../models/register_user_model.dart';
import '../network/app_exceptions.dart';
import 'base_repo.dart';

class AuthRepository extends BaseRepository {
  Future<Response?> requestDeviceRegistration() async {
    try {
      final requestData = await getDeviceInfo();
      return await dio.post(Endpoints.deviceRegister, data: requestData);
    } on DioException catch (error) {
      if (error.response?.statusCode == 417) {
        return error.response;
      }
    } catch (e) {
      rethrow;
    }
    return null;
  }

  Future<Response> getConfigurations() async {
    try {
      final deviceType = AppHelper.instance.getDevicePlatform();
      return await dio.get(Endpoints.appConfiguration + deviceType);
    } on DioException catch (error) {
      throw AppExceptions.fromDioError(error).errorMessage();
    } catch (error) {
      rethrow;
    }
  }

  Future<Response> onSignInRequest(
      {required String email, required String password}) async {
    try {

      String credentials = "$email:$password";
      Codec<String, String> stringToBase64 = utf8.fuse(base64);
      String encoded = stringToBase64.encode(credentials);
      // AppLogger.debug(tag: "woxa.first.login", message: encoded);
      var stopWatch = Stopwatch();

      stopWatch.start();

      var response = await dio.post(
        Endpoints.authenticate,
        options: Options(
          headers: {
            "Authorization": "Basic $encoded",
          },
        ),
      );
      stopWatch.stop();
    //  var elapsedSeconds = stopWatch.elapsed.inSeconds;
      var elapsedString = stopWatch.elapsed.inMilliseconds;
      AppLogger.log("login response time : ${elapsedString}");
  return response ;
    } on DioException catch (error) {
      throw AppExceptions.fromDioError(error).errorMessage();
    } catch (e) {
      rethrow;
    }
  }

  Future<Response> userAuthByDeviceId({required String deviceCode}) async {
    var url = "${Endpoints.userAuthenticationByDeviceId}$deviceCode";
    try {
      return await dio.post(
        url,
      );
    } on DioException catch (error) {
      throw AppExceptions.fromDioError(error).errorMessage();
    } catch (e) {
      rethrow;
    }
  }

  Future<Response> getUserDetail() async {
    try {
      return await dio.get(Endpoints.getUserDetails);
    } on DioException catch (error) {
      throw AppExceptions.fromDioError(error).errorMessage();
    } catch (e) {
      rethrow;
    }
  }

  Future<Response> getUserBatchDetails() async {
    try {
      return await dio.get(Endpoints.getUserBatchDetails +
          (SessionManager.instance.userModel.userCode ?? ""));
    } on DioException catch (error) {
      throw AppExceptions.fromDioError(error).errorMessage();
    } catch (e) {
      rethrow;
    }
  }

  Future<Response> getUserProductDetails() async {
    try {
      return await dio.get(Endpoints.getUserProductDetails +
          (SessionManager.instance.userModel.userCode ?? ""));
    } on DioException catch (error) {
      throw AppExceptions.fromDioError(error).errorMessage();
    } catch (e) {
      rethrow;
    }
  }

  Future<Response> generateOTP(String? mobileNumber) async {
    var url = "${Endpoints.generateOTP}$mobileNumber";
    try {
      return await dio.post(
        url,
      );
    } on DioException catch (error) {
      throw AppExceptions.fromDioError(error).errorMessage();
    } catch (e) {
      rethrow;
    }
  }

  Future<Response> verifyOTP(String? otpNumber) async {
    var url = "${Endpoints.verifyOTP}$otpNumber";
    try {
      return await dio.post(
        url,
      );
    } on DioException catch (error) {
      throw AppExceptions.fromDioError(error).errorMessage();
    } catch (e) {
      rethrow;
    }
  }

  registerUser(
      {required String? Fname,
      required String? userName,
      required String? password,
      required String? emailId,
      required String? contact1,
      String? promoCode,
      required String? otpNumber}) async {
    try {
      RegisterUserModel registerUserModel = RegisterUserModel(
          firstName: Fname,
          userName: userName,
          emailId: emailId,
          contactNo1: contact1,
          promoCode: promoCode);
      return await dio.post(Endpoints.register,
          data: registerUserModel.toJson(),
          options: Options(
            headers: {
              "otp": otpNumber,
            },
          ));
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

  Future<Response> logoutRequest() async {
    try {
      return await dio.post(Endpoints.logOut);
    } on DioException catch (error) {
      throw AppExceptions.fromDioError(error).errorMessage();
    } catch (e) {
      rethrow;
    }
  }

  Future<Response> changePasswordRequest(String oldPwd, String newPwd) async {
    try {
      String updatedUrl =
          '${Endpoints.changePassword + oldPwd}&newPassword=$newPwd';

      // String requestBody = "";
      Map<String, String> headers = <String, String>{};
      headers["appversion"] = ''; // Utility.getAppVersion(mContext));
      String appId = '';
      headers["AppId"] = appId;
      String deviceCode = '';
      headers["DeviceCode"] = deviceCode;
      String token = '';
      headers["Token"] = token;
      headers['InstitutionId'] = '';

      return await dio.post(updatedUrl);
    } on DioException catch (error) {
      throw AppExceptions.fromDioError(error).errorMessage();
    } catch (e) {
      rethrow;
    }
  }

  Future<Response> uploadProfilePic(String base64) async {
    try {
      String requestBody = getProfilePicJson(
          userCode: SessionManager.instance.userModel.userCode, base64: base64);

      return await dio.post(Endpoints.uploadProfilePic, data: requestBody);
    } on DioException catch (error) {
      throw AppExceptions.fromDioError(error).errorMessage();
    } catch (e) {
      rethrow;
    }
  }

  String getProfilePicJson(
      {required String? userCode, required String? base64}) {
    Map<String, dynamic> obj = {
      'UserCode': userCode,
      'ProfilePic': base64,
    };

    return jsonEncode(obj);
  }
}

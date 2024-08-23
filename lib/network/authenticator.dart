import 'dart:convert';

import 'package:connectivity_plus/connectivity_plus.dart';
import 'package:dio/dio.dart';

import '../helpers/app_helper.dart';
import '../helpers/app_logger.dart';
import '../storage/app_shared_pref.dart';
import 'app_exceptions.dart';
import 'endpoints.dart';

class Authenticator extends Interceptor {
  final AppSharedPref _pref = AppSharedPref.instance;
  bool _isRefreshing = false;
  final Dio _dio = Dio()
    ..options.baseUrl = Endpoints.baseUrl ?? ""
    ..options.headers = {'Content-Type': 'application/json; charset=utf-8'}
    ..options.connectTimeout =
        const Duration(seconds: Endpoints.connectionTimeout)
    ..options.receiveTimeout =
        const Duration(seconds: Endpoints.receiveTimeout);

  @override
  void onRequest(RequestOptions options, RequestInterceptorHandler handler) {
    // Add headers
    options.headers.putIfAbsent('AppCode', () => "LMS");
    options.headers.putIfAbsent('AppId', () => "1");
    options.headers
        .putIfAbsent('appversion', () => AppHelper.instance.getVersionNumber());
    options.headers.putIfAbsent('InstitutionId', () => "0");
    // conditional headers
    if (_pref.token != null) {
      options.headers.putIfAbsent('token', () => _pref.token);
    }
    if (_pref.deviceCode != null) {
      options.headers.putIfAbsent('DeviceCode', () => _pref.deviceCode);
    }
    if (_pref.testAttemptAPICalled == true) {
      options.headers
          .putIfAbsent('IsSolution', () => _pref.isSolution.toString());
    }
    // continue with headers
    handler.next(options);
  }

  @override
  void onResponse(Response response, ResponseInterceptorHandler handler) {
    // Update the response from Response's Headers
    if (response.headers.map.containsKey("Token")) {
      String session =
          "${response.headers.map["Token"]}_${DateTime.now().millisecondsSinceEpoch}";
      _pref.gamificationSession = session;
    }
    // continue the response
    handler.next(response);
  }

  @override
  void onError(DioException err, ErrorInterceptorHandler handler) async {
    AppLogger.debug(tag: "woxa.error.1", message: err);
    // if error is 401 and ErrorCode is 600 -> session expired
    if (err.response != null &&
        err.response?.statusCode == 401 &&
        err.response?.data["ErrorCode"] == "600") {
      // Check if we are already refreshing the token
      AppLogger.debug(tag: "woxa.error.2", message: "here");

      if (!_isRefreshing) {
        _isRefreshing = true;

        try {
          // Refresh the token
          final newToken = await _refreshToken();
          AppLogger.debug(tag: "woxa.error.3", message: newToken);

          // if refresh Token api success -> update Token in Pref
          if (newToken != null) {
            // Update the token in the shared preferences
            _pref.token = newToken;

            // Update the token in the current Dio instance's headers
            err.requestOptions.headers['token'] = newToken;

            // Retry the original request with the new token
            final cloneReq = await _retryRequest(err.requestOptions);
            handler.resolve(cloneReq);

            return; // Stop further error handling
          }
        } catch (e) {
          AppLogger.debug(tag: "woxa.error.4", message: e);
          // Handle token refresh failure (e.g., force logout)
          // todo : do force logout or something here.
        } finally {
          _isRefreshing = false;
        }
      }
    }

    // If we get here, it's not a 401 or the refresh failed, so forward the error
    handler.next(err);
  }

  Future<String?> _refreshToken() async {
    try {
      final username = _pref.userEmail ?? "";
      final password = _pref.userPassword ?? "";
      final deviceId = _pref.deviceCode ?? "";

      AppLogger.debug(
          tag: "woxa.refresh.credential", message: "$username : $password");
      AppLogger.debug(tag: "woxa.refresh.device", message: deviceId);

      // Make the login request to refresh the token
      final response = await _login(
          email: _pref.userEmail ?? "", password: _pref.userPassword ?? "");
      AppLogger.debug(tag: "woxa.refresh.response", message: response);

      if (response.statusCode == 200) {
        return response.headers.map["token"]?.first;
      } else {
        return null;
      }
    } catch (e) {
      AppLogger.debug(tag: "woxa.refresh.catch", message: e);
      rethrow;
      // Handle failure, such as logging out the user
    }
    return null;
  }

  Future<Response<dynamic>> _retryRequest(RequestOptions requestOptions) async {
    final response = await _dio.request(
      requestOptions.path,
      options: Options(
        method: requestOptions.method,
        headers: requestOptions.headers,
      ),
      data: requestOptions.data,
      queryParameters: requestOptions.queryParameters,
    );
    return response;
  }

  // todo : Refresh token has to call authenticate api?
  Future<Response> _login(
      {required String email, required String password}) async {
    try {
      // appversion
      // Authorization
      // AppCode
      // AppId
      // DeviceCode

      String credentials = "$email:$password";
      Codec<String, String> stringToBase64 = utf8.fuse(base64);
      String encoded = stringToBase64.encode(credentials);
      final head = _headers();
      head['Authorization'] = "Basic $encoded";
      AppLogger.debug(tag: "woxa.login.code", message: head.toString());
      final res = await _dio.post(
        Endpoints.authenticate,
        options: Options(headers: head
            // headers: {
            //   "Authorization": "Basic $encoded",
            // },
            ),
      );

      AppLogger.debug(tag: "woxa.login.res", message: res);

      Map<String, List<String>> headers = res.headers.map;
      _pref.token = headers["token"]?.first;
      AppLogger.debug(
          tag: "linn.authenticator.success", message: "${_pref.token}");
      return res;
    } on DioException catch (error) {
      AppLogger.debug(tag: "woxa.login.exception", message: error);
      throw AppExceptions.fromDioError(error).errorMessage();
    } catch (e) {
      AppLogger.debug(tag: "woxa.login.catch", message: e);
      rethrow;
    }
  }

  Map<String, dynamic> _headers() {
    Map<String, dynamic> options = {};
    options.putIfAbsent('AppCode', () => "LMS");
    options.putIfAbsent('AppId', () => "1");
    options.putIfAbsent(
        'appversion', () => AppHelper.instance.getVersionNumber());
    options.putIfAbsent('InstitutionId', () => "0");
    // conditional headers
    // if (_pref.token != null) {
    //   options.putIfAbsent('token', () => _pref.token);
    // }
    if (_pref.deviceCode != null) {
      options.putIfAbsent('DeviceCode', () => _pref.deviceCode);
    }
    if (_pref.testAttemptAPICalled == true) {
      options.putIfAbsent('IsSolution', () => _pref.isSolution.toString());
    }
    AppLogger.debug(tag: "woxa.headers", message: options);
    return options;
  }

  Future<bool> _enabledInternetConnection() async {
    try {
      var connectivityResult = await (Connectivity().checkConnectivity());
      if (connectivityResult == ConnectivityResult.none) {
        return false;
      } else {
        return true;
      }
    } catch (e) {
      return false;
    }
  }
}

/*
Future<Response> _userAuthByDeviceId({required String deviceCode}) async {
    String url = "${Endpoints.userAuthenticationByDeviceId}$deviceCode";
    final head = _headers();
    try {
      AppLogger.debug(tag: "woxa.login.device", message: deviceCode);
      final res = await _dio.post(url, data: head);
      AppLogger.debug(tag: "woxa.login.res", message: res);
      Map<String, List<String>> headers = res.headers.map;
      _pref.token = headers["token"]?.first;
      return res;
    } on DioException catch (error) {
      AppLogger.debug(tag: "woxa.login.exception", message: error);
      throw AppExceptions.fromDioError(error).errorMessage();
    } catch (e) {
      AppLogger.debug(tag: "woxa.login.catch", message: e);
      rethrow;
    }
  }
  Future<Response> _loginAgain({required String deviceCode, required String email, required String password}) async {
    String url = "${Endpoints.userAuthenticationByDeviceId}$deviceCode";

    try {
      String credentials = "$email:$password";
      Codec<String, String> stringToBase64 = utf8.fuse(base64);
      String encoded = stringToBase64.encode(credentials);
      final head = _headers();
      head['Authorization'] =  "Basic $encoded";

      AppLogger.debug(tag: "woxa.login.code", message: encoded);
      final res = await _dio.post(
        url,
        options: Options(
          headers: head
          // headers: {
          //   "Authorization": "Basic $encoded",
          // },
        ),
      );

      AppLogger.debug(tag: "woxa.login.res", message: res);

      Map<String, List<String>> headers = res.headers.map;
      _pref.token = headers["token"]?.first;
      AppLogger.debug(
          tag: "linn.authenticator.success", message: "${_pref.token}");
      return res;
    } on DioException catch (error) {
      AppLogger.debug(tag: "woxa.login.exception", message: error);
      throw AppExceptions.fromDioError(error).errorMessage();
    } catch (e) {
      AppLogger.debug(tag: "woxa.login.catch", message: e);
      rethrow;
    }
  }
*/

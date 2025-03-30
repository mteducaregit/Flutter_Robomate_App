import 'dart:convert';

import 'package:connectivity_plus/connectivity_plus.dart';
import 'package:dio/dio.dart';
import 'package:robomate/storage/app_shared_pref.dart';

import '../helpers/app_helper.dart';
import '../helpers/app_logger.dart';
import 'endpoints.dart';



class AppInterceptors extends Interceptor {
  static final HttpErrorActions actions = HttpErrorActions();
  bool _networkStatus = true;
  bool _isRefreshing = false;
  final List<RequestOptions> _retryQueue = [];
  final Connectivity _connectivity = Connectivity();
  final AppSharedPref _pref = AppSharedPref.instance;

  AppInterceptors() {
    // Listen for network changes and update _networkStatus
    _connectivity.onConnectivityChanged.listen((List<ConnectivityResult> results) {
      _networkStatus = results.contains(ConnectivityResult.mobile) ||
          results.contains(ConnectivityResult.wifi) ||
          results.contains(ConnectivityResult.ethernet);
    });
  }

  Future<bool> isNetworkAvailable() async {
    return _networkStatus;
  }

  @override
  void onRequest(RequestOptions options, RequestInterceptorHandler handler) async {
    // Check for network availability
    if (!await isNetworkAvailable()) {
      actions.onNoInternet?.call();
      return handler.reject(
        DioException(requestOptions: options, message: "No Internet Connection"),
      );
    }

    // Set headers dynamically
    if (_pref.token != null) {
      options.headers['token'] = _pref.token;
    }
    if (_pref.disableAppCode != true) {
      options.headers['AppCode'] = "LMS";
    }
    options.headers['AppId'] = "1";
    options.headers['appversion'] = AppHelper.instance.getVersionNumber();
    options.headers['InstitutionId'] = "0";

    if (_pref.deviceCode != null) {
      options.headers['DeviceCode'] = _pref.deviceCode;
    }
    if (_pref.testAttemptAPICalled == true) {
      options.headers['IsSolution'] = _pref.isSolution.toString();
    }

    handler.next(options); // Pass the modified options to the next interceptor
  }

  @override
  void onResponse(Response response, ResponseInterceptorHandler handler) {
    // Handle token updates from response headers
    if (response.headers.map.containsKey("Token")) {
      String session =
          "${response.headers.map["Token"]}_${DateTime.now().millisecondsSinceEpoch}";
      _pref.gamificationSession = session;
    }

    handler.next(response); // Pass the response to the next handler
  }

  @override
  void onError(DioException err, ErrorInterceptorHandler handler) async {
    // Handle unauthorized errors
    if (err.response?.statusCode == 401 && !_isRefreshing) {
      _isRefreshing = true;

      // Refresh the token
      try {
        final newToken = await _refreshToken();
        if (newToken != null) {
          _pref.token = newToken;

          // Retry queued requests
          for (var request in _retryQueue) {
            request.headers['token'] = newToken;
            Dio().fetch(request);
          }
          _retryQueue.clear();
        }
      } catch (e) {
        actions.onUnAuthorize?.call(err);
      } finally {
        _isRefreshing = false;
      }
    }

    // Retry request or forward error
    if (_retryQueue.isNotEmpty) {
      _retryQueue.add(err.requestOptions);
    } else {
      handler.next(err);
    }
  }
  Future<String?> _refreshToken() async {
    try {
      AppLogger.log( "RefreshToken start");

      final response =
      await _login(email: _pref.userEmail!, password: _pref.userPassword!);
      if (response?.statusCode == 200) {
        AppLogger.log("RefreshToken got response ");
        return response?.headers.map["token"]?.first;
      }
    } catch (e) {
      AppLogger.debug(tag: "RefreshTokenError", message: e);
    }
    return null;
  }
  Future<Response?> _login(
      {required String email, required String password}) async {
    try {
      final encodedCredentials = base64Encode(utf8.encode('$email:$password'));
      final headers = _headersWithToken(_pref.token!);
      headers['Authorization'] = "Basic $encodedCredentials";
      return await Dio().post(
        Endpoints.authenticate,
        options: Options(headers: headers),
      );
    } catch (e) {
      AppLogger.debug(tag: "LoginError", message: e);
      return null;
    }
  }
  Map<String, dynamic> _headersWithToken(String token) {
    final headers = {
      'AppCode': 'LMS',
      'AppId': '1',
      'appversion': AppHelper.instance.getVersionNumber(),
      'InstitutionId': '0',
      'token': token,
    };
    if (_pref.deviceCode != null) headers['DeviceCode'] = _pref.deviceCode!;
    if (_pref.testAttemptAPICalled == true) {
      headers['IsSolution'] = _pref.isSolution.toString();
    }
    return headers;
  }
  /*Future<String?> _refreshToken() async {
    // Logic to refresh the token
    try {
      // Replace this with your token refresh logic
      final response = await Dio().post(
        "https://your-api-endpoint.com/refresh-token",
        data: {
          "refreshToken": _pref.token,
        },
      );
      return response.data["newToken"];
    } catch (e) {
      return null;
    }
  }*/
}

class HttpErrorActions {
  Function(DioException)? onUnAuthorize;
  Function? onNoInternet;
}


import 'dart:async';
import 'dart:convert';

import 'package:dio/dio.dart';

import '../helpers/app_helper.dart';
import '../helpers/app_logger.dart';
import '../storage/app_shared_pref.dart';
import 'endpoints.dart';

class Authenticator extends Interceptor {
  final AppSharedPref _pref = AppSharedPref.instance;
  static final HttpErrorActions actions = HttpErrorActions();
  bool _isRefreshing = false;
  final List<RequestOptions> _retryQueue = [];

  final Dio _dio = Dio()
    ..options = BaseOptions(
      baseUrl: Endpoints.baseUrl ?? "",
      connectTimeout: const Duration(seconds: Endpoints.connectionTimeout),
      receiveTimeout: const Duration(seconds: Endpoints.receiveTimeout),
      headers: {
        'Content-Type': 'application/json; charset=utf-8',
        'Accept-Encoding': 'gzip, deflate, br',
      },
      extra: {
        'keep-alive': true,
        'http2': true,
      },
    );

  /*final Dio _dio = Dio()
    ..options.baseUrl = Endpoints.baseUrl ?? ""
    ..options.headers = {
    'Content-Type': 'application/json; charset=utf-8',
      'Accept-Encoding': 'gzip, deflate, br',
  }
    ..options.connectTimeout =
    const Duration(seconds: Endpoints.connectionTimeout)
    ..options.receiveTimeout =
    const Duration(seconds: Endpoints.receiveTimeout);*/

  final List<Map<String, dynamic>> _requestQueue = [];

  @override
  void onRequest(RequestOptions options, RequestInterceptorHandler handler) {
    _setHeaders(options);
    handler.next(options);
  }

  void _setHeaders(RequestOptions options) {
    options.headers['AppCode'] = "LMS";
    options.headers['AppId'] = "1";
    options.headers['appversion'] = AppHelper.instance.getVersionNumber();
    options.headers['InstitutionId'] = "0";
    if (_pref.token != null) {
      options.headers['token'] = _pref.token;
    }
    if (_pref.deviceCode != null) {
      options.headers['DeviceCode'] = _pref.deviceCode;
    }
    if (_pref.testAttemptAPICalled == true) {
      options.headers['IsSolution'] = _pref.isSolution.toString();
    }
  }

  @override
  void onResponse(Response response, ResponseInterceptorHandler handler) {
    _updateTokenFromResponse(response);
    handler.next(response);
  }

  void _updateTokenFromResponse(Response response) {
    if (response.headers.map.containsKey("Token")) {
      String session =
          "${response.headers.map["Token"]!.first}_${DateTime.now().millisecondsSinceEpoch}";
      _pref.gamificationSession = session;
    }
  }

  @override
  void onError(DioException err, ErrorInterceptorHandler handler) async {
/*    if (_shouldRefreshToken(err)) {
      AppLogger.debug(tag: "woxa.error", message: err);
      if (!_isRefreshing) {
        _isRefreshing = true;
        try {
          final newToken = await _refreshToken();
          if (newToken != null) {
            _pref.token = newToken;
            await _retryQueuedRequests(newToken);
          }
        } catch (e) {
          AppLogger.debug(tag: "TokenRefreshError", message: e);
         */ /* _clearQueueWithFailure(err);*/ /*
        } finally {
          _isRefreshing = false;
        }
      }
      _addToQueue(err, handler);
    } else {
      handler.next(err);
    }*/

    // Handle unauthorized errors
    if (_shouldRefreshToken(err)) {
      _retryQueue.add(err.requestOptions);
      if (!_isRefreshing) {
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
    } else {
      handler.next(err);
    }
  }

  bool _shouldRefreshToken(DioException err) {
    try {
      return err.response?.statusCode == 401 &&
          err.response?.data["ErrorCode"] == "600";
    } catch (e) {
      return false;
    }
  }

  void _addToQueue(DioException err, ErrorInterceptorHandler handler) {
    /*_requestQueue.add({'err': err, 'handler': handler});*/
    if (!_requestQueue.any((request) => request['err'] == err)) {
      _requestQueue.add({'err': err, 'handler': handler});
    } else {
      print("Error already in the queue. Skipping.");
    }
  }

/*  Future<String?> _refreshToken() async {
    try {
      final response =
      await _login(email: _pref.userEmail!, password: _pref.userPassword!);
      if (response?.statusCode == 200) {
        return response?.headers.map["token"]?.first;
      }
    } catch (e) {
      AppLogger.debug(tag: "RefreshTokenError", message: e);
    }
    return null;
  }*/

  Future<String?> _refreshToken() async {
    try {
      AppLogger.log("RefreshToken start");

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

/*
  Future<void> _retryQueuedRequests(String token) async {
    final headers = _headersWithToken(token);
    for (var request in List.from(_requestQueue)) {
      final RequestOptions requestOptions = request['err'].requestOptions;
      requestOptions.headers.addAll(headers);
      try {
        final response = await _dio.fetch(requestOptions);
        request['handler'].resolve(response);
      } catch (e) {
        request['handler'].reject(e as DioException);
      }
    }
    _requestQueue.clear();
  }*/
  Future<void> _retryQueuedRequests(String token) async {
    final headers = _headersWithToken(token);
    await Future.wait(_requestQueue.map((request) async {
      final requestOptions = request['err'].requestOptions;
      requestOptions.headers.addAll(headers);
      try {
        final response = await _dio.fetch(requestOptions);
        request['handler'].resolve(response);
      } catch (e) {
        if (e is DioException) {
          request['handler'].reject(e);
        }
      }
    }));
    _requestQueue.clear();
  }

  void _clearQueueWithFailure(DioException error) {
    for (var request in _requestQueue) {
      request['handler'].reject(error);
    }
    _requestQueue.clear();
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

  Future<Response?> _login(
      {required String email, required String password}) async {
    try {
      final encodedCredentials = base64Encode(utf8.encode('$email:$password'));
      final headers = _headersWithToken(_pref.token!);
      headers['Authorization'] = "Basic $encodedCredentials";
      return await _dio.post(
        Endpoints.authenticate,
        options: Options(headers: headers),
      );
    } catch (e) {
      AppLogger.debug(tag: "LoginError", message: e);
      return null;
    }
  }
}

class HttpErrorActions {
  Function(DioException)? onUnAuthorize;
  Function? onNoInternet;
}

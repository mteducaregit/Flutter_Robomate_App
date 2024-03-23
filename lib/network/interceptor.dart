import 'dart:convert';
import 'dart:typed_data';

import 'package:dio/dio.dart';
import 'package:connectivity_plus/connectivity_plus.dart';
import 'package:robomate/helpers/app_common.dart';
import 'package:robomate/storage/app_shared_pref.dart';

import '../helpers/app_helper.dart';
import '../utils/encryption_manager.dart';

class AppInterceptors extends Interceptor {
  static final HttpErrorActions actions = HttpErrorActions();
  bool _networkStatus = true;
  final AppSharedPref _pref = AppSharedPref.instance;

  Future<bool> showNoNetworkMessage() async {
    if (!_networkStatus) return true;

    try {
      var connectivityResult = await (Connectivity().checkConnectivity());
      if (connectivityResult == ConnectivityResult.none) {
        _networkStatus = false;
        // handle no internet here
        actions.onNoInternet?.call();
        Future.delayed(const Duration(seconds: 5))
            .then((value) => _networkStatus = true);
      } else {
        _networkStatus = true;
      }
    } catch (e) {
      AppLogger.log(e.toString());
    }

    return false;
  }

  bool needToken(RequestOptions options) {
    return !options.path.endsWith("/login");
  }

  @override
  void onRequest(RequestOptions options, RequestInterceptorHandler handler) {
    AppLogger.log('Request Interceptor: ${options.uri}');
    // getting token
    if (_pref.token != null) {
      options.headers.putIfAbsent('token', () => _pref.token);
    }
    //
    options.headers.putIfAbsent('AppCode', () => "LMS");
    options.headers.putIfAbsent('AppId', () => "1");
    options.headers
        .putIfAbsent('appversion', () => AppHelper.instance.getVersionNumber());
    options.headers.putIfAbsent('InstitutionId', () => "0");

    if (_pref.deviceCode != null) {
      options.headers.putIfAbsent('DeviceCode', () => _pref.deviceCode);
    }
    handler.next(
        options); // Pass the modified options to the next interceptor or the request
  }

  @override
  void onResponse(Response response, ResponseInterceptorHandler handler) {
    // This method is called when a response is received
    // You can modify the response here
    AppLogger.log('Response Interceptor: ${response.statusCode}');
    handler.next(
        response); // Pass the response to the next interceptor or the application code
  }

  @override
  void onError(DioException err, ErrorInterceptorHandler handler) {
    // This method is called when an error occurs
    AppLogger.log('Error Interceptor: ${err.message}');
    AppLogger.log('Error Interceptor: ${err.response}');
    // handle unauthorized user or expired token.
    if (err.response != null &&
        err.response?.statusCode == 401 &&
        err.response?.data["code"] == 600) {
      AppLogger.log("onUnAuthorize: ${err.response?.realUri}");
      actions.onUnAuthorize?.call(err);
    } else {
      handler.next(err);
    }
  }
}

class HttpErrorActions {
  Function(DioException)? onUnAuthorize;
  Function? onNoInternet;
}

import 'package:connectivity_plus/connectivity_plus.dart';
import 'package:dio/dio.dart';
import 'package:robomate/storage/app_shared_pref.dart';

import '../helpers/app_helper.dart';


// Authenticator ( Retrofit )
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
    } catch (e) {}

    return false;
  }

  bool needToken(RequestOptions options) {
    return !options.path.endsWith("/login");
  }

  @override
  void onRequest(RequestOptions options, RequestInterceptorHandler handler) {

    // adding some params to our request
    // getting token
    if (_pref.token != null) {
      options.headers.putIfAbsent('token', () => _pref.token);
    }
    //
    if (_pref.disableAppCode !=true) {
      options.headers.putIfAbsent('AppCode', () => "LMS");
    }
    options.headers.putIfAbsent('AppId', () => "1");
    options.headers
        .putIfAbsent('appversion', () => AppHelper.instance.getVersionNumber());
    options.headers.putIfAbsent('InstitutionId', () => "0");

    if (_pref.deviceCode != null) {
      options.headers.putIfAbsent('DeviceCode', () => _pref.deviceCode);
    }
    if (_pref.testAttemptAPICalled == true) {
      options.headers
          .putIfAbsent('IsSolution', () => _pref.isSolution.toString());
    }
    handler.next(
        options); // Pass the modified options to the next interceptor or the request
  }

  @override
  void onResponse(Response response, ResponseInterceptorHandler handler) {
    // This method is called when a response is received
    // You can modify the response here
    //
    if (response.headers.map.containsKey("Token")) {
      String session =
          "${response.headers.map["Token"]}_${DateTime.now().millisecondsSinceEpoch}";
      _pref.gamificationSession = session;
    }
    handler.next(
        response); // Pass the response to the next interceptor or the application code
  }

  @override
  void onError(DioException err, ErrorInterceptorHandler handler) {
    // This method is called when an error occurs
    // handle unauthorized user or expired token.
    // this is the problem
    if (err.response != null &&
        err.response?.statusCode == 401 && // unauthorized 401 or 403 standard code error for authorization
        err.response?.data["code"] == 600) { // business logic code
      actions.onUnAuthorize?.call(err);
      // todo :
      // update token, call api to refresh token
      // authentication api again ( with pref. username and password - > Token from this and we will update Token in pref.
      // then, we will continue request again.
    } else {
      handler.next(err);
    }
  }
}

class HttpErrorActions {
  Function(DioException)? onUnAuthorize;
  Function? onNoInternet;
}

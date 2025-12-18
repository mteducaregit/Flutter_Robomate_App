import 'dart:developer';
import 'dart:io';
import 'package:advertising_id/advertising_id.dart';
import 'package:device_info_plus/device_info_plus.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:package_info_plus/package_info_plus.dart';

class AppHelper {
  static late AndroidDeviceInfo _androidInfo;
  static late IosDeviceInfo _iosInfo;
  static late LinuxDeviceInfo _linuxDeviceInfo;
  static late MacOsDeviceInfo _macOsDeviceInfo;
  static late WindowsDeviceInfo _windowsDeviceInfo;
  static late WebBrowserInfo _webBrowserInfo;
  static late PackageInfo packageInfo;

  static final AppHelper instance = AppHelper();

  initSetup() async {
    if (Platform.isAndroid) {
      _androidInfo = await DeviceInfoPlugin().androidInfo;
    } else if (Platform.isIOS) {
      _iosInfo = await DeviceInfoPlugin().iosInfo;
    } else if (Platform.isLinux) {
      _linuxDeviceInfo = await DeviceInfoPlugin().linuxInfo;
    } else if (Platform.isMacOS) {
      _macOsDeviceInfo = await DeviceInfoPlugin().macOsInfo;
    } else if (Platform.isWindows) {
      _windowsDeviceInfo = await DeviceInfoPlugin().windowsInfo;
    } else if (kIsWeb) {
      _webBrowserInfo = await DeviceInfoPlugin().webBrowserInfo;
    }
    packageInfo = await PackageInfo.fromPlatform();
  }

  Future<bool> checkInternetStatus(BuildContext context) async {
    try {
      final result = await InternetAddress.lookup('google.com');
      if (result.isNotEmpty && result[0].rawAddress.isNotEmpty) {
        return true;
      }
      return false;
    } on SocketException catch (_) {
      return false;
    }
  }

  String getDevicePlatform() {
    if (Platform.isAndroid) {
      return 'Android';
    } else if (Platform.isIOS) {
      return 'iOS';
    } else if (Platform.isLinux) {
      return 'Linux';
    } else if (Platform.isMacOS) {
      return 'Mac';
    } else if (Platform.isWindows) {
      return 'Windows';
    } else if (kIsWeb) {
      return 'Web';
    }
    return '';
  }

  String getDeviceModel() {
    if (Platform.isAndroid) {
      final String manufacturer = _androidInfo.manufacturer;
      final String model = _androidInfo.model;
      return '$manufacturer $model';
    } else if (Platform.isIOS) {
      return _iosInfo.utsname.machine;
    } else if (Platform.isLinux) {
      return _linuxDeviceInfo.name;
    } else if (Platform.isMacOS) {
      return _macOsDeviceInfo.model;
    } else if (Platform.isWindows) {
      return _windowsDeviceInfo.productName;
    } else if (kIsWeb) {
      return _webBrowserInfo.browserName.name;
    }
    return '';
  }

  String getVersionNumber() {
    return packageInfo.version;
  }

  String getBuildNumber() {
    return packageInfo.buildNumber;
  }

  String? getDeviceId()  {
    String? deviceId;

    try {
      if (Platform.isAndroid) {
        deviceId = _androidInfo.id; // Android ID
      } else if (Platform.isIOS) {
        deviceId = _iosInfo.identifierForVendor;
      } else if (Platform.isLinux) {
        return _linuxDeviceInfo.id;
      } else if (Platform.isMacOS) {
        return _macOsDeviceInfo.systemGUID;
      } else if (Platform.isWindows) {
        return _windowsDeviceInfo.deviceId;
      } else if (kIsWeb) {
        return _webBrowserInfo.appName;
      }
    } catch (e) {
      log('Error getting device ID: $e');
    }

    return deviceId;
  }

  Future<String> getAdvertisingId() async {
    String? advertisingId;
    try {
      advertisingId = await AdvertisingId.id(true);
    } catch (e) {
      advertisingId = "";
    }
    return advertisingId ?? "";
  }

  String getDeviceOSVersion()  {
    try {
      if (Platform.isAndroid) {
        return _androidInfo.version.release;
      } else if (Platform.isIOS) {
        return _iosInfo.systemVersion;
      } else if (Platform.isLinux) {
        return _linuxDeviceInfo.id;
      } else if (Platform.isMacOS) {
        return _macOsDeviceInfo.osRelease;
      } else if (Platform.isWindows) {
        return _windowsDeviceInfo.majorVersion.toString();
      } else if (kIsWeb) {
        return _webBrowserInfo.appVersion ?? "";
      }
    } catch (e) {
      log('Error getting device ID: $e');
    }
    return "";
  }

  bool isTablet(BuildContext context) {
    if (Platform.isIOS) {
      return _iosInfo.model.toLowerCase() == "ipad";
    } else {
      // The equivalent of the "smallestWidth" qualifier on Android.
      var shortestSide = MediaQuery.of(context).size.shortestSide;
      // Determine if we should use mobile layout or not, 600 here is
      // a common breakpoint for a typical 7-inch tablet.
      return shortestSide > 600;
    }
  }
}

extension EmailValidator on String {
  bool isValidEmail() {
    return RegExp(
            r'^(([^<>()[\]\\.,;:\s@\"]+(\.[^<>()[\]\\.,;:\s@\"]+)*)|(\".+\"))@((\[[0-9]{1,3}\.[0-9]{1,3}\.[0-9]{1,3}\.[0-9]{1,3}\])|(([a-zA-Z\-0-9]+\.)+[a-zA-Z]{2,}))$')
        .hasMatch(this);
  }
}

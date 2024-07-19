import 'dart:developer';
import 'package:dio/dio.dart';
import 'package:flutter/foundation.dart';
import 'package:robomate/helpers/app_helper.dart';
import 'package:robomate/network/interceptor.dart';
import 'package:robomate/storage/app_shared_pref.dart';
import '../network/endpoints.dart';

abstract class BaseRepository {
  late Dio _dio;

  AppSharedPref pref = AppSharedPref.instance;


  bool   isEmpty(String? str) {
    return str == null || str.isEmpty;
  }

  Dio get dio {
    return _dio;
  }

  BaseRepository() {
    _dio = initDio();
    pref.initSetup();
  }

  Dio initDio() {
    return Dio()
      ..options.baseUrl = Endpoints.baseUrl ?? ""
      ..options.headers = {'Content-Type': 'application/json; charset=utf-8'}
      ..options.connectTimeout = const Duration(seconds: Endpoints.connectionTimeout)
      ..options.receiveTimeout = const Duration(seconds: Endpoints.receiveTimeout)
      ..interceptors.addAll([
        AppInterceptors(),
        LogInterceptor(
            responseBody: kDebugMode,
            responseHeader: false,
            requestBody: kDebugMode,
            logPrint: (s) => log(s.toString(), name: "DIO")),
      ]);
  }

  Future<Map<String, dynamic>> getDeviceInfo() async {
    // final advId = await AppHelper.instance.getAdvertisingId();
    return {
      "DeviceMacId": AppHelper.instance.getDeviceId(),
      "DeviceOS": AppHelper.instance.getDeviceOSVersion(),
      "DevicePlatform": AppHelper.instance.getDeviceModel(),
      "DeviceModel": AppHelper.instance.getDeviceModel(),
      "device_type": AppHelper.instance.getDevicePlatform(),
      "AppVersion": AppHelper.instance.getVersionNumber(),
      "AdvRegID": '', //TODO add adv id
      "DeviceSerialNo": "unknown",
      "DeviceWifiMac": "",
      "GCMRegistrationId": "" //TODO add firebase token
    };
  }
}

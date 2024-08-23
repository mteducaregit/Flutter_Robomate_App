import 'dart:developer';
import 'package:dio/dio.dart';
import 'package:flutter/foundation.dart';
import 'package:robomate/helpers/app_helper.dart';
import 'package:robomate/network/interceptor.dart';
import 'package:robomate/storage/app_shared_pref.dart';
import '../network/authenticator.dart';
import '../network/endpoints.dart';

abstract class BaseRepository {
  late Dio _dio;
  late Dio _mkDio;

  AppSharedPref pref = AppSharedPref.instance;

  Dio get dio {
    return _dio;
  }

  Dio get mkDio {
    return _mkDio;
  }

  BaseRepository() {
    _dio = initDio();
    _mkDio = initMKDio();
    pref.initSetup();
  }

  Dio initDio() {
    return Dio()
      ..options.baseUrl = Endpoints.baseUrl ?? ""
      ..options.headers = {'Content-Type': 'application/json; charset=utf-8'}
      ..options.connectTimeout = const Duration(seconds: Endpoints.connectionTimeout)
      ..options.receiveTimeout = const Duration(seconds: Endpoints.receiveTimeout)
      ..interceptors.addAll([
        Authenticator(),
        // AppInterceptors(),
        LogInterceptor(
            responseBody: kDebugMode,
            responseHeader: false,
            requestBody: kDebugMode,
            logPrint: (s) => log(s.toString(), name: "DIO")),
      ]);
  }


  Dio initMKDio() {
    return Dio()
      ..options.baseUrl =Endpoints.mkioBaseUrl
      ..options.headers = {'Content-Type': 'application/json; charset=utf-8'}
      ..options.connectTimeout = const Duration(seconds: Endpoints.connectionTimeout)
      ..options.receiveTimeout = const Duration(seconds: Endpoints.receiveTimeout)
      ..interceptors.addAll([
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

import 'package:robomate/models/app_config_model.dart';
import 'package:robomate/models/user_model.dart';
import 'package:robomate/utils/session_manager.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:sprintf/sprintf.dart';
import 'dart:convert';

import '../models/product_model.dart';

class AppSharedPref {
  final String _loggedIn = "LoggedIn";
  final String _deviCode = "deviCode";
  final String _token = "token";
  final String _config = "config";
  final String _userModel = "userModel";
  final String _selectedProduct = "selectedProduct";
  final String _userEmail = "userEmail";
  final String _userPassword = "userPassword";
  final String _selectedCourseName = "selectedCourseName";
  final String _selectedCourseCode = "selectedCourseCode";
  static SharedPreferences? _preferences;

  final String _freeCourseListData = "freeCourseListData";
  final String _userTestCount = "%1\$s_%2\$s_key_user_test_count";
  final String _userVideoViewCount = "%1\$s_%2\$s_key_user_video_view_count";
  final String _productStartDate = "productStartDate";
  final String _productEndDate = "productEndDate";
  final String _courseValidityFilter = "courseValidityFilter";
  final String _productSubscriptionType = "productSubscriptionType";
  final String _isUATProduct = "isUATProduct";
  final String _subscribeButtonText = "subscribeButtonText";
  final String _selectedSubjectName = "selectedSubjectName";
  final String _keyUnlockContentUserProduct = "%1\$s_%2\$s_unlock_content";
  final String _keyConfigSubjectivePaperUploadShow =
      "%1\$s_%2\$s_pref_config_subjective_paper_upload_show";

  AppSharedPref._privateConstructor();

  static final AppSharedPref _instance = AppSharedPref._privateConstructor();

  static AppSharedPref get instance => _instance;

  initSetup() async {
    _preferences = await SharedPreferences.getInstance();
  }

  clear() {
    _preferences?.remove(_selectedProduct);
    _preferences?.remove(_userModel);
    _preferences?.remove(_selectedCourseName);
    _preferences?.remove(_selectedCourseCode);
  }

  void _saveToDisk<T>(String key, T content) {
    if (content is String) {
      _preferences?.setString(key, content);
    }
    if (content is bool) {
      _preferences?.setBool(key, content);
    }
    if (content is int) {
      _preferences?.setInt(key, content);
    }
    if (content is double) {
      _preferences?.setDouble(key, content);
    }
    if (content is List<String>) {
      _preferences?.setStringList(key, content);
    }
  }

  dynamic _getFromDisk(String key) {
    var value = _preferences!.get(key);
    // appPrint('(TRACE) AppSharedPref:_getFromDisk. key: $key value: $value');
    return value;
  }

  ///
  set isLoggedIn(bool value) {
    _saveToDisk(_loggedIn, value);
  }

  bool get isLoggedIn {
    var data = _getFromDisk(_loggedIn);
    if (data != null) {
      return data;
    }
    return false;
  }

  ///
  set userEmail(String? code) {
    _saveToDisk(_userEmail, code);
  }

  String? get userEmail {
    var data = _getFromDisk(_userEmail);
    if (data != null) {
      return data;
    }
    return null;
  }

  ///
  set userPassword(String? code) {
    _saveToDisk(_userPassword, code);
  }

  String? get userPassword {
    var data = _getFromDisk(_userPassword);
    if (data != null) {
      return data;
    }
    return null;
  }

  ///
  set deviceCode(String? code) {
    _saveToDisk(_deviCode, code);
  }

  String? get deviceCode {
    var data = _getFromDisk(_deviCode);
    if (data != null) {
      return data;
    }
    return null;
  }

  ///
  set token(String? token) {
    _saveToDisk(_token, token);
  }

  String? get token {
    var data = _getFromDisk(_token);
    if (data != null) {
      return data;
    }
    return null;
  }

  ///
  set appConfiguration(AppConfigurationResponse? response) {
    if (response != null) {
      Map<String, dynamic> data = response.toJson();
      String encodedMap = json.encode(data);
      _saveToDisk(_config, encodedMap);
    }
  }

  AppConfigurationResponse? get appConfiguration {
    var data = _getFromDisk(_config);
    if (data != null) {
      Map<String, dynamic> decodedMap = json.decode(data);
      AppConfigurationResponse configurationResponse =
          AppConfigurationResponse.fromJson(decodedMap);
      return configurationResponse;
    }
    return null;
  }

  ///
  set userModel(UserModel? response) {
    if (response != null) {
      Map<String, dynamic> data = response.toJson();
      String encodedMap = json.encode(data);
      _saveToDisk(_userModel, encodedMap);
    }
  }

  UserModel? get userModel {
    var data = _getFromDisk(_userModel);
    if (data != null) {
      Map<String, dynamic> decodedMap = json.decode(data);
      UserModel userModel = UserModel.fromJson(decodedMap);
      return userModel;
    }
    return null;
  }

  set selectedProduct(ProductModel? response) {
    if (response != null) {
      Map<String, dynamic> data = response.toJson();
      String encodedMap = json.encode(data);
      _saveToDisk(_selectedProduct, encodedMap);
    }
  }

  ProductModel? get selectedProduct {
    var data = _getFromDisk(_selectedProduct);
    if (data != null) {
      Map<String, dynamic> decodedMap = json.decode(data);
      ProductModel selectedProduct = ProductModel.fromJson(decodedMap);
      return selectedProduct;
    }
    return null;
  }

  ///
  set selectedCourseCode(String? token) {
    _saveToDisk(_selectedCourseCode, token);
  }

  String? get selectedCourseCode {
    var data = _getFromDisk(_selectedCourseCode);
    if (data != null) {
      return data;
    }
    return null;
  }

  ///
  set selectedCourseName(String? token) {
    _saveToDisk(_selectedCourseName, token);
  }

  String? get selectedCourseName {
    var data = _getFromDisk(_selectedCourseName);
    if (data != null) {
      return data;
    }
    return null;
  }

  set freeCourseListData(String? data) {
    _saveToDisk(_freeCourseListData, data);
  }

  String? get freeCourseListData {
    var data = _getFromDisk(_freeCourseListData);
    if (data != null) {
      return data;
    }
    return null;
  }

  set userTestCount(int? data) {
    var courseCode = SessionManager.instance.selectedProduct.courseCode;
    var productCode = SessionManager.instance.selectedProduct.productCode;
    _saveToDisk(sprintf(_userTestCount, [courseCode, productCode]), data);
  }

  int? get userTestCount {
    var courseCode = SessionManager.instance.selectedProduct.courseCode;
    var productCode = SessionManager.instance.selectedProduct.productCode;

    var data = _getFromDisk(sprintf(_userTestCount, [courseCode, productCode]));
    if (data != null) {
      return data;
    }
    return null;
  }

  set userVideoViewCount(int? data) {
    var courseCode = SessionManager.instance.selectedProduct.courseCode;
    var productCode = SessionManager.instance.selectedProduct.productCode;
    _saveToDisk(sprintf(_userVideoViewCount, [courseCode, productCode]), data);
  }

  int? get userVideoViewCount {
    var courseCode = SessionManager.instance.selectedProduct.courseCode;
    var productCode = SessionManager.instance.selectedProduct.productCode;
    var data =
        _getFromDisk(sprintf(_userVideoViewCount, [courseCode, productCode]));
    if (data != null) {
      return data;
    }
    return null;
  }

  set productStartDate(String? data) {
    _saveToDisk(_productStartDate, data);
  }

  String? get productStartDate {
    var data = _getFromDisk(_productStartDate);
    if (data != null) {
      return data;
    }
    return null;
  }

  set productEndDate(String? data) {
    _saveToDisk(_productEndDate, data);
  }

  String? get productEndDate {
    var data = _getFromDisk(_productEndDate);
    if (data != null) {
      return data;
    }
    return null;
  }

  set courseValidityFilter(String? data) {
    _saveToDisk(_courseValidityFilter, data);
  }

  String? get courseValidityFilter {
    var data = _getFromDisk(_courseValidityFilter);
    if (data != null) {
      return data;
    }
    return null;
  }

  set productSubscriptionType(int? data) {
    _saveToDisk(_productSubscriptionType, data);
  }

  int? get productSubscriptionType {
    var data = _getFromDisk(_productSubscriptionType);
    if (data != null) {
      return data;
    }
    return null;
  }

  set isUATProduct(bool? data) {
    _saveToDisk(_isUATProduct, data);
  }

  bool? get isUATProduct {
    var data = _getFromDisk(_isUATProduct);
    if (data != null) {
      return data;
    }
    return null;
  }

  set subscribeButtonText(String? data) {
    _saveToDisk(_subscribeButtonText, data);
  }

  String? get subscribeButtonText {
    var data = _getFromDisk(_subscribeButtonText);
    if (data != null) {
      return data;
    }
    return null;
  }

  set keyUnlockContentUserProduct(bool? data) {
    _saveToDisk(_keyUnlockContentUserProduct, data);
  }

  bool? get keyUnlockContentUserProduct {
    var data = _getFromDisk(_keyUnlockContentUserProduct);
    if (data != null) {
      return data;
    }
    return null;
  }

  set keyConfigSubjectivePaperUploadShow(String? data) {
    var courseCode = SessionManager.instance.selectedProduct.courseCode;
    var productCode = SessionManager.instance.selectedProduct.productCode;
    _saveToDisk(
        sprintf(_keyConfigSubjectivePaperUploadShow, [courseCode, productCode]),
        data);
  }

  String? get keyConfigSubjectivePaperUploadShow {
    var courseCode = SessionManager.instance.selectedProduct.courseCode;
    var productCode = SessionManager.instance.selectedProduct.productCode;
    var datas = _getFromDisk(
      sprintf(_keyConfigSubjectivePaperUploadShow, [courseCode, productCode]),
    );
    if (datas != null) {
      return datas;
    }
    return null;
  }
}

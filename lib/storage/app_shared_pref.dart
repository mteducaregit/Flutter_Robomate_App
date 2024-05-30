import 'dart:convert';

import 'package:robomate/models/app_config_model.dart';
import 'package:robomate/models/user_model.dart';
import 'package:robomate/utils/session_manager.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:sprintf/sprintf.dart';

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
  final String _testType = "testType";
  final String _isStoreEnabled = "%1\$s_%2\$s_pref_user_isstore_enabled";
  final String _isGroupEnabled = "%1\$s_%2\$s_pref_user_isgroup_enabled";
  final String _lectureScheduleType =
      "%1\$s_%2\$s_pref_config_lecture_schedule_type";
  final String _marketingAnalyticsEnabled =
      "%1\$s_%2\$s_pref_marketing_analytics_enabled";
  final String _marketingAnalyticsAppsflyerEnabled =
      "%1\$s_%2\$s_pref_marketing_analytics_appsflyer_enabled";
  final String _isShareShow = "%1\$s_%2\$s_pref_config_is_share_show";
  final String _isVideoSlowLoadingShow =
      "%1\$s_%2\$s_pref_config_is_videoslowloading_show";
  final String _isTestNative = "%1\$s_%2\$s_pref_dynamic_test_native";
  final String _isDynamicTestEnabled =
      "%1\$s_%2\$s_pref_config_dynamic_test_show";
  final String _isBooksEnabled = "%1\$s_%2\$s_pref_config_book_show";
  final String _isPerformanceEnabled =
      "%1\$s_%2\$s_pref_config_performance_show";

  final String _isSubjectivePaperUploadEnabled =
      "%1\$s_%2\$s_pref_config_subjective_paper_upload_show";

  final String _isMessageEnabled = "%1\$s_%2\$s_pref_is_message_enabled";
  final String _isDownloadContentStructure =
      "%1\$s_%2\$s_pref_is_download_contentstructure";
  final String _isDownloadTest = "%1\$s_%2\$s_pref_is_download_test";
  final String _isDownloadLecture = "%1\$s_%2\$s_pref_is_download_lecture";
  final String _isDownloadTestActivation =
      "%1\$s_%2\$s_pref_is_download_test_activation";
  final String _isTestomaniaEnabled = "%1\$s_%2\$s_pref_is_testomania_enabled";
  final String _isReferalShow =
      "%1\$s_%2\$s_pref_is_referral_show_product_wise";
  final String _isQrScannerShow = "%1\$s_%2\$s_pref_is_qr_scanner_show";
  final String _dynamicTestTileLastDownload =
      "%1\$s_%2\$s_dynamic_test_tile_last_download";

  final String _dynamicSelectFromDate = "dynamicSelectFromDate";
  final String _dynamicSelectToDate = "dynamicSelectToDate";
  final String _lastChapterActivationDate = "lastChapterActivationDate";

  final String _sdcardLocation = "SDCardLocation";

  // klt
  final String KEY_SELECTED_MODULE_CODE = "pref_key_selected_module_code";
  final String KEY_CONTENT_STRUCTURE_LAST_DOWNLOAD_DATE =
      "pref_key_content_date";
  final String KEY_TEST_LAST_DOWNLOAD_DATE = "pref_key_test_date";
  final String KEY_LECTURE_SCHEDULE_LAST_DOWNLOAD_DATE =
      "pref_key_lecture_date";
  final String KEY_TEST_ACTIVATION_LAST_DOWNLOAD_DATE =
      "pref_key_activation_date";
  final String KEY_LAST_CHAPTER_ACTIVATION_DATE =
      "pref_last_chapter_activation_date";
  final String KEY_IS_MESSAGE_LAST_DOWNLOAD_DATE = "pref_message_last_downloaddate";

  final  String KEY_BANNER_LAST_DOWNLOAD_DATE = "pref_key_banner_last_download_date";


  final String KEY_CONTENT_STRUCTURE_DOWNLOAD_DIFF =
      "pref_key_content_structure_download_diff";
  final String KEY_TEST_DOWNLOAD_DIFF = "pref_key_test_download_diff";
  final String KEY_LECTURE_SCHEDULE_DOWNLOAD_DIFF =
      "pref_key_lecture_schedule_download_diff";
  final String KEY_TEST_ACTIVATION_DOWNLOAD_DIFF =
      "pref_key_test_activation_download_diff";
  final String KEY_CHAPTER_ACTIVATION_DOWNLOAD_DIFF =
      "pref_key_chapter_activation_download_diff";
  final String KEY_MESSAGE_DOWNLOAD_DIFF = "pref_key_message_download_diff";
  final String KEY_BANNER_DOWNLOAD_DIFF = "%pref_key_lecture_upload_diff";


  final String KEY_TEST_SOLUTION_VIEWED = "pref_key_test_soln_viewed";
  final  String KEY_PRODUCT_CONTENT_CODE_FOR_RATING_SERVICE = "pref_product_content_code_for_rating";

  final String KEY_PRODUCT_MATHJAX_DELIMETER = "pref_product_delimeter";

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
    var data = _getFromDisk(
      sprintf(_keyConfigSubjectivePaperUploadShow, [courseCode, productCode]),
    );
    if (data != null) {
      return data;
    }
    return null;
  }

  set testType(String? data) {
    _saveToDisk(_testType, data);
  }

  String? get testType {
    var data = _getFromDisk(_testType);
    if (data != null) {
      return data;
    }
    return null;
  }

  set isStoreEnabled(bool? data) {
    var courseCode = SessionManager.instance.selectedProduct.courseCode;
    var productCode = SessionManager.instance.selectedProduct.productCode;
    _saveToDisk(sprintf(_isStoreEnabled, [courseCode, productCode]), data);
  }

  bool? get isStoreEnabled {
    var courseCode = SessionManager.instance.selectedProduct.courseCode;
    var productCode = SessionManager.instance.selectedProduct.productCode;
    var data = _getFromDisk(
      sprintf(_isStoreEnabled, [courseCode, productCode]),
    );
    if (data != null) {
      return data;
    }
    return null;
  }

  set isGroupEnabled(bool? data) {
    var courseCode = SessionManager.instance.selectedProduct.courseCode;
    var productCode = SessionManager.instance.selectedProduct.productCode;
    _saveToDisk(sprintf(_isGroupEnabled, [courseCode, productCode]), data);
  }

  bool? get isGroupEnabled {
    var courseCode = SessionManager.instance.selectedProduct.courseCode;
    var productCode = SessionManager.instance.selectedProduct.productCode;
    var data = _getFromDisk(
      sprintf(_isGroupEnabled, [courseCode, productCode]),
    );
    if (data != null) {
      return data;
    }
    return null;
  }

  set lectureScheduleType(bool? data) {
    var courseCode = SessionManager.instance.selectedProduct.courseCode;
    var productCode = SessionManager.instance.selectedProduct.productCode;
    _saveToDisk(sprintf(_lectureScheduleType, [courseCode, productCode]), data);
  }

  bool? get lectureScheduleType {
    var courseCode = SessionManager.instance.selectedProduct.courseCode;
    var productCode = SessionManager.instance.selectedProduct.productCode;
    var data = _getFromDisk(
      sprintf(_lectureScheduleType, [courseCode, productCode]),
    );
    if (data != null) {
      return data;
    }
    return null;
  }

  set marketingAnalyticsEnabled(bool? data) {
    var courseCode = SessionManager.instance.selectedProduct.courseCode;
    var productCode = SessionManager.instance.selectedProduct.productCode;
    _saveToDisk(
        sprintf(_marketingAnalyticsEnabled, [courseCode, productCode]), data);
  }

  bool? get marketingAnalyticsEnabled {
    var courseCode = SessionManager.instance.selectedProduct.courseCode;
    var productCode = SessionManager.instance.selectedProduct.productCode;
    var data = _getFromDisk(
      sprintf(_marketingAnalyticsEnabled, [courseCode, productCode]),
    );
    if (data != null) {
      return data;
    }
    return null;
  }

  set marketingAnalyticsAppsflyerEnabled(bool? data) {
    var courseCode = SessionManager.instance.selectedProduct.courseCode;
    var productCode = SessionManager.instance.selectedProduct.productCode;
    _saveToDisk(
        sprintf(_marketingAnalyticsAppsflyerEnabled, [courseCode, productCode]),
        data);
  }

  bool? get marketingAnalyticsAppsflyerEnabled {
    var courseCode = SessionManager.instance.selectedProduct.courseCode;
    var productCode = SessionManager.instance.selectedProduct.productCode;
    var data = _getFromDisk(
      sprintf(_marketingAnalyticsAppsflyerEnabled, [courseCode, productCode]),
    );
    if (data != null) {
      return data;
    }
    return null;
  }

  set isShareShow(bool? data) {
    var courseCode = SessionManager.instance.selectedProduct.courseCode;
    var productCode = SessionManager.instance.selectedProduct.productCode;
    _saveToDisk(sprintf(_isShareShow, [courseCode, productCode]), data);
  }

  bool? get isShareShow {
    var courseCode = SessionManager.instance.selectedProduct.courseCode;
    var productCode = SessionManager.instance.selectedProduct.productCode;
    var data = _getFromDisk(
      sprintf(_isShareShow, [courseCode, productCode]),
    );
    if (data != null) {
      return data;
    }
    return null;
  }

  set isVideoSlowLoadingShow(bool? data) {
    var courseCode = SessionManager.instance.selectedProduct.courseCode;
    var productCode = SessionManager.instance.selectedProduct.productCode;
    _saveToDisk(
        sprintf(_isVideoSlowLoadingShow, [courseCode, productCode]), data);
  }

  bool? get isVideoSlowLoadingShow {
    var courseCode = SessionManager.instance.selectedProduct.courseCode;
    var productCode = SessionManager.instance.selectedProduct.productCode;
    var data = _getFromDisk(
      sprintf(_isVideoSlowLoadingShow, [courseCode, productCode]),
    );
    if (data != null) {
      return data;
    }
    return null;
  }

  set isTestNative(bool? data) {
    var courseCode = SessionManager.instance.selectedProduct.courseCode;
    var productCode = SessionManager.instance.selectedProduct.productCode;
    _saveToDisk(sprintf(_isTestNative, [courseCode, productCode]), data);
  }

  bool? get isTestNative {
    var courseCode = SessionManager.instance.selectedProduct.courseCode;
    var productCode = SessionManager.instance.selectedProduct.productCode;
    var data = _getFromDisk(
      sprintf(_isTestNative, [courseCode, productCode]),
    );
    if (data != null) {
      return data;
    }
    return null;
  }

  set isDynamicTestEnabled(bool? data) {
    var courseCode = SessionManager.instance.selectedProduct.courseCode;
    var productCode = SessionManager.instance.selectedProduct.productCode;
    _saveToDisk(
        sprintf(_isDynamicTestEnabled, [courseCode, productCode]), data);
  }

  bool? get isDynamicTestEnabled {
    var courseCode = SessionManager.instance.selectedProduct.courseCode;
    var productCode = SessionManager.instance.selectedProduct.productCode;
    var data = _getFromDisk(
      sprintf(_isDynamicTestEnabled, [courseCode, productCode]),
    );
    if (data != null) {
      return data;
    }
    return null;
  }

  set isBooksEnabled(bool? data) {
    var courseCode = SessionManager.instance.selectedProduct.courseCode;
    var productCode = SessionManager.instance.selectedProduct.productCode;
    _saveToDisk(sprintf(_isBooksEnabled, [courseCode, productCode]), data);
  }

  bool? get isBooksEnabled {
    var courseCode = SessionManager.instance.selectedProduct.courseCode;
    var productCode = SessionManager.instance.selectedProduct.productCode;
    var data = _getFromDisk(
      sprintf(_isBooksEnabled, [courseCode, productCode]),
    );
    if (data != null) {
      return data;
    }
    return null;
  }

  set isPerformanceEnabled(bool? data) {
    var courseCode = SessionManager.instance.selectedProduct.courseCode;
    var productCode = SessionManager.instance.selectedProduct.productCode;
    _saveToDisk(
        sprintf(_isPerformanceEnabled, [courseCode, productCode]), data);
  }

  bool? get isPerformanceEnabled {
    var courseCode = SessionManager.instance.selectedProduct.courseCode;
    var productCode = SessionManager.instance.selectedProduct.productCode;
    var data = _getFromDisk(
      sprintf(_isPerformanceEnabled, [courseCode, productCode]),
    );
    if (data != null) {
      return data;
    }
    return null;
  }

  set isSubjectivePaperUploadEnabled(bool? data) {
    var courseCode = SessionManager.instance.selectedProduct.courseCode;
    var productCode = SessionManager.instance.selectedProduct.productCode;
    _saveToDisk(
        sprintf(_isSubjectivePaperUploadEnabled, [courseCode, productCode]),
        data);
  }

  bool? get isSubjectivePaperUploadEnabled {
    var courseCode = SessionManager.instance.selectedProduct.courseCode;
    var productCode = SessionManager.instance.selectedProduct.productCode;
    var data = _getFromDisk(
      sprintf(_isSubjectivePaperUploadEnabled, [courseCode, productCode]),
    );
    if (data != null) {
      return data;
    }
    return null;
  }

  set isMessageEnabled(bool? data) {
    var courseCode = SessionManager.instance.selectedProduct.courseCode;
    var productCode = SessionManager.instance.selectedProduct.productCode;
    _saveToDisk(sprintf(_isMessageEnabled, [courseCode, productCode]), data);
  }

  bool? get isMessageEnabled {
    var courseCode = SessionManager.instance.selectedProduct.courseCode;
    var productCode = SessionManager.instance.selectedProduct.productCode;
    var data = _getFromDisk(
      sprintf(_isMessageEnabled, [courseCode, productCode]),
    );
    if (data != null) {
      return data;
    }
    return null;
  }

  set isDownloadContentStructure(bool? data) {
    var courseCode = SessionManager.instance.selectedProduct.courseCode;
    var productCode = SessionManager.instance.selectedProduct.productCode;
    _saveToDisk(
        sprintf(_isDownloadContentStructure, [courseCode, productCode]), data);
  }

  bool? get isDownloadContentStructure {
    var courseCode = SessionManager.instance.selectedProduct.courseCode;
    var productCode = SessionManager.instance.selectedProduct.productCode;
    var data = _getFromDisk(
      sprintf(_isDownloadContentStructure, [courseCode, productCode]),
    );
    if (data != null) {
      return data;
    }
    return null;
  }

  set isDownloadTest(bool? data) {
    var courseCode = SessionManager.instance.selectedProduct.courseCode;
    var productCode = SessionManager.instance.selectedProduct.productCode;
    _saveToDisk(sprintf(_isDownloadTest, [courseCode, productCode]), data);
  }

  bool? get isDownloadTest {
    var courseCode = SessionManager.instance.selectedProduct.courseCode;
    var productCode = SessionManager.instance.selectedProduct.productCode;
    var data = _getFromDisk(
      sprintf(_isDownloadTest, [courseCode, productCode]),
    );
    if (data != null) {
      return data;
    }
    return null;
  }

  set isDownloadLecture(bool? data) {
    var courseCode = SessionManager.instance.selectedProduct.courseCode;
    var productCode = SessionManager.instance.selectedProduct.productCode;
    _saveToDisk(sprintf(_isDownloadLecture, [courseCode, productCode]), data);
  }

  bool? get isDownloadLecture {
    var courseCode = SessionManager.instance.selectedProduct.courseCode;
    var productCode = SessionManager.instance.selectedProduct.productCode;
    var data = _getFromDisk(
      sprintf(_isDownloadLecture, [courseCode, productCode]),
    );
    if (data != null) {
      return data;
    }
    return null;
  }

  set isDownloadTestActivation(bool? data) {
    var courseCode = SessionManager.instance.selectedProduct.courseCode;
    var productCode = SessionManager.instance.selectedProduct.productCode;
    _saveToDisk(
        sprintf(_isDownloadTestActivation, [courseCode, productCode]), data);
  }

  bool? get isDownloadTestActivation {
    var courseCode = SessionManager.instance.selectedProduct.courseCode;
    var productCode = SessionManager.instance.selectedProduct.productCode;
    var data = _getFromDisk(
      sprintf(_isDownloadTestActivation, [courseCode, productCode]),
    );
    if (data != null) {
      return data;
    }
    return null;
  }

  set isTestomaniaEnabled(bool? data) {
    var courseCode = SessionManager.instance.selectedProduct.courseCode;
    var productCode = SessionManager.instance.selectedProduct.productCode;
    _saveToDisk(sprintf(_isTestomaniaEnabled, [courseCode, productCode]), data);
  }

  bool? get isTestomaniaEnabled {
    var courseCode = SessionManager.instance.selectedProduct.courseCode;
    var productCode = SessionManager.instance.selectedProduct.productCode;
    var data = _getFromDisk(
      sprintf(_isTestomaniaEnabled, [courseCode, productCode]),
    );
    if (data != null) {
      return data;
    }
    return null;
  }

  set isReferalShow(bool? data) {
    var courseCode = SessionManager.instance.selectedProduct.courseCode;
    var productCode = SessionManager.instance.selectedProduct.productCode;
    _saveToDisk(sprintf(_isReferalShow, [courseCode, productCode]), data);
  }

  bool? get isReferalShow {
    var courseCode = SessionManager.instance.selectedProduct.courseCode;
    var productCode = SessionManager.instance.selectedProduct.productCode;
    var data = _getFromDisk(
      sprintf(_isReferalShow, [courseCode, productCode]),
    );
    if (data != null) {
      return data;
    }
    return null;
  }

  set isQrScannerShow(bool? data) {
    var courseCode = SessionManager.instance.selectedProduct.courseCode;
    var productCode = SessionManager.instance.selectedProduct.productCode;
    _saveToDisk(sprintf(_isQrScannerShow, [courseCode, productCode]), data);
  }

  bool? get isQrScannerShow {
    var courseCode = SessionManager.instance.selectedProduct.courseCode;
    var productCode = SessionManager.instance.selectedProduct.productCode;
    var data = _getFromDisk(
      sprintf(_isQrScannerShow, [courseCode, productCode]),
    );
    if (data != null) {
      return data;
    }
    return null;
  }

  set dynamicTestTileLastDownload(String? data) {
    var courseCode = SessionManager.instance.selectedProduct.courseCode;
    var productCode = SessionManager.instance.selectedProduct.productCode;
    _saveToDisk(
        sprintf(_dynamicTestTileLastDownload, [courseCode, productCode]), data);
  }

  String? get dynamicTestTileLastDownload {
    var courseCode = SessionManager.instance.selectedProduct.courseCode;
    var productCode = SessionManager.instance.selectedProduct.productCode;
    var data = _getFromDisk(
      sprintf(_dynamicTestTileLastDownload, [courseCode, productCode]),
    );
    if (data != null) {
      return data;
    }
    return null;
  }

  set dynamicSelectFromDate(String? data) {
    _saveToDisk(_dynamicSelectFromDate, data);
  }

  String? get dynamicSelectFromDate {
    var data = _getFromDisk(_dynamicSelectFromDate);
    if (data != null) {
      return data;
    }
    return null;
  }

  set dynamicSelectToDate(String? data) {
    _saveToDisk(_dynamicSelectToDate, data);
  }

  String? get dynamicSelectToDate {
    var data = _getFromDisk(_dynamicSelectToDate);
    if (data != null) {
      return data;
    }
    return null;
  }

  set lastChapterActivationDate(String? data) {
    _saveToDisk(_lastChapterActivationDate, data);
  }

  String? get lastChapterActivationDate {
    var data = _getFromDisk(_lastChapterActivationDate);
    if (data != null) {
      return data;
    }
    return null;
  }

  set sdcardLocation(String? data) {
    _saveToDisk(_sdcardLocation, data);
  }

  String? get sdcardLocation {
    var data = _getFromDisk(_sdcardLocation);
    if (data != null) {
      return data;
    }
    return null;
  }

  // klt
  void setStringToPref({required String key, required String value}) {
    _saveToDisk(key, value);
  }
  void setBooleanToPref({required String key, required bool value}) {
    _saveToDisk(key, value);
  }

  void setDateToPref({required String key, required String value}) {
    _saveToDisk(key, value);
  }
  void setDateDiffToPref({required String key, required int value}) {
    _saveToDisk(key, value);
  }

  String? getStringFromPref({required String key}) {
    var data = _getFromDisk(key);
    if (data != null) {
      return data;
    }
    return null;
  }
}

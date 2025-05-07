import 'package:mtcomman/models/app_config_model.dart';
import 'package:mtcomman/models/user_model.dart';
import 'package:robomate/utils/session_manager.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:sprintf/sprintf.dart';
import 'dart:convert';

import 'package:mtcomman/models/course_model.dart';
import 'package:mtcomman/models/product_model.dart';

class AppSharedPref {
  final String _loggedIn = "LoggedIn";
  final String _deviCode = "deviCode";
  final String _token = "token";
  final String _config = "config";
  final String _userModel = "userModel";
  final String _selectedProduct = "selectedProduct";
  final String _selectedCourseCategory = "selectedCourseCategory";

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
  final String _isFirstDynamicTestTileLastDownload =
      "%1\$s_%2\$s_is_first_dynamic_test_tile_last_download";

  final String _dynamicSelectFromDate = "dynamicSelectFromDate";
  final String _dynamicSelectToDate = "dynamicSelectToDate";
  final String _lastChapterActivationDate = "lastChapterActivationDate";

  final String _sdcardLocation = "SDCardLocation";

  final String _calenderSelectedDate = "calenderSelectedDate";

  final String _lectureBatchCode = "LectureBatchCode";

  final String _contentStructureDownloadDiff = "contentStructureDownloadDiff";
  final String _testDownloadDiff = "testDownloadDiff";
  final String _lectureDownloadDiff = "lectureDownloadDiff";

  // download Diff preference
  final String _testActivationDownloadDiff = "testActivationDownloadDiff";
  final String _chapterActivationDownloadDiff = "chapterActivationDownloadDiff";
  final String _testScoreUploadDiff = "testScoreUploadDownloadDiff";
  final String _activityUploadDiff = "activityUploadDiff";
  final String _lectureUploadDiff = "lectureUploadDiff";

  final String _contentStructureLastDownloadDate =
      "contentStructureLastDownloadDate";

  final String _contentRestoreLastDownloadDate =
      "contentRestoreLastDownloadDate";

  final String _testLastDownloadDate = "testLastDownloadDate";
  final String _testLastDownloadTempDate = "testLastDownloadTempDate";

  final String _lectureLastDownloadDate = "lectureLastDownloadDate";
  final String _testActivationLastDownloadDate =
      "testActivationLastDownloadDate";
  final String _chapterActivationLastDownloadDate =
      "chapterActivationLastDownloadDate";

  final String _studentActivityEOMRestoreLastDownloadDate =
      "studentActivityEOMRestoreLastDownloadDate";
  final String _studentActivityEOLRestoreLastDownloadDate =
      "studentActivityEOLRestoreLastDownloadDate";
  final String _studentActivityEOCRestoreLastDownloadDate =
      "studentActivityEOCRestoreLastDownloadDate";
  final String _studentActivityAttendanceRestoreLastDownloadDate =
      "studentActivityAttendanceRestoreLastDownloadDate";
  final String _studentActivityVNoteRestoreLastDownloadDate =
      "studentActivityVNoteRestoreLastDownloadDate";
  final String _dbVersion = "dbVersion";

  final String _isPerformanceRestoreAfterQRCode =
      "isPerformanceRestoreAfterQRCode";

  final String _selectedFromDate = "selectedFromDate";
  final String _toDateToday = "toDateToday";

  final String _userLectureBatchCode = "userLectureBatchCode";

  final String _gamificationSession = "gamificationSession";
  final String _gamificationEventSeq = "gamificationEventSeq";
  final String _isSolution = "isSolution";
  final String _testAttemptAPICalled = "testAttemptAPICalled";
  final String _disableAppCode = "disableAppCode";

  final String _sdCartLocationSet = "sdCartLocationSet";
  final String _productDBCopySuccessFull =
      "%1\$s_%2\$s_productDBCopySuccessFull";
  final String _isFirstOpen = "isFirstOpen";

  final String _isProductSubScripted = "%1\$s_%2\$s_productExpire";

  final String _isGenerateNewRandomSequence = "%1\$s_isGenerateNewRandomSequence";

  final String KEY_BANNER_LAST_DOWNLOAD_DATE =
      "pref_key_banner_last_download_date";

  // klt
  final String KEY_SELECTED_MODULE_CODE = "pref_key_selected_module_code";
  final String KEY_CONTENT_STRUCTURE_LAST_DOWNLOAD_DATE =
      "contentStructureLastDownloadDate";
  final String KEY_TEST_LAST_DOWNLOAD_DATE = "testLastDownloadDate";
  final String KEY_LECTURE_SCHEDULE_LAST_DOWNLOAD_DATE =
      "lectureLastDownloadDate";
  final String KEY_TEST_ACTIVATION_LAST_DOWNLOAD_DATE =
      "testActivationLastDownloadDate";
  final String KEY_LAST_CHAPTER_ACTIVATION_DATE =
      "chapterActivationLastDownloadDate";
  final String KEY_IS_MESSAGE_LAST_DOWNLOAD_DATE =
      "pref_message_last_downloaddate";

  final String KEY_CONTENT_STRUCTURE_DOWNLOAD_DIFF =
      "contentStructureDownloadDiff";
  final String KEY_TEST_DOWNLOAD_DIFF = "testDownloadDiff";
  final String KEY_LECTURE_SCHEDULE_DOWNLOAD_DIFF = "lectureDownloadDiff";
  final String KEY_TEST_ACTIVATION_DOWNLOAD_DIFF =
      "_testActivationDownloadDiff";
  final String KEY_CHAPTER_ACTIVATION_DOWNLOAD_DIFF =
      "chapterActivationDownloadDiff";
  final String KEY_MESSAGE_DOWNLOAD_DIFF = "pref_key_message_download_diff";
  final String KEY_BANNER_DOWNLOAD_DIFF = "%pref_key_lecture_upload_diff";

  final String KEY_TEST_SOLUTION_VIEWED = "pref_key_test_soln_viewed";
  final String KEY_PRODUCT_CONTENT_CODE_FOR_RATING_SERVICE =
      "pref_product_content_code_for_rating";

  final String KEY_PRODUCT_MATHJAX_DELIMETER = "pref_product_delimeter";

  final String _pinCodeListData = "pinCodeListData";

  final String _userBudgetCount = "%1\$s_%2\$s_user_budget_count";
  final String _appStoreCardId = "appStoreCardId";
  final String _appStoreCardCountForProduct = "%1\$s_appStoreCardCountForProduct";
  final String _appStoreUserDetails ="appStoreUserDetails";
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
    _preferences?.remove(_freeCourseListData);
    _preferences?.remove(_pinCodeListData);
    _preferences?.remove(_productDBCopySuccessFull);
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

  set pinCodeListData(String? data) {
    _saveToDisk(_pinCodeListData, data);
  }

  String? get pinCodeListData {
    var data = _getFromDisk(_pinCodeListData);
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

  set isFirstDynamicTestTileLastDownload(bool? data) {
    var courseCode = SessionManager.instance.selectedProduct.courseCode;
    var productCode = SessionManager.instance.selectedProduct.productCode;
    _saveToDisk(
        sprintf(_isFirstDynamicTestTileLastDownload, [courseCode, productCode]), data);
  }

  bool get isFirstDynamicTestTileLastDownload {
    var courseCode = SessionManager.instance.selectedProduct.courseCode;
    var productCode = SessionManager.instance.selectedProduct.productCode;
    var data = _getFromDisk(
      sprintf(_isFirstDynamicTestTileLastDownload, [courseCode, productCode]),
    );
    if (data != null) {
      return data;
    }
    return false;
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

  set calenderSelectedDate(String? data) {
    _saveToDisk(_calenderSelectedDate, data);
  }

  String? get calenderSelectedDate {
    var data = _getFromDisk(_calenderSelectedDate);
    if (data != null) {
      return data;
    }
    return null;
  }

  set lectureBatchCode(String? data) {
    _saveToDisk(_lectureBatchCode, data);
  }

  String? get lectureBatchCode {
    var data = _getFromDisk(_lectureBatchCode);
    if (data != null) {
      return data;
    }
    return null;
  }

  // download Diff preference
  set contentStructureDownloadDiff(int? data) {
    _saveToDisk(_contentStructureDownloadDiff, data);
  }

  int? get contentStructureDownloadDiff {
    var data = _getFromDisk(_contentStructureDownloadDiff);
    if (data != null) {
      return data;
    }
    return null;
  }

  set testDownloadDiff(int? data) {
    _saveToDisk(_testDownloadDiff, data);
  }

  int? get testDownloadDiff {
    var data = _getFromDisk(_testDownloadDiff);
    if (data != null) {
      return data;
    }
    return null;
  }

  set lectureDownloadDiff(int? data) {
    _saveToDisk(_lectureDownloadDiff, data);
  }

  int? get lectureDownloadDiff {
    var data = _getFromDisk(_lectureDownloadDiff);
    if (data != null) {
      return data;
    }
    return null;
  }

  set testActivationDownloadDiff(int? data) {
    _saveToDisk(_testActivationDownloadDiff, data);
  }

  int? get testActivationDownloadDiff {
    var data = _getFromDisk(_testActivationDownloadDiff);
    if (data != null) {
      return data;
    }
    return null;
  }

  set chapterActivationDownloadDiff(int? data) {
    _saveToDisk(_chapterActivationDownloadDiff, data);
  }

  int? get chapterActivationDownloadDiff {
    var data = _getFromDisk(_chapterActivationDownloadDiff);
    if (data != null) {
      return data;
    }
    return null;
  }

  set testScoreUploadDiff(int? data) {
    _saveToDisk(_testScoreUploadDiff, data);
  }

  int? get testScoreUploadDiff {
    var data = _getFromDisk(_testScoreUploadDiff);
    if (data != null) {
      return data;
    }
    return null;
  }

  set activityUploadDiff(int? data) {
    _saveToDisk(_activityUploadDiff, data);
  }

  int? get activityUploadDiff {
    var data = _getFromDisk(_activityUploadDiff);
    if (data != null) {
      return data;
    }
    return null;
  }

  set lectureUploadDiff(int? data) {
    _saveToDisk(_lectureUploadDiff, data);
  }

  int? get lectureUploadDiff {
    var data = _getFromDisk(_lectureUploadDiff);
    if (data != null) {
      return data;
    }
    return null;
  }

  // Last Download Date
  set contentStructureLastDownloadDate(String? data) {
    _saveToDisk(_contentStructureLastDownloadDate, data);
  }

  String? get contentStructureLastDownloadDate {
    var data = _getFromDisk(_contentStructureLastDownloadDate);
    if (data != null) {
      return data;
    }
    return null;
  }

  set contentRestoreLastDownloadDate(String? data) {
    _saveToDisk(_contentRestoreLastDownloadDate, data);
  }

  String? get contentRestoreLastDownloadDate {
    var data = _getFromDisk(_contentRestoreLastDownloadDate);
    if (data != null) {
      return data;
    }
    return null;
  }

  set testLastDownloadDate(String? data) {
    _saveToDisk(_testLastDownloadDate, data);
  }

  String? get testLastDownloadDate {
    var data = _getFromDisk(_testLastDownloadDate);
    if (data != null) {
      return data;
    }
    return null;
  }

  set testLastDownloadTempDate(String? data) {
    _saveToDisk(_testLastDownloadTempDate, data);
  }

  String? get testLastDownloadTempDate {
    var data = _getFromDisk(_testLastDownloadTempDate);
    if (data != null) {
      return data;
    }
    return null;
  }

  set lectureLastDownloadDate(String? data) {
    _saveToDisk(_lectureLastDownloadDate, data);
  }

  String? get lectureLastDownloadDate {
    var data = _getFromDisk(_lectureLastDownloadDate);
    if (data != null) {
      return data;
    }
    return null;
  }

  set testActivationLastDownloadDate(String? data) {
    _saveToDisk(_testActivationLastDownloadDate, data);
  }

  String? get testActivationLastDownloadDate {
    var data = _getFromDisk(_testActivationLastDownloadDate);
    if (data != null) {
      return data;
    }
    return null;
  }

  set chapterActivationLastDownloadDate(String? data) {
    _saveToDisk(_chapterActivationLastDownloadDate, data);
  }

  String? get chapterActivationLastDownloadDate {
    var data = _getFromDisk(_chapterActivationLastDownloadDate);
    if (data != null) {
      return data;
    }
    return null;
  }

  set studentActivityEOMRestoreLastDownloadDate(String? data) {
    _saveToDisk(_studentActivityEOMRestoreLastDownloadDate, data);
  }

  String? get studentActivityEOMRestoreLastDownloadDate {
    var data = _getFromDisk(_studentActivityEOMRestoreLastDownloadDate);
    if (data != null) {
      return data;
    }
    return null;
  }

  set studentActivityEOLRestoreLastDownloadDate(String? data) {
    _saveToDisk(_studentActivityEOLRestoreLastDownloadDate, data);
  }

  String? get studentActivityEOLRestoreLastDownloadDate {
    var data = _getFromDisk(_studentActivityEOLRestoreLastDownloadDate);
    if (data != null) {
      return data;
    }
    return null;
  }

  set studentActivityEOCRestoreLastDownloadDate(String? data) {
    _saveToDisk(_studentActivityEOCRestoreLastDownloadDate, data);
  }

  String? get studentActivityEOCRestoreLastDownloadDate {
    var data = _getFromDisk(_studentActivityEOCRestoreLastDownloadDate);
    if (data != null) {
      return data;
    }
    return null;
  }

  set studentActivityAttendanceRestoreLastDownloadDate(String? data) {
    _saveToDisk(_studentActivityAttendanceRestoreLastDownloadDate, data);
  }

  String? get studentActivityAttendanceRestoreLastDownloadDate {
    var data = _getFromDisk(_studentActivityAttendanceRestoreLastDownloadDate);
    if (data != null) {
      return data;
    }
    return null;
  }

  set studentActivityVNoteRestoreLastDownloadDate(String? data) {
    _saveToDisk(_studentActivityVNoteRestoreLastDownloadDate, data);
  }

  String? get studentActivityVNoteRestoreLastDownloadDate {
    var data = _getFromDisk(_studentActivityVNoteRestoreLastDownloadDate);
    if (data != null) {
      return data;
    }
    return null;
  }

  set dbVersion(String? data) {
    _saveToDisk(_dbVersion, data);
  }

  String? get dbVersion {
    var data = _getFromDisk(_dbVersion);
    if (data != null) {
      return data;
    }
    return "1.0";
  }

  set isPerformanceRestoreAfterQRCode(bool? data) {
    _saveToDisk(_isPerformanceRestoreAfterQRCode, data);
  }

  bool? get isPerformanceRestoreAfterQRCode {
    var data = _getFromDisk(_isPerformanceRestoreAfterQRCode);
    if (data != null) {
      return data;
    }
    return null;
  }

  set selectedFromDate(String? data) {
    _saveToDisk(_selectedFromDate, data);
  }

  String? get selectedFromDate {
    var data = _getFromDisk(_selectedFromDate);
    if (data != null) {
      return data;
    }
    return "";
  }

  set toDateToday(String? data) {
    _saveToDisk(_toDateToday, data);
  }

  String? get toDateToday {
    var data = _getFromDisk(_toDateToday);
    if (data != null) {
      return data;
    }
    return "";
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

  set userLectureBatchCode(String? data) {
    _saveToDisk(_userLectureBatchCode, data);
  }

  String? get userLectureBatchCode {
    var data = _getFromDisk(_userLectureBatchCode);
    if (data != null) {
      return data;
    }
    return "";
  }

  set gamificationSession(String? data) {
    _saveToDisk(_gamificationSession, data);
  }

  String? get gamificationSession {
    var data = _getFromDisk(_gamificationSession);
    if (data != null) {
      return data;
    }
    return "";
  }

  set gamificationEventSeq(int? data) {
    _saveToDisk(_gamificationEventSeq, data);
  }

  int? get gamificationEventSeq {
    var data = _getFromDisk(_gamificationEventSeq);
    if (data != null) {
      return data;
    }
    return 0;
  }

  set isSolution(int? data) {
    _saveToDisk(_isSolution, data);
  }

  int? get isSolution {
    var data = _getFromDisk(_isSolution);
    if (data != null) {
      return data;
    }
    return 0;
  }

  set testAttemptAPICalled(bool? data) {
    _saveToDisk(_testAttemptAPICalled, data);
  }

  bool? get testAttemptAPICalled {
    var data = _getFromDisk(_testAttemptAPICalled);
    if (data != null) {
      return data;
    }
    return false;
  }

  set disableAppCode(bool? data) {
    _saveToDisk(_disableAppCode, data);
  }

  bool? get disableAppCode {
    var data = _getFromDisk(_disableAppCode);
    if (data != null) {
      return data;
    }
    return false;
  }
  set sdCartLocation(bool? data) {
    _saveToDisk(_sdCartLocationSet, data);
  }

  bool get sdCartLocation {
    var data = _getFromDisk(_sdCartLocationSet);
    if (data != null) {
      return data;
    }
    return false;
  }

  set productDBCopySuccessFull(bool? data) {
    var courseCode = SessionManager.instance.selectedProduct.courseCode;
    var productCode = SessionManager.instance.selectedProduct.productCode;
    _saveToDisk(
        sprintf(_productDBCopySuccessFull, [courseCode, productCode]), data);
  }

  bool get productDBCopySuccessFull {
    var courseCode = SessionManager.instance.selectedProduct.courseCode;
    var productCode = SessionManager.instance.selectedProduct.productCode;

    var data = _getFromDisk(
        sprintf(_productDBCopySuccessFull, [courseCode, productCode]));
    if (data != null) {
      return data;
    }
    return false;
  }

  set isFirstOpen(bool? data) {
    _saveToDisk(_isFirstOpen, data);
  }

  bool get isFirstOpen {
    var data = _getFromDisk(_isFirstOpen);
    if (data != null) {
      return data;
    }
    return false;
  }

  set isProductSubScripted(bool? data) {
    var courseCode = SessionManager.instance.selectedProduct.courseCode;
    var productCode = SessionManager.instance.selectedProduct.productCode;
    _saveToDisk(
        sprintf(_isProductSubScripted, [courseCode, productCode]), data);
  }

  bool? get isProductSubScripted {
    var courseCode = SessionManager.instance.selectedProduct.courseCode;
    var productCode = SessionManager.instance.selectedProduct.productCode;
    var data = _getFromDisk(
      sprintf(_isProductSubScripted, [courseCode, productCode]),
    );
    if (data != null) {
      return data;
    }
    return null;
  }

   void setIsGenerateNewRandomSequence(String onlineStudentAssignmentId,bool data) {

    _saveToDisk(
        sprintf(_isGenerateNewRandomSequence, [onlineStudentAssignmentId]), data);
  }

  bool? getIsGenerateNewRandomSequence(String onlineStudentAssignmentId) {

    var data = _getFromDisk(
      sprintf(_isGenerateNewRandomSequence, [onlineStudentAssignmentId]),
    );
    if (data != null) {
      return data;
    }
    return null;
  }

  set selectedCourseCategory(CourseCategory? response) {
    if (response != null) {
      Map<String, dynamic> data = response.toJson();
      String encodedMap = json.encode(data);
      _saveToDisk(_selectedCourseCategory, encodedMap);
    }
  }

  CourseCategory? get selectedCourseCategory {
    var data = _getFromDisk(_selectedCourseCategory);
    if (data != null) {
      Map<String, dynamic> decodedMap = json.decode(data);
      CourseCategory selectedProduct = CourseCategory.fromJson(decodedMap);
      return selectedProduct;
    }
    return null;
  }

  void setUserBudgetCount(int? data ,String? budgetProductCode ) {
    var userCode=SessionManager.instance.userModel.userCode;
    _saveToDisk(sprintf(_userBudgetCount, [userCode, budgetProductCode]), data);
  }

  int getUserBudgetCount(String? budgetProductCode) {
    var userCode=SessionManager.instance.userModel.userCode;

    var data = _getFromDisk(
      sprintf(_userBudgetCount, [userCode,budgetProductCode]),
    );
    if (data != null) {
      return data;
    }
    return 0;

  }

  set appStoreCardId(String? data) {
    _saveToDisk(_appStoreCardId, data);
  }

  String? get appStoreCardId {
    var data = _getFromDisk(_appStoreCardId);
    if (data != null) {
      return data;
    }
    return null;
  }

  void setAppStoreCardCountForProduct(int? data, String? productCode) {
    _saveToDisk(sprintf(_appStoreCardCountForProduct,[productCode]) , data);
  }

  int? getAppStoreCardCountForProduct( String? productCode) {
    var data = _getFromDisk(sprintf(_appStoreCardCountForProduct,[productCode]));
    if (data != null) {
      return data;
    }
    return 0;
  }
  set appStoreUserDetails(String? response) {
    if (response != null) {
      _saveToDisk(_appStoreUserDetails, response);
    }
  }

  String? get appStoreUserDetails {
    var data = _getFromDisk(_appStoreUserDetails);
    if (data != null) {
     return  data;
    }
    return null;
  }
}

import 'dart:developer';
import 'package:robomate/models/app_config_model.dart';
import 'package:robomate/models/chapter_module_model.dart';
import 'package:robomate/models/course_model.dart';
import 'package:robomate/models/product_model.dart';
import 'package:robomate/models/subject_list_model.dart';
import 'package:robomate/models/user_batch_model.dart';
import 'package:robomate/models/user_model.dart';
import 'package:robomate/storage/app_shared_pref.dart';

import '../helpers/db_helper/db_helper.dart';

class SessionManager {
  static final SessionManager instance = SessionManager();
  late AppSharedPref _prefs;
  AppConfigurationModel? appConfigurationModel;
  late UserModel userModel;
  List<UserBatchModel> listBatchModel = [];
  List<ProductModel> listProductModel = [];
  late ProductModel selectedProduct;
  List<CourseCategory> listCourseCategory = [];

  List<SubjectListModel> listSubject = [];
  SubjectListModel? selectedSubject;
  ChapterModuleModel? selectedChapterModule;
  String chapterCode = "";

  Future init() async {
    try {
      _prefs = AppSharedPref.instance;
      await _prefs.initSetup();
      if (_prefs.userModel != null) {
        userModel = _prefs.userModel!;
        listBatchModel = await DBHelper.getUserBatchDetails(userModel.userCode);
      }
      if (_prefs.selectedProduct != null) {
        selectedProduct = _prefs.selectedProduct ?? ProductModel();
      }
      final appConfiguration = _prefs.appConfiguration;
      if (appConfiguration != null) {
        appConfigurationModel =
            appConfiguration.config ?? AppConfigurationModel();
      }
    } catch (e) {
      log(e.toString());
    }
  }

  Future<bool> clear() async {
    return false;
  }
}

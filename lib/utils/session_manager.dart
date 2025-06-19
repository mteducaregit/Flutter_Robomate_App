import 'dart:developer';
import 'package:appstore/appstore/feature/board/boardName_model.dart';
import 'package:appstore/appstore/feature/payment_gateway_screen/token_model.dart';
import 'package:mtcomman/models/app_config_model.dart';
import 'package:mtcomman/models/chapter_module_model.dart';
import 'package:mtcomman/models/course_model.dart';
import 'package:mtcomman/models/product_model.dart';
import 'package:mtcomman/models/subject_list_model.dart';
import 'package:mtcomman/models/user_batch_model.dart';
import 'package:mtcomman/models/user_model.dart';

import 'package:mtcomman/models/boarddetails_model.dart';

import '../helpers/db_helper/db_helper.dart';
import '../storage/app_shared_pref.dart';

class SessionManager {
  static final SessionManager instance = SessionManager();
  late AppSharedPref _prefs;
  AppConfigurationModel? appConfigurationModel;
  UserModel userModel = UserModel();
  List<UserBatchModel> listBatchModel = [];
  List<ProductModel> listProductModel = [];
  ProductModel selectedProduct = ProductModel();
  List<CourseCategory> listCourseCategory = [];

  List<SubjectListModel> listSubject = [];
  SubjectListModel? selectedSubject;
  int selectedSubjectIndex = 0;

  ChapterModuleModel? selectedChapterModule;
  String chapterCode = "";
  List<BoardDetailsModel> boardDetailsList = [];
  BoardDetailsModel? selectedBoardDetail;

  List<BoardNameModel> boardName = [];
  BoardNameModel? selectedBoardName;

  String? orderToken;

  List<TokenModel> token = [];
  TokenModel? tokenData;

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
      } else {
        _prefs.selectedProduct = null;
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

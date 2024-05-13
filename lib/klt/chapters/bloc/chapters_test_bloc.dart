import 'dart:io';

import 'package:connectivity_plus/connectivity_plus.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:path_provider/path_provider.dart';
import 'package:robomate/helpers/app_common.dart';
import 'package:robomate/klt/answer/model/answer_upload_model.dart';
import 'package:robomate/klt/chapters/model/test_type.dart';
import 'package:robomate/klt/welcome/model/welcome_model.dart';
import 'package:robomate/models/app_config_model.dart';
import 'package:robomate/storage/app_shared_pref.dart';
import 'package:sprintf/sprintf.dart';
import 'package:sqflite/sqflite.dart';

import '../../../helpers/db_helper/course_db_helper.dart';
import '../../../models/product_content_details_model.dart';
import '../../../models/product_model.dart';
import '../../../models/subjective_answer_sheet_model.dart';
import '../../../routes/routes.dart';
import '../../../utils/enums/sub_scription_type.dart';
import '../../../utils/session_manager.dart';
import '../event/chapters_one_time_bloc.dart';

part 'chapters_test_event.dart';
part 'chapters_test_state.dart';

class KTChaptersBloc extends Bloc<KTChaptersEvent, KTChaptersState> {
  KTChaptersBloc() : super(KTChaptersState.initial()) {
    on<KTChaptersEvent>((event, emit) async {
      switch (event) {
        case KTChaptersInitEvent():
          await _initData(emitter: emit);
          break;
        case KTChaptersDataEvent():
          await _loadData(
              availableTests: event.availableTest,
              chapterCode: event.chapterCode,
              emitter: emit);
          break;
        case KTChaptersClickFabEvent():
          await _onClickFab(oneTimeBloc: event.oneTimeBloc);
          break;
        case KTChaptersClickAttemptEvent():
          await _test(oneTimeBloc: event.oneTimeBloc, data: event.data);
          // await _onClickAttempt(emitter: emit, oneTimeBloc: event.oneTimeBloc, data: event.data);
          break;
      }
    });
  }

  // todo : debug : delete later.
  Future<void> _test({
    required ChaptersOneTimeBloc oneTimeBloc,
    required ProductContentDetailModel data,
  }) async {
    KTAnswerUploadModel model =
        KTAnswerUploadModel.wrap(data: data, color: state.color);
    oneTimeBloc.add(ChaptersOneTimePassAnswerUploadEvent(model: model));
    oneTimeBloc.add(ChaptersOneTimeNavigateEvent(
        route: Routes.testAnswerUploadScreen, arguments: null));
  }

  Future<void> _initData({required Emitter<KTChaptersState> emitter}) async {
    final session = SessionManager.instance;
    final sharedPref = AppSharedPref.instance;
    // title, subTitle, color
    final title = session.selectedProduct.courseDisplayName ?? "";
    final subTitle = session.selectedSubject?.subjectDisplayName ?? "";
    final color = session.selectedSubject?.subjectColor ?? "";
    final code = session.chapterCode;
    // tabs
    List<bool> tabs = await _getTabs(chapterCode: code);
    // 0 - module
    // 1 - lecture
    // 2 - chapter
    List<TestType> tabTitles = [];
    // In Android, if PREMIUM, just only 0 module and 2 chapter
    if ((session.selectedProduct.getSubscriptionType() ==
            SubScriptionType.PRIMIUM.getStringName) ||
        (session.selectedProduct.getSubscriptionType() ==
            SubScriptionType.PRIMIUMPLUS.getStringName)) {
      if (tabs.elementAt(0) == true) {
        tabTitles.add(TestType.module);
      }
      if (tabs.elementAt(2) == true) {
        tabTitles.add(TestType.chapter);
      }
    } else {
      if (tabs.elementAt(0) == true) {
        tabTitles.add(TestType.module);
      }
      if (tabs.elementAt(1) == true) {
        tabTitles.add(TestType.lecture);
      }
      if (tabs.elementAt(2) == true) {
        tabTitles.add(TestType.chapter);
      }
    }

    // ui state
    ChaptersUiState uiState =
        tabTitles.isNotEmpty ? ChaptersUiHasData() : ChaptersUiEmpty();

    // unlock
    bool unlocked = sharedPref.keyUnlockContentUserProduct ?? false;
    final productSubscriptionType = sharedPref.productSubscriptionType;
    bool premium = productSubscriptionType
        .toString()
        .equalsIgnoreCase(SubScriptionType.PRIMIUM.getStringName);
    bool premiumPlus = productSubscriptionType
        .toString()
        .equalsIgnoreCase(SubScriptionType.PRIMIUMPLUS.getStringName);
    bool hasUnlocked = unlocked || premium || premiumPlus;

    // valid
    bool isOnline = session.selectedProduct.isOnline ?? false;
    String courseValidityInPref =
        sharedPref.courseValidityFilter ?? 'D'; // Default value in Android is D
    bool valid = courseValidityInPref.toString().equalsIgnoreCase('v');
    bool isValidCourse = isOnline && valid;
    // limit
    String limit = sprintf("Trial left: %1\$s", [sharedPref.userTestCount]);

    // subjectivePaper
    bool isSubjectivePaperUploadEnabled =
        sharedPref.isSubjectivePaperUploadEnabled ??
            true; // default value is true in Android

    emitter(state.updateInitialLoadedData(
      title: title,
      subTitle: subTitle,
      color: color,
      tabs: tabTitles,
      hasEnabled: hasUnlocked,
      isValidCourse: isValidCourse,
      limit: limit,
      isSubjectivePaperUploadEnabled: isSubjectivePaperUploadEnabled,
      uiState: uiState,
    ));

    if (tabs.isNotEmpty) {
      add(KTChaptersDataEvent(chapterCode: code, availableTest: tabs));
    }
  }

  Future<void> _loadData(
      {required List<bool> availableTests,
      required String chapterCode,
      required Emitter<KTChaptersState> emitter}) async {
    String? batchCode = '0';
    String? centerCode = '0';

    final userCode = SessionManager.instance.userModel.userCode;
    final productCode = SessionManager.instance.selectedProduct.productCode;

    try {
      CourseDBHelper.dbPath = await _getProductDbPath() ?? '';
      CourseDBHelper.dbName =
          '${SessionManager.instance.selectedProduct.productCode}.db';
      for (var batch in SessionManager.instance.listBatchModel) {
        if (batch.productCode.toString().equalsIgnoreCase(
            SessionManager.instance.selectedProduct.productCode)) {
          batchCode = batch.batchCode;
          centerCode = batch.centerCode;
        }
      }

      // 0 - module
      // 1 - lecture
      // 2 - chapter

      if (availableTests.elementAtOrNull(0) == true) {
        // MODULE
        // ContentTypeCode = 02

        List<ProductContentDetailModel>? modules = await _getTestListFromDb(
            userCode: userCode ?? '',
            productCode: productCode ?? '',
            chapterCode: chapterCode,
            contentTypeCode: TestType.module.contentType,
            centerCode: centerCode ?? '',
            batchCode: batchCode ?? '');

        emitter(state.updateModules(modules: modules ?? []));
      }
      if (availableTests.elementAtOrNull(1) == true) {
        // LECTURE
        // ContentTypeCode = 04

        List<ProductContentDetailModel>? lectures = await _getTestListFromDb(
            userCode: userCode ?? '',
            productCode: productCode ?? '',
            chapterCode: chapterCode,
            contentTypeCode: TestType.lecture.contentType,
            centerCode: centerCode ?? '',
            batchCode: batchCode ?? '');

        if (lectures?.isNotEmpty == true) {
          for (var productContent in lectures!) {
            if (productContent.testCategoryName != null &&
                productContent.testCategoryName
                    .toString()
                    .equalsIgnoreCase("subjective")) {
              List<SubjectiveAnswerSheetModel>? answerSheet =
                  await CourseDBHelper.getSubjectiveAnswerSheetList(
                      userCode: userCode,
                      testCode: productContent.testCode,
                      testTypeCode: productContent.contentTypeCode);
              if (answerSheet != null) {
                if (answerSheet.isNotEmpty) {
                  productContent.testAttemptCount = '1';
                }
              }
            }
          }
        }

        emitter(state.updateLectures(lectures: lectures ?? []));
      }
      if (availableTests.elementAtOrNull(2) == true) {
        // CHAPTER
        // ContentTypeCode = 05,06

        final chapters = await CourseDBHelper.getContentChapterWiseTestList(
            userCode: userCode ?? '',
            productCode: productCode ?? '',
            chapterCode: chapterCode,
            contentTypeCode: TestType.chapter.contentType,
            centerCode: centerCode ?? '',
            batchCode: batchCode ?? '');

        if (chapters?.isNotEmpty == true) {
          for (var productContent in chapters!) {
            if (productContent.testCategoryName != null &&
                productContent.testCategoryName
                    .toString()
                    .equalsIgnoreCase("subjective")) {
              List<SubjectiveAnswerSheetModel>? answerSheet =
                  await CourseDBHelper.getSubjectiveAnswerSheetList(
                      userCode: userCode,
                      testCode: productContent.testCode,
                      testTypeCode: productContent.contentTypeCode);
              if (answerSheet != null) {
                if (answerSheet.isNotEmpty) {
                  productContent.solutionStatus = 'R';
                  productContent.testAttemptCount = '1';
                }
              }
            }
          }
        }

        emitter(state.updateChapters(chapters: chapters ?? []));
      }
    } catch (e) {
      rethrow;
    }
  }

  Future<void> _onClickFab({required ChaptersOneTimeBloc oneTimeBloc}) async {
    // In Android,
    // 1. check internet, if no internet -> prompt 'No Internet Access' snack bar.
    // 2. deserialize JSON like { courses : [] }
    // get 'courseCode' and save to pref with this key 'KEY_IS_QR_SCANNER_SHOW'

    final connection = await (Connectivity().checkConnectivity());
    if (connection == ConnectivityResult.none) {
      oneTimeBloc.add(ChaptersOneTimeSnackBarEvent(
          message: "Internet Connection Unavailable!"));
      return;
    }

    final session = SessionManager.instance;
    final sharedPref = AppSharedPref.instance;

    bool subscribe =
        sharedPref.subscribeButtonText?.trim().equalsIgnoreCase("BUY") ?? true;
    ProductModel productModel = session.selectedProduct;
    AppConfigurationModel? appConfig = sharedPref.appConfiguration?.config;
    String token = sharedPref.token ?? '';

    String url = "";

    if (subscribe) {
      // check and open store page
      if (appConfig?.storeUrl?.isNotEmpty == true) {
        url = sprintf(
            appConfig!.storeUrl.toString(), [token, productModel.courseCode]);
      } else {
        url = sprintf(
            "http://roboestore.robomateplus.com/default.aspx?Token=%1\$s&CI=%2\$s",
            [token, productModel.courseCode]);
      }
      oneTimeBloc.add(ChaptersOneTimeNavigateEvent(
          route: Routes.appStoreScreen, arguments: {'url': url}));
    } else {
      // renew
      if (appConfig?.storeUrlRenew?.isNotEmpty == true) {
        url = sprintf(appConfig!.storeUrlRenew.toString(),
            [token, productModel.courseCode, productModel.productCode]);
      } else {
        url = sprintf(
            "http://roboestore.robomateplus.com/default.aspx?Token=%1\$s&CI=%2\$sPC=%3\$s",
            [token, productModel.courseCode, productModel.productCode]);
      }
      // navigate to store page
      oneTimeBloc.add(ChaptersOneTimeNavigateEvent(
          route: Routes.appStoreScreen, arguments: {'url': url}));
    }
  }

  /*
  In Android,
  if(isAssessment) ->
     if(testCategoryName = Objective)
         if(isTest) ->
             - navigate to TestWelcomeScreen
         else ->
             - get TestVo from DB
             - navigate to TestDisplayActivity
     else ->
       - get isSubjectiveTestUploaded from DB
       - if(isTest) ->
             - navigate to AnswerUploadActivity
       - else ->
             - get summaryData from DB
             - get AnswerQuestion
             - if(correction needs) ->
                 - if internet access - RESTFUL API
                 - if not - navigate to SubjectiveAnswerViewActivity
             - else -> RESTFUL API
  else -> navigate to CourseStructureTabMobileActivity
  */
  Future<void> _onClickAttempt({
    required Emitter<KTChaptersState> emitter,
    required ChaptersOneTimeBloc oneTimeBloc,
    required ProductContentDetailModel data,
  }) async {
    // Here we don't need to check 'isTest' like in Android, we just separate Test and Course with different Screen
    String assessment = data.isAssessment ?? '';
    bool isAssessment =
        assessment.equalsIgnoreCase("1") || assessment.equalsIgnoreCase("True");
    bool isObjective =
        data.testCategoryName.toString().equalsIgnoreCase("Objective");

    // FOR THIS FLUTTER PROJECT, TEST SCREEN IN VIEW PAGER IS SEPARATED. SO THIS IS THE LOGIC
    // if (isAssessment)
    //      - if ( Objective ) -> navigate to WelcomeScreen
    //      - else -> navigate to AnswerUploadScreen
    // else -> navigate to StructureScreen

    if (isAssessment) {
      if (isObjective) {
        // navigate to WelcomeScreen
        KTWelcomeModel model =
            KTWelcomeModel.wrap(data: data, color: state.color);
        oneTimeBloc.add(ChaptersOneTimePassWelcomeEvent(model: model));
        oneTimeBloc.add(ChaptersOneTimeNavigateEvent(
            route: Routes.testWelcomeScreen, arguments: null));
      } else {
        // navigate to AnswerUploadScreen
        KTAnswerUploadModel model =
            KTAnswerUploadModel.wrap(data: data, color: state.color);
        oneTimeBloc.add(ChaptersOneTimePassAnswerUploadEvent(model: model));
        oneTimeBloc.add(ChaptersOneTimeNavigateEvent(
            route: Routes.testAnswerUploadScreen, arguments: null));
      }
    } else {
      // navigate to StructureScreen
      String moduleCode = data.moduleCode ?? "";
    }
  }

  // required functions
  Future<List<bool>> _getTabs({required String chapterCode}) async {
    try {
      final path = await _getProductDbPath() ?? '';
      final name = '${SessionManager.instance.selectedProduct.productCode}.db';

      CourseDBHelper.dbPath = path;
      CourseDBHelper.dbName = name;

      List<bool> dbTestTabs =
          await CourseDBHelper.getTestTabStatus(chapterCode);

      return dbTestTabs;
    } catch (e) {
      return [];
    }
  }

  // database queries

  Future<String?> _getProductDbPath() async {
    try {
      String? externalDir = await getDatabasesPath();
      if (Platform.isIOS) {
        externalDir = (await getApplicationSupportDirectory()).path;
      }
      String directory =
          "$externalDir${Platform.pathSeparator}${SessionManager.instance.selectedProduct.productCode}";
      return directory;
    } catch (e) {
      AppLogger.log(e.toString());
      return null;
    }
  }

  Future<List<ProductContentDetailModel>?> _getTestListFromDb({
    required String userCode,
    required String productCode,
    required String chapterCode,
    required String contentTypeCode,
    required String centerCode,
    required String batchCode,
  }) async {
    return CourseDBHelper.getContentChapterWiseTestList(
        userCode: userCode,
        productCode: productCode,
        chapterCode: chapterCode,
        contentTypeCode: contentTypeCode,
        centerCode: centerCode,
        batchCode: batchCode);
  }
}

// todo : this is for CourseScreen
/*bool isSubjectiveTestUploaded =
    await _getIsSubjectiveTestUploaded(testCode: data.testCode ?? '');
if (isSubjectiveTestUploaded) {

}

Future<bool> _getIsSubjectiveTestUploaded({required String testCode}) async {
try {
CourseDBHelper.dbPath = await _getProductDbPath() ?? '';
CourseDBHelper.dbName =
'${SessionManager.instance.selectedProduct.productCode}.db';
var userCode = SessionManager.instance.userModel.userCode;

return await CourseDBHelper.isSubjectiveTestUploaded(
testCode: testCode, userCode: userCode) ??
false;
} catch (e) {
return false;
}
}*/

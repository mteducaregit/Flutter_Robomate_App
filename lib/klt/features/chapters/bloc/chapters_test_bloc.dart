import 'package:connectivity_plus/connectivity_plus.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:robomate/helpers/app_common.dart';
import 'package:robomate/klt/features/answers/model/answer_model.dart';
import 'package:robomate/models/app_config_model.dart';
import 'package:robomate/storage/app_shared_pref.dart';
import 'package:sprintf/sprintf.dart';

import '../../../../helpers/db_helper/course_db_helper.dart';
import '../../../../models/product_content_details_model.dart';
import '../../../../models/product_model.dart';
import '../../../../models/subjective_answer_sheet_model.dart';
import '../../../../models/test_model.dart';
import '../../../../routes/routes.dart';
import '../../../../utils/enums/sub_scription_type.dart';
import '../../../../utils/session_manager.dart';
import '../../../core/types/test_type.dart';
import '../../../repository/test_module_repo.dart';
import '../../upload/model/upload_model.dart';
import '../../welcome/model/welcome_model.dart';
import '../event/chapters_one_time_bloc.dart';

part 'chapters_test_event.dart';
part 'chapters_test_state.dart';

class KTChaptersBloc extends Bloc<KTChaptersEvent, KTChaptersState> {
  TestModuleRepository repository;

  KTChaptersBloc({required this.repository})
      : super(KTChaptersState.initial()) {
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
          await _onClickAttempt(
              emitter: emit, oneTimeBloc: event.oneTimeBloc, data: event.data);
          break;
        case KTChaptersClickSyncEvent():
          await _onClickSync(oneTimeBloc: event.oneTimeBloc);
          break;
        case KTChaptersRefreshDataEvent():
          await _refreshList(emitter: emit);
          break;
        case KTChaptersClickSolutionEvent():
          await _onClickSolution(
              oneTimeBloc: event.oneTimeBloc, data: event.data);
          break;
      }
    });
  }

  Future<void> _refreshList({required Emitter<KTChaptersState> emitter}) async {
    final session = SessionManager.instance;
    final code = session.chapterCode;
    // tabs
    List<bool> tabs = await _getTabs(chapterCode: code);
    if (tabs.isNotEmpty) {
      add(KTChaptersDataEvent(chapterCode: code, availableTest: tabs));
    }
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
    ChaptersUiState uiState = tabs.length > 2
        ? tabTitles.isNotEmpty
            ? ChaptersUiHasData()
            : ChaptersUiEmpty()
        : ChaptersUiEmpty();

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
      CourseDBHelper.dbPath = await repository.getProductDbPath() ?? '';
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

        List<ProductContentDetailModel>? modules =
            await repository.getTestListFromDb(
                userCode: userCode ?? '',
                productCode: productCode ?? '',
                chapterCode: chapterCode,
                contentTypeCode: TestType.module.contentType,
                centerCode: centerCode ?? '',
                batchCode: batchCode ?? '');

        AppLogs.debug(
            tag: "linn.save.chapters.module", message: modules.length);
        if (modules.isNotEmpty) {
          AppLogs.debug(
              tag: "linn.save.chapters.module.mark",
              message: modules[0].paperTotalMarks);
          AppLogs.debug(
              tag: "linn.save.chapters.module.attempt",
              message: modules[0].testAttemptCount);
          AppLogs.debug(
              tag: "linn.save.chapters.module.solutionStatus",
              message: modules[0].solutionStatus);
        }

        emitter(state.updateModules(modules: modules));
      }

      if (availableTests.elementAtOrNull(1) == true) {
        // LECTURE
        // ContentTypeCode = 04

        List<ProductContentDetailModel>? lectures =
            await repository.getTestListFromDb(
                userCode: userCode ?? '',
                productCode: productCode ?? '',
                chapterCode: chapterCode,
                contentTypeCode: TestType.lecture.contentType,
                centerCode: centerCode ?? '',
                batchCode: batchCode ?? '');

        AppLogs.debug(
            tag: "getTestTabStatus.lecture.list - ", message: lectures);

        if (lectures.isNotEmpty) {
          for (var productContent in lectures) {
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
                  productContent.testAttemptCount = 1;
                }
              }
            }
          }
        }

        emitter(state.updateLectures(lectures: lectures));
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

        AppLogs.debug(
            tag: "getTestTabStatus.chapter.list - ", message: chapters);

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
                  productContent.testAttemptCount = 1;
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
    // In Android, save 'SwitchToTest.NORMAL' to 'KEY_TEST_TYPE'
    final sharedPref = AppSharedPref.instance;
    sharedPref.testType = "normal";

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
        oneTimeBloc.add(
            ChaptersOneTimePassWelcomeEvent(model: model, color: state.color));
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
      // In Android, save 'data.moduleCode' to 'KEY_SELECTED_MODULE_CODE'
      // MTPreferenceUtils.putString(MTConstants.KEY_SELECTED_MODULE_CODE, vo.getModuleCode(), getActivity());
      // todo : I don't know what the equivalent name of KEY_SELECTED_MODULE_CODE in flutter. the one doing SharedPreferences will know
      String moduleCode = data.moduleCode ?? "";
      // sharedPref.selectedCourseCode = moduleCode;
      // navigate to CourseStructureTabMobileActivity
      oneTimeBloc.add(ChaptersOneTimeNavigateEvent(
          route: Routes.testStructureScreen, arguments: null));
    }
  }

  Future<void> _onClickSolution({
    required ChaptersOneTimeBloc oneTimeBloc,
    required ProductContentDetailModel data,
  }) async {
    TestModel? testModel =
        await repository.loadTestModelFromDb(testCode: data.testCode ?? "");

    if (testModel != null) {
      KTAnswerModel answerModel =
          KTAnswerModel.wrapFromChapter(test: testModel, product: data);
      oneTimeBloc.add(ChaptersOneTimePassAnswersEvent(model: answerModel));
      oneTimeBloc.add(ChaptersOneTimeNavigateEvent(
          route: Routes.testAnswersScreen, arguments: null));
    } else {
      oneTimeBloc.add(ChaptersOneTimeSnackBarEvent(
          message: "Database has to be sync from SERVER!"));
    }

    // navigate to SolutionsScreen
    oneTimeBloc.add(
        ChaptersOneTimeSnackBarEvent(message: "Navigate to Solution Screen"));
  }

  Future<void> _onClickSync({required ChaptersOneTimeBloc oneTimeBloc}) async {
    final connection = await (Connectivity().checkConnectivity());
    if (connection == ConnectivityResult.none) {
      oneTimeBloc.add(ChaptersOneTimeSnackBarEvent(
          message: "Internet Connection Unavailable!"));
      return;
    }

    oneTimeBloc
        .add(ChaptersOneTimeDialogEvent(shouldShow: true)); // show dialog
    // todo : API call and save in PREF
    Future.delayed(const Duration(seconds: 1), () {
      oneTimeBloc
          .add(ChaptersOneTimeDialogEvent(shouldShow: false)); // hide dialog
    });
  }

  // required functions
  Future<List<bool>> _getTabs({required String chapterCode}) async {
    try {
      final path = await repository.getProductDbPath() ?? '';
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
}

// todo : click async icon

/*

String url = MTPreferenceUtils.getString(MTConstants.KEY_API_ROOT_URL,
    getResources().getString(R.string.service_url_root), ChapterTestMobileActivity.this)
    + String.format(getResources().getString(R.string.service_url_user_sync_config),
        Utility.getUserCode(ChapterTestMobileActivity.this), Utility.getProductCode(ChapterTestMobileActivity.this));
ServiceContoller.getInstance(ChapterTestMobileActivity.this).getServiceAdapter()
    .getServiceData(url, USER_GET_SYNC_SETTING_ACTIONBAR, ChapterTestMobileActivity.this);

//if success
public void setSyncSetting(String data, Context context) {
  try {
    JSONObject obj = new JSONObject(data);
    if (obj != null) {

      String contentMasterOldDate = MTPreferenceUtils.getString(String.format(MTConstants.KEY_CONTENT_STRUCTURE_LAST_DOWNLOAD_DATE,
          Utility.getUserCode(context), Utility.getProductCode(context)), "", context);
      String testMasterOldDate = MTPreferenceUtils.getString(String.format(MTConstants.KEY_TEST_LAST_DOWNLOAD_DATE,
          Utility.getUserCode(context), Utility.getProductCode(context)), "", context);
      String lectureDetailsOldDate = MTPreferenceUtils.getString(String.format(MTConstants.KEY_LECTURE_SCHEDULE_LAST_DOWNLOAD_DATE,
          Utility.getUserCode(context), Utility.getProductCode(context)), "", context);
      String testActivationOldDate = MTPreferenceUtils.getString(String.format(MTConstants.KEY_TEST_ACTIVATION_LAST_DOWNLOAD_DATE,
          Utility.getUserCode(context), Utility.getProductCode(context)), "", context);
      String chapterActivationOldDate = MTPreferenceUtils.getString(String.format(MTConstants.KEY_LAST_CHAPTER_ACTIVATION_DATE,
          Utility.getUserCode(context), Utility.getProductCode(context)), "", context);

      if (Utility.checkKeyExists(obj, "ContentMaster") && !TextUtils.isEmpty(contentMasterOldDate)) {
        if (Utility.getDateTimeDiff(contentMasterOldDate, obj.getString("ContentMaster"),
            "yyyy-MM-dd HH:mm:ss") > 0) {
          MTPreferenceUtils.putInt(String.format(MTConstants.KEY_CONTENT_STRUCTURE_DOWNLOAD_DIFF,
              Utility.getUserCode(context), Utility.getProductCode(context)), 1, context);
        }
      } else {
        MTPreferenceUtils.putInt(String.format(MTConstants.KEY_CONTENT_STRUCTURE_DOWNLOAD_DIFF,
            Utility.getUserCode(context), Utility.getProductCode(context)), -1, context);
      }

      if (Utility.checkKeyExists(obj, "TestMaster") && !TextUtils.isEmpty(testMasterOldDate)) {
        if (Utility.getDateTimeDiff(testMasterOldDate, obj.getString("TestMaster"),
            "yyyy-MM-dd HH:mm:ss") > 0) {
          MTPreferenceUtils.putInt(String.format(MTConstants.KEY_TEST_DOWNLOAD_DIFF,
              Utility.getUserCode(context), Utility.getProductCode(context)), 1, context);
        }
      } else {
        MTPreferenceUtils.putInt(String.format(MTConstants.KEY_TEST_DOWNLOAD_DIFF,
            Utility.getUserCode(context), Utility.getProductCode(context)), -1, context);
      }

      if (Utility.checkKeyExists(obj, "LectureDetails") && !TextUtils.isEmpty(lectureDetailsOldDate)) {
        if (Utility.getDateTimeDiff(lectureDetailsOldDate, obj.getString("LectureDetails"),
            "yyyy-MM-dd HH:mm:ss") > 0) {
          MTPreferenceUtils.putInt(String.format(MTConstants.KEY_LECTURE_SCHEDULE_DOWNLOAD_DIFF,
              Utility.getUserCode(context), Utility.getProductCode(context)), 1, context);
        }
      } else {
        MTPreferenceUtils.putInt(String.format(MTConstants.KEY_LECTURE_SCHEDULE_DOWNLOAD_DIFF,
            Utility.getUserCode(context), Utility.getProductCode(context)), -1, context);
      }

      if (Utility.checkKeyExists(obj, "TestActivation") && !TextUtils.isEmpty(testActivationOldDate)) {
        if (Utility.getDateTimeDiff(testActivationOldDate, obj.getString("TestActivation"),
            "yyyy-MM-dd HH:mm:ss") > 0) {
          MTPreferenceUtils.putInt(String.format(MTConstants.KEY_TEST_ACTIVATION_DOWNLOAD_DIFF,
              Utility.getUserCode(context), Utility.getProductCode(context)), 1, context);
        }
      } else {
        MTPreferenceUtils.putInt(String.format(MTConstants.KEY_TEST_ACTIVATION_DOWNLOAD_DIFF,
            Utility.getUserCode(context), Utility.getProductCode(context)), -1, context);
      }

      if (Utility.checkKeyExists(obj, "ChapterActivation") && !TextUtils.isEmpty(chapterActivationOldDate)) {
        if (Utility.getDateTimeDiff(chapterActivationOldDate, obj.getString("ChapterActivation"),
            "yyyy-MM-dd HH:mm:ss") > 0) {
          MTPreferenceUtils.putInt(String.format(MTConstants.KEY_CHAPTER_ACTIVATION_DOWNLOAD_DIFF,
              Utility.getUserCode(context), Utility.getProductCode(context)), 1, context);
        }
      } else {
        MTPreferenceUtils.putInt(String.format(MTConstants.KEY_CHAPTER_ACTIVATION_DOWNLOAD_DIFF,
            Utility.getUserCode(context), Utility.getProductCode(context)), -1, context);
      }

      if (Utility.getProductSubscriptionType(context).equalsIgnoreCase(MTConstants.SubScriptionType.PRIMIUMPLUS.toString())
          || Utility.getProductSubscriptionType(context).equalsIgnoreCase(MTConstants.SubScriptionType.PRIMIUM.toString())) {
        MTPreferenceUtils.putInt(String.format(MTConstants.KEY_LECTURE_SCHEDULE_DOWNLOAD_DIFF,
            Utility.getUserCode(context), Utility.getProductCode(context)), 0, context);

if (Utility.isProductOnline(context)) {
                        MTPreferenceUtils.putInt(String.format(MTConstants.KEY_TEST_ACTIVATION_DOWNLOAD_DIFF,
                                Utility.getUserCode(context), Utility.getProductCode(context)), 0, context);
                        MTPreferenceUtils.putInt(String.format(MTConstants.KEY_TEST_DOWNLOAD_DIFF,
                                Utility.getUserCode(context), Utility.getProductCode(context)), 0, context);
                    }

      }

      // key for messages
      Calendar c = Calendar.getInstance();
      int currentYear = c.get(Calendar.YEAR);
      int currentMonth = c.get(Calendar.MONTH) + 1;
      String messageOldDate = MTPreferenceUtils.getString(String.format(MTConstants.KEY_IS_MESSAGE_LAST_DOWNLOAD_DATE,
          String.valueOf(currentYear), String.valueOf(currentMonth), Utility.getUserCode(context)),
          "", context);
      if (Utility.checkKeyExists(obj, "Message")) {
        if (!TextUtils.isEmpty(messageOldDate)) {
          if (Utility.getDateTimeDiff(messageOldDate, obj.getString("Message"),
              "yyyy-MM-dd HH:mm:ss") > 0) {
            MTPreferenceUtils.putInt(String.format(MTConstants.KEY_MESSAGE_DOWNLOAD_DIFF,
                Utility.getUserCode(context), Utility.getProductCode(context)), 1, context);
          }
        } else {
          MTPreferenceUtils.putInt(String.format(MTConstants.KEY_MESSAGE_DOWNLOAD_DIFF,
              Utility.getUserCode(context), Utility.getProductCode(context)), 1, context);
        }
      }

      //for banner update
      String bannerLastDownloadDate = MTPreferenceUtils.getString(String.format(MTConstants.KEY_BANNER_LAST_DOWNLOAD_DATE,
          Utility.getProductCode(context)), "", context);
      if (TextUtils.isEmpty(bannerLastDownloadDate)) {
        if (Utility.checkKeyExists(obj, "Banner")) {
          bannerLastDownloadDate = obj.getString("Banner");
          MTPreferenceUtils.putString(String.format(MTConstants.KEY_BANNER_LAST_DOWNLOAD_DATE,
              Utility.getProductCode(context)),
              bannerLastDownloadDate,
              context);
        }
        MTPreferenceUtils.putInt(String.format(MTConstants.KEY_BANNER_DOWNLOAD_DIFF,
            Utility.getProductCode(context)), 1, context);
      } else {
        if (Utility.checkKeyExists(obj, "Banner")) {
          if (Utility.getDateTimeDiff(bannerLastDownloadDate, obj.getString("Banner"),
              "yyyy-MM-dd HH:mm:ss") > 0) {
            MTPreferenceUtils.putInt(String.format(MTConstants.KEY_BANNER_DOWNLOAD_DIFF,
                Utility.getProductCode(context)), 1, context);
            MTPreferenceUtils.putString(String.format(MTConstants.KEY_BANNER_LAST_DOWNLOAD_DATE,
                Utility.getProductCode(context)),
                obj.getString("Banner"),
                context);
          }
        }
      }
    }

  } catch (JSONException e) {
  e.printStackTrace();
  }
}
// if fail
show snackbar

*/

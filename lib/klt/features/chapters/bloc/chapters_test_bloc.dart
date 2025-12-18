import 'package:connectivity_plus/connectivity_plus.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:mtcomman/helpers/app_common.dart';
import 'package:robomate/klt/features/answers/model/answer_model.dart';
import 'package:mtcomman/models/app_config_model.dart';
import 'package:mtcomman/storage/app_shared_pref.dart';
import 'package:sprintf/sprintf.dart';

import 'package:mtcomman/helpers/db_helper/course_db_helper.dart';
import 'package:mtcomman/models/product_content_details_model.dart';
import 'package:mtcomman/models/product_model.dart';
import 'package:mtcomman/models/subjective_answer_sheet_model.dart';
import 'package:mtcomman/models/test_model.dart';
import '../../../../routes/routes.dart';
import 'package:mtcomman/utils/enums/sub_scription_type.dart';
import 'package:mtcomman/utils/session_manager.dart';
import 'package:mtcomman/klt/types/test_type.dart';
import '../../../repository/test_module_repo.dart';
import 'package:mtcomman/models/upload_model.dart';
import 'package:mtcomman/models/welcome_model.dart';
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
    AppLogger.debug(tag: "linn.chapters.bool", message: tabs);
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
    AppLogger.debug(
        tag: "lee.bal.item.click.bloc",
        message: "$availableTests : $chapterCode");
    String? batchCode = '0';
    String? centerCode = '0';
    final userCode = SessionManager.instance.userModel.userCode;
    final productCode = SessionManager.instance.selectedProduct.productCode;

    try {
      emitter(state.updateState(state: ChaptersUiLoading()));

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

        AppLogger.debug(
            tag: "linn.save.chapters.module", message: modules.length);
        if (modules.isNotEmpty) {
          AppLogger.debug(
              tag: "linn.save.chapters.module.mark",
              message: modules[0].paperTotalMarks);
          AppLogger.debug(
              tag: "linn.save.chapters.module.attempt",
              message: modules[0].testAttemptCount);
          AppLogger.debug(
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

      List<TestType> tests = [];
      for (var i = 0; i < availableTests.length; i++) {
        if (availableTests[i]) {
          if (i == 0) {
            tests.add(TestType.module);
          }
          if (i == 1) {
            tests.add(TestType.lecture);
          }
          if (i == 2) {
            tests.add(TestType.chapter);
          }
        }
      }


      if (availableTests.contains(true)) {
        emitter(state.updateState(state: ChaptersUiHasData()));
      }else {
        emitter(state.updateState(state: ChaptersUiEmpty()));
      }
      emitter(state.updateTabs(tests: tests));
    } catch (e) {
      emitter(state.updateState(state: ChaptersUiEmpty()));
      AppLogger.debug(tag: e.toString(), message: "lee.bal.ui.throw");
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

    // todo : debug to navigate Structure Screen
    // String moduleCode = data.moduleCode ?? "";
    // sharedPref.setStringToPref(
    //     key: sharedPref.KEY_SELECTED_MODULE_CODE, value: moduleCode);
    // // navigate to CourseStructureTabMobileActivity
    // oneTimeBloc.add(ChaptersOneTimeStructureEvent(color: state.color));
    // oneTimeBloc.add(ChaptersOneTimeNavigateEvent(
    //     route: Routes.testStructureScreen, arguments: null));

    // // todo : debug to navigate Upload Screen
    // KTAnswerUploadModel model =
    // KTAnswerUploadModel.wrap(data: data, color: state.color);
    // oneTimeBloc.add(ChaptersOneTimePassAnswerUploadEvent(model: model));
    // oneTimeBloc.add(ChaptersOneTimeNavigateEvent(
    //     route: Routes.testAnswerUploadScreen, arguments: null));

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
        var isSubjectiveTestUploaded= await repository.isSubjectiveTestUploaded(testCode: data.testCode);

        // navigate to AnswerUploadScreen
        KTAnswerUploadModel model = KTAnswerUploadModel.wrap(data: data,isTestUploaded: isSubjectiveTestUploaded, color: state.color);
        oneTimeBloc.add(ChaptersOneTimePassAnswerUploadEvent(model: model));
        oneTimeBloc.add(ChaptersOneTimeNavigateEvent(
            route: Routes.testAnswerUploadScreen, arguments: null));
      }
    } else {
      // In Android, save 'data.moduleCode' to 'KEY_SELECTED_MODULE_CODE'
      // MTPreferenceUtils.putString(MTConstants.KEY_SELECTED_MODULE_CODE, vo.getModuleCode(), getActivity());
      // todo : I don't know what the equivalent name of KEY_SELECTED_MODULE_CODE in flutter. the one doing SharedPreferences will know, so I added new key in pref as in Android
      String moduleCode = data.moduleCode ?? "";
      sharedPref.setStringToPref(
          key: sharedPref.KEY_SELECTED_MODULE_CODE, value: moduleCode);
      // navigate to CourseStructureTabMobileActivity
      oneTimeBloc.add(ChaptersOneTimeStructureEvent(color: state.color));
      oneTimeBloc.add(ChaptersOneTimeNavigateEvent(
          route: Routes.testStructureScreen, arguments: null));
    }
  }

  Future<void> _onClickSolution({
    required ChaptersOneTimeBloc oneTimeBloc,
    required ProductContentDetailModel data,
  }) async {
    AppLogger.debug(
        tag: "linn.chapters.onClickSolution", message: data.testCode);

    TestModel? testModel =
        await repository.loadTestModelFromDb(testCode: data.testCode ?? "");

    AppLogger.debug(
        tag: "linn.chapters.onClickSolution.test", message: testModel);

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
    final sharedPref = AppSharedPref.instance;
    final response = await repository.postUserSyncConfig(
        userCode: sharedPref.userModel?.userCode ?? "",
        productCode: sharedPref.selectedProduct?.productCode ?? "");

    if (response.$1) {
      oneTimeBloc.add(ChaptersOneTimeDialogEvent(shouldShow: false));
    } else {
      oneTimeBloc.add(ChaptersOneTimeDialogEvent(shouldShow: false));
      oneTimeBloc.add(ChaptersOneTimeSnackBarEvent(message: response.$2));
    }
  }

  // required functions
  Future<List<bool>> _getTabs({required String chapterCode}) async {
    try {
      final path = await repository.getProductDbPath() ?? '';
      final name = '${SessionManager.instance.selectedProduct.productCode}.db';

      CourseDBHelper.dbPath = path;
      CourseDBHelper.dbName = name;

      // todo : debug database data.
      List<bool> dbTestTabs =
          await CourseDBHelper.getTestTabStatus(chapterCode);

      return dbTestTabs;
    } catch (e) {
      return [];
    }
  }
}

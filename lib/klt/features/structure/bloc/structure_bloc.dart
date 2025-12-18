import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:mtcomman/helpers/app_common.dart';
import 'package:robomate/klt/features/structure/event/structure_one_time_bloc.dart';
import 'package:mtcomman/storage/app_shared_pref.dart';
import 'package:mtcomman/utils/session_manager.dart';
import 'package:sprintf/sprintf.dart';

import 'package:mtcomman/models/product_content_details_model.dart';
import 'package:mtcomman/models/test_model.dart';
import '../../../../routes/routes.dart';
import 'package:mtcomman/utils/enums/sub_scription_type.dart';
import '../../../repository/test_module_repo.dart';
import 'package:mtcomman/dialog/rate_dialog.dart';
import '../../answers/model/answer_model.dart';
import 'package:mtcomman/models/upload_model.dart';
import 'package:mtcomman/models/welcome_model.dart';

part 'structure_event.dart';

part 'structure_state.dart';

class KTStructureBloc extends Bloc<KTStructureEvent, KTStructureState> {
  TestModuleRepository repository;

  KTStructureBloc({required this.repository})
      : super(KTStructureState.initial()) {
    on<KTStructureEvent>((event, emit) async {
      switch (event) {
        case StructureLoadCodeEvent():
          await _getCode(emitter: emit, oneTimeBloc: event.oneTimeBloc);
          break;
        case StructureFetchProductContentEvent():
          await _getList(emitter: emit, oneTimeBloc: event.oneTimeBloc);
          break;
        case StructureClickAttemptEvent():
          await _onClickAttempt(
              oneTimeBloc: event.oneTimeBloc, data: event.data);
          break;
        case StructureClickSolutionEvent():
          await _onClickSolution(
              oneTimeBloc: event.oneTimeBloc, data: event.data);
          break;
        case StructureClickSaveEvent():
          await _onSave(oneTimeBloc: event.oneTimeBloc);
          break;
        case StructureClickRateEvent():
          await _onRate(oneTimeBloc: event.oneTimeBloc);
          break;
        case StructureRateEvent():
          await _setRate(emitter: emit, rate: event.rate);
          break;
      }
    });
  }

  Future<void> _setRate({
    required Emitter<KTStructureState> emitter,
    required RateIconSelection rate,
  }) async {
    emitter(state.setRate(rate: rate));
    await _pushAndSaveRate();
  }

  Future<bool> _pushAndSaveRate() async {
    final pref = AppSharedPref.instance;
    final session = SessionManager.instance;
    final rating = switch(state.rateSelection){
      RateIconSelection.notSelected => '0.0',
      RateIconSelection.didNotHelpMe => '1.0',
      RateIconSelection.canBeBetter => '2.0',
      RateIconSelection.good => '3.0',
      RateIconSelection.veryGood => '4.0',
      RateIconSelection.lovingIt => '5.0',
    };
    pref.setStringToPref(
        key: pref.KEY_PRODUCT_CONTENT_CODE_FOR_RATING_SERVICE, value: rating);
    await repository.updateRating(
        userCode: pref.userModel?.userCode ?? "",
        productCode: session.selectedProduct.productCode ?? "",
        productContentCode: state.productContentCode,
        rating: rating);
    // todo : need to sync rating to server when Video is done (sendUserContentRatingDetails)
    return false;
  }

  Future<void> _onSave({
    required StructureOneTimeBloc oneTimeBloc,
  }) async {
    oneTimeBloc.add(StructureOneTimeDownloadDialogEvent(shouldShow: true));
  }

  Future<void> _onRate({
    required StructureOneTimeBloc oneTimeBloc,
  }) async {
    oneTimeBloc.add(StructureOneTimeRateDialogEvent(
        shouldShow: true, rate: state.rateSelection));
  }

  Future<void> _getCode({required Emitter<KTStructureState> emitter,
    required StructureOneTimeBloc oneTimeBloc}) async {
    final pref = AppSharedPref.instance;
    final code =
        pref.getStringFromPref(key: pref.KEY_SELECTED_MODULE_CODE) ?? "";
    emitter(state.setCode(
      code: code,
    ));
    if (code.isEmpty) {
      emitter(state.setUiState(state: StructureEmpty()));
    } else if (code.contains('lock')) {
      final chaptersNames = code.split('_');
      String title = chaptersNames[1];
      String description = 'is Locked';
      emitter(state.setUiState(
          state: StructureLock(title: title, description: description)));
    } else {
      add(StructureFetchProductContentEvent(oneTimeBloc: oneTimeBloc));
    }
  }

  Future<void> _getList({required Emitter<KTStructureState> emitter,
    required StructureOneTimeBloc oneTimeBloc}) async {
    final pref = AppSharedPref.instance;
    final session = SessionManager.instance;
    final contents =
    await repository.getContentType(moduleCode: state.moduleCode);

    List<ProductContentDetailModel> avLectures = [];
    List<ProductContentDetailModel> avLectureTest = [];
    List<List<ProductContentDetailModel>> totalContents = [];
    bool isHtml = false;
    if (contents.isNotEmpty) {
      for (int i = 0; i < contents.length; i++) {
        if (contents[i] == "11") {
          final arr = await repository.getContentList(
              moduleCode: state.moduleCode,
              contentTypeCode: contents[i].toString(),
              userCode: pref.userModel?.userCode ?? "");

          avLectures = arr;

          String htmlData = await repository.getHtmlData(
              productContentCode: arr[0].productContentCode ?? "");
          if (htmlData.isNotEmpty) {
            avLectures[0].productContentFileUrl = htmlData;
          }
          totalContents.add(avLectures);
          isHtml = true;
        } else if (contents[i] == "12") {
          final arr = await repository.getContentList(
              moduleCode: state.moduleCode,
              contentTypeCode: contents[i].toString(),
              userCode: pref.userModel?.userCode ?? "");
          avLectureTest = arr;
        } else if (contents[i] == "01" ||
            contents[i] == "09" ||
            contents[i] == "10") {
          final arr = await repository.getContentList(
              moduleCode: state.moduleCode,
              contentTypeCode: contents[i].toString(),
              userCode: pref.userModel?.userCode ?? "");

          avLectures = arr;
          totalContents.add(avLectures);
        } else if (contents[i] == "02") {
          final arr = await repository.getContentList(
              moduleCode: state.moduleCode,
              contentTypeCode: contents[i].toString(),
              userCode: pref.userModel?.userCode ?? "");
          avLectureTest = arr;
        }
      }

      if (!isHtml) {
        totalContents.add(avLectureTest);
      }
    }

    if (totalContents.length == 1) {
      List<ProductContentDetailModel> data = totalContents[0];

      if (data[0].contentTypeCode == "11") {
        if (data[0].productContentFileUrl?.isNotEmpty ?? false) {
          // todo : setup web view
          if (isHtml) {
            // load with base url
            data[0].productContentFileUrl;
          } else {
            data[0].productContentFileUrl;
          }
        } else {
          emitter(state.setUiState(state: StructureEmpty()));
        }
      } else if (data[0].contentTypeCode == "12") {
        final av = data[0];
        if (av.testCode?.isNotEmpty ?? false) {
          // solution view = true
          pref.setBooleanToPref(
              key: pref.KEY_TEST_SOLUTION_VIEWED, value: true);
          KTWelcomeModel model =
          KTWelcomeModel.wrap(data: data[0], color: state.color);
          StructureOneTimePassWelcomeEvent(model: model, color: state.color);
          oneTimeBloc.add(StructureOneTimeNavigateEvent(
              route: Routes.testWelcomeScreen, arguments: null));
        } else {
          oneTimeBloc.add(
              StructureOneTimeSnackBarEvent(message: "Test not available!"));
        }
      } else {
        emitter(state.setUiState(state: StructureEmpty()));
      }
    } else {
      List<ProductContentDetailModel> avLecture = totalContents[0];
      List<ProductContentDetailModel> avTest = totalContents[1];

      if (avLecture.isNotEmpty) {
        ProductContentDetailModel vo = avLecture[0];

        String title = vo.productContentDisplayName ?? "";
        String size = "${vo.dimension2Value} ${vo.dimension2Unit}";
        String duration = "${vo.dimension3Value} ${vo.dimension3Unit}";
        int view = vo.testAttemptCount ??
            0; //this is accessCount , but in flutter there is no accessCount field in DataClass.

        // unlock
        bool unlocked = pref.keyUnlockContentUserProduct ?? false;
        final productSubscriptionType = pref.productSubscriptionType;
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
            pref.courseValidityFilter ?? 'D'; // Default value in Android is D
        bool valid = courseValidityInPref.toString().equalsIgnoreCase('v');
        bool isValidCourse = isOnline && valid;
        // limit
        String limit = sprintf("Trial left: %1\$s", [pref.userTestCount]);

        // subjectivePaper
        bool isSubjectivePaperUploadEnabled =
            pref.isSubjectivePaperUploadEnabled ??
                true; // default value is true in Android

        if (avTest.isNotEmpty) {
          emitter(state.setUiState(
              state: StructureHasData(
                  moduleName: title,
                  size: size,
                  duration: duration,
                  viewCount: view,
                  products: avTest,
                  enabled: true,
                  isValidCourse: isValidCourse,
                  limit: limit,
                  isSubjectivePaperUploadEnabled:
                  isSubjectivePaperUploadEnabled,
                  hasUnlocked: hasUnlocked)));
        } else {
          emitter(state.setUiState(
              state: StructureHasData(
                  moduleName: title,
                  size: size,
                  duration: duration,
                  viewCount: view,
                  products: [],
                  enabled: true,
                  hasUnlocked: hasUnlocked,
                  isValidCourse: isValidCourse,
                  isSubjectivePaperUploadEnabled:
                  isSubjectivePaperUploadEnabled,
                  limit: '')));
        }
      } else {
        emitter(state.setUiState(state: StructureEmpty()));
      }
    }
  }

  Future<void> _onClickSolution({
    required StructureOneTimeBloc oneTimeBloc,
    required ProductContentDetailModel data,
  }) async {
    TestModel? testModel =
    await repository.loadTestModelFromDb(testCode: data.testCode ?? "");

    AppLogger.debug(
        tag: "linn.chapters.onClickSolution.test", message: testModel);

    if (testModel != null) {
      KTAnswerModel answerModel =
      KTAnswerModel.wrapFromChapter(test: testModel, product: data);
      oneTimeBloc.add(StructureOneTimePassAnswersEvent(model: answerModel));
      oneTimeBloc.add(StructureOneTimeNavigateEvent(
          route: Routes.testAnswersScreen, arguments: null));
    } else {
      oneTimeBloc.add(StructureOneTimeSnackBarEvent(
          message: "Database has to be sync from SERVER!"));
    }
  }

  Future<void> _onClickAttempt({
    required StructureOneTimeBloc oneTimeBloc,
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
            StructureOneTimePassWelcomeEvent(model: model, color: state.color));
        oneTimeBloc.add(StructureOneTimeNavigateEvent(
            route: Routes.testWelcomeScreen, arguments: null));
      } else {

         var isSubjectiveTestUploaded= await repository.isSubjectiveTestUploaded(testCode: data.testCode);
        // navigate to AnswerUploadScreen
        KTAnswerUploadModel model =
        KTAnswerUploadModel.wrap(data: data,isTestUploaded:isSubjectiveTestUploaded, color: state.color);
        oneTimeBloc.add(StructureOneTimePassUploadEvent(model: model));
        oneTimeBloc.add(StructureOneTimeNavigateEvent(
            route: Routes.testAnswerUploadScreen, arguments: null));
      }
    }
  }
}

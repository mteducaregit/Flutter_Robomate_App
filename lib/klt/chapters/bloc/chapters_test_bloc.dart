import 'dart:io';

import 'package:bloc/bloc.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:path_provider/path_provider.dart';
import 'package:robomate/helpers/app_common.dart';
import 'package:robomate/klt/chapters/model/test_type.dart';
import 'package:robomate/storage/app_shared_pref.dart';
import 'package:sprintf/sprintf.dart';
import 'package:sqflite/sqflite.dart';

import '../../../helpers/db_helper/course_db_helper.dart';
import '../../../models/product_content_details_model.dart';
import '../../../models/subjective_answer_sheet_model.dart';
import '../../../utils/enums/sub_scription_type.dart';
import '../../../utils/session_manager.dart';

part 'chapters_test_event.dart';
part 'chapters_test_state.dart';

class ChaptersTestBloc extends Bloc<ChaptersTestEvent, ChaptersTestState> {
  ChaptersTestBloc() : super(ChaptersTestState.initial()) {
    on<ChaptersTestEvent>((event, emit) async {
      switch (event) {
        case ChaptersTestInitEvent():
          await _initData(emitter: emit);
          break;
        case ChaptersTestDataEvent():
          await _loadData(
              availableTests: event.availableTest,
              chapterCode: event.chapterCode,
              emitter: emit);
          break;
      }
    });
  }

  Future<void> _initData({required Emitter<ChaptersTestState> emitter}) async {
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
    ));

    if (tabs.isNotEmpty) {
      add(ChaptersTestDataEvent(chapterCode: code, availableTest: tabs));
    }
  }

  Future<void> _loadData(
      {required List<bool> availableTests,
      required String chapterCode,
      required Emitter<ChaptersTestState> emitter}) async {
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

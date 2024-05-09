import 'dart:io';

import 'package:path_provider/path_provider.dart';
import 'package:robomate/helpers/app_common.dart';
import 'package:robomate/models/notification_model.dart';
import 'package:robomate/models/subject_test_summary_model.dart';
import 'package:robomate/models/test_model.dart';
import 'package:sqflite/sqflite.dart';

import '../../helpers/db_helper/course_db_helper.dart';
import '../../models/product_content_details_model.dart';
import '../../models/subjective_answer_sheet_model.dart';
import '../../repository/test_repo.dart';
import '../../utils/session_manager.dart';
import '../base_bloc.dart';

enum TestListStatus {
  invalid,
  valid,
}

// State
class TestListState {
  TestListStatus status;
  List<bool>? testTabList = [];
  List<ProductContentDetailModel>? testList = [];
  List<String>? testDataList = [];

  TestListState({
    this.status = TestListStatus.invalid,
    this.testTabList,
    this.testList,
    this.testDataList,
  });

  TestListState copyWith({
    TestListStatus? status,
    List<bool>? testTabList,
    List<ProductContentDetailModel>? testList,
    List<String>? testDataList,
  }) {
    return TestListState(
      status: status ?? this.status,
      testTabList: testTabList ?? this.testTabList,
      testList: testList ?? this.testList,
      testDataList: testDataList ?? this.testDataList,
    );
  }

  @override
  String toString() {
    return 'TestListState { status: $status }';
  }
}

class TestListBloc extends BaseCubit<TestListState> {
  TestListBloc() : super(initialValue: TestListState());
  final TestRepository _testRepository = TestRepository();

  Future<String?> getProductDatabasePath() async {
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

  Future<bool> checkAvailableTestForTab({required String? chapterCode}) async {
    AppLogger.d(tag: "klt.test.click.item", data: chapterCode);
    AppLogger.d(tag: "klt.test.getTestTabStatus", data: chapterCode);

    try {
      final path = await getProductDatabasePath() ?? '';
      final name = '${SessionManager.instance.selectedProduct.productCode}.db';

      CourseDBHelper.dbPath = path;
      CourseDBHelper.dbName = name;

      AppLogger.d(tag: "klt.test.dbPath", data: path);
      AppLogger.d(tag: "klt.test.dbName", data: name);

      List<bool> testTabList =
          await CourseDBHelper.getTestTabStatus(chapterCode ?? "");

      AppLogger.d(tag: "klt.test.testTabList", data: testTabList.length);
      AppLogger.d(tag: "klt.test.testTabList.1", data: testTabList[0]);
      AppLogger.d(tag: "klt.test.testTabList.2", data: testTabList[1]);
      AppLogger.d(tag: "klt.test.testTabList.3", data: testTabList[2]);

      commit(state.copyWith(
          status: TestListStatus.valid, testTabList: testTabList));

      if (testTabList.isNotEmpty) {
        await getTestList(
            availableTests: testTabList, chapterCode: chapterCode);
        return true;
      }

      return false;
    } catch (e) {
      AppLogger.log(" error in getTestTabStatus ${e}");
      return false;
    }
  }

  Future<void> getTestList(
      {required List<bool> availableTests, String? chapterCode}) async {
    List<ProductContentDetailModel>? dataList;

    String? batchCode = '0';
    String? centerCode = '0';

    final userCode = SessionManager.instance.userModel.userCode;
    final productCode = SessionManager.instance.selectedProduct.productCode;

    try {
      CourseDBHelper.dbPath = await getProductDatabasePath() ?? '';
      CourseDBHelper.dbName =
          '${SessionManager.instance.selectedProduct.productCode}.db';
      for (var batch in SessionManager.instance.listBatchModel) {
        if (batch.productCode.toString().equalsIgnoreCase(
            SessionManager.instance.selectedProduct.productCode)) {
          batchCode = batch.batchCode;
          centerCode = batch.centerCode;

          String? batchCodeFromDB;
          if (batchCodeFromDB?.isNotEmpty == true) {
            batchCode = batchCodeFromDB;
          }
        }
      }

      // 0 - module
      // 1 - lecture
      // 2 - chapter

      if (availableTests.elementAtOrNull(0) == true) {
        // MODULE
        // ContentTypeCode = 02
        final module = await CourseDBHelper.getContentChapterWiseTestList(
            userCode: userCode ?? '',
            productCode: productCode ?? '',
            chapterCode: chapterCode ?? '',
            contentTypeCode: "02",
            centerCode: centerCode ?? '',
            batchCode: batchCode ?? '');

        AppLogger.d(tag: "test.bloc.module", data: module?.length);
        dataList = module;
      } else if (availableTests.elementAtOrNull(1) == true) {
        // LECTURE
        // ContentTypeCode = 04
        final lecture = await CourseDBHelper.getContentChapterWiseTestList(
            userCode: userCode ?? '',
            productCode: productCode ?? '',
            chapterCode: chapterCode ?? '',
            contentTypeCode: "04",
            centerCode: centerCode ?? '',
            batchCode: batchCode ?? '');

        AppLogger.d(tag: "test.bloc.lecture", data: lecture?.length);
        dataList = lecture;


        // todo : check for subjective
        // in android, just check list is not empty
        if (dataList?.isNotEmpty == true) {
          if (dataList!.length > 2) {
            for (var productContent in dataList) {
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
        }
      } else if (availableTests.elementAtOrNull(2) == true) {
        // CHAPTER
        // ContentTypeCode = 05,06

        final chapter = await CourseDBHelper.getContentChapterWiseTestList(
            userCode: userCode ?? '',
            productCode: productCode ?? '',
            chapterCode: chapterCode ?? '',
            contentTypeCode: "'05','06'",
            centerCode: centerCode ?? '',
            batchCode: batchCode ?? '');

        AppLogger.d(tag: "test.bloc.chapter", data: chapter?.length);
        dataList = chapter;

        // todo : check for subjective
        // in android, just check list is not empty
        if (dataList?.isNotEmpty == true) {
          if (dataList!.length > 2) {
            for (var productContent in dataList) {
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
        }
      }
      commit(state.copyWith(status: TestListStatus.valid, testList: dataList));
    } catch (e) {}
  }

  Future<TestModel?> getTestCodeWiseTestList(
      ProductContentDetailModel? model, bool isTest) async {
    try {
      CourseDBHelper.dbPath = await getProductDatabasePath() ?? '';
      CourseDBHelper.dbName =
          '${SessionManager.instance.selectedProduct.productCode}.db';

      TestModel? test =
          await CourseDBHelper.getTestCodeWiseTestList(model?.testCode ?? "");
      return test;
    } catch (e) {
      return null;
    }
  }

  Future<bool?> isSubjectiveTestUploaded(String? testCode) async {
    try {
      CourseDBHelper.dbPath = await getProductDatabasePath() ?? '';
      CourseDBHelper.dbName =
          '${SessionManager.instance.selectedProduct.productCode}.db';
      var userCode = SessionManager.instance.userModel.userCode;

      return await CourseDBHelper.isSubjectiveTestUploaded(
          testCode: testCode, userCode: userCode);
    } catch (e) {
      return null;
    }
  }

  Future<SubjectiveTestSummaryModel?> getSubjectiveAnswerSummeryVo(
      String? testCode) async {
    try {
      CourseDBHelper.dbPath = await getProductDatabasePath() ?? '';
      CourseDBHelper.dbName =
          '${SessionManager.instance.selectedProduct.productCode}.db';
      var userCode = SessionManager.instance.userModel.userCode;
      return await CourseDBHelper.getSubjectiveAnswerSummeryVo(
          testCode: testCode ?? "", userCode: userCode ?? '');
    } catch (e) {
      return null;
    }
  }

  Future<List<SubjectiveAnswerSheetModel>?> getSubjectiveAnswersheetList(
      String? testCode, String? testTypeCode) async {
    try {
      CourseDBHelper.dbPath = await getProductDatabasePath() ?? '';
      CourseDBHelper.dbName =
          '${SessionManager.instance.selectedProduct.productCode}.db';
      var userCode = SessionManager.instance.userModel.userCode;
      return await CourseDBHelper.getSubjectiveAnswersheetList(
          testCode: testCode ?? "", userCode: userCode ?? '', testTypeCode: "");
    } catch (e) {
      return null;
    }
  }

  Future<bool?> getCorrectedAnswerDetails(
      {SubjectiveTestSummaryModel? testSummary,
      NotificationModel? notification}) async {
    await _testRepository
        .getCorrectSubjectAnswerSheet(testSummary)
        .then((value) {
      if (value.statusCode == 200) {
        return true;
      }
      return false;
    });
  }

  Future<void> getTestSummaryDetails(String? productContentCode) async {
    try {
      CourseDBHelper.dbPath = await getProductDatabasePath() ?? '';
      CourseDBHelper.dbName =
          '${SessionManager.instance.selectedProduct.productCode}.db';
      var userCode = SessionManager.instance.userModel.userCode;
      var strTest = await CourseDBHelper.getTestSummaryDetails(
          productContentCode: productContentCode ?? "",
          userCode: userCode ?? '');
      List<String>? testDataList = strTest?.split(",");
      commit(state.copyWith(
          status: TestListStatus.valid, testDataList: testDataList));
    } catch (e) {
      AppLogger.log(e.toString());
    }
  }
}

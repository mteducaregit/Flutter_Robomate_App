import 'dart:io';

import 'package:path_provider/path_provider.dart';
import 'package:mtcomman/helpers/app_common.dart';
import 'package:mtcomman/helpers/db_helper/test_db_helper.dart';
import 'package:mtcomman/models/notification_model.dart';
import 'package:mtcomman/models/subject_test_summary_model.dart';
import 'package:mtcomman/models/test_model.dart';
import 'package:sqflite/sqflite.dart';

import 'package:mtcomman/helpers/db_helper/course_db_helper.dart';
import 'package:mtcomman/models/product_content_details_model.dart';
import 'package:mtcomman/models/subjective_answer_sheet_model.dart';
import '../../repository/test_repo.dart';
import 'package:mtcomman/utils/session_manager.dart';
import 'package:mtcomman/bloc/base_bloc.dart';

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
      return null;
    }
  }

  Future<List<bool>> checkAvailableTestForTab({required String? chapterCode}) async {
    try {
      final path = await getProductDatabasePath() ?? '';
      final name = '${SessionManager.instance.selectedProduct.productCode}.db';

      CourseDBHelper.dbPath = path;
      CourseDBHelper.dbName = name;

      List<bool> testTabList =
      await CourseDBHelper.getTestTabStatus(chapterCode ?? "");

      commit(state.copyWith(
          status: TestListStatus.valid, testTabList: testTabList));

      if (testTabList.isNotEmpty) {
        await getTestList(
            availableTests: testTabList, chapterCode: chapterCode);
        return testTabList;
      }

      return [];
    } catch (e) {
      return [];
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
                    productContent.testAttemptCount = 1;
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
                    productContent.testAttemptCount = 1;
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
      List<String>? testDataList = strTest.cast<String>();
      commit(state.copyWith(
          status: TestListStatus.valid, testDataList: testDataList));
    } catch (e) {}
  }
}
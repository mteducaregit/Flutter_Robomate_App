import 'dart:io';

import 'package:path_provider/path_provider.dart';
import 'package:robomate/helpers/app_common.dart';
import 'package:sqflite/sqflite.dart';

import '../../helpers/db_helper/course_db_helper.dart';
import '../../models/product_content_details_model.dart';
import '../../models/subjective_answer_sheet_model.dart';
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

  TestListState(
      {this.status = TestListStatus.invalid, this.testTabList, this.testList});

  TestListState copyWith(
      {TestListStatus? status,
      List<bool>? testTabList,
      List<ProductContentDetailModel>? testList}) {
    return TestListState(
        status: status ?? this.status,
        testTabList: testTabList ?? this.testTabList,
        testList: testList ?? this.testList);
  }

  @override
  String toString() {
    return 'TestListState { status: $status }';
  }
}

class TestListBloc extends BaseCubit<TestListState> {
  TestListBloc() : super(initialValue: TestListState());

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

  Future<bool> getTestTabStatus(String? chapterCode) async {
    try {
      CourseDBHelper.dbPath = await getProductDatabasePath() ?? '';
      CourseDBHelper.dbName =
          '${SessionManager.instance.selectedProduct.productCode}.db';
      var testTabList =
          await CourseDBHelper.getTestTabStatus(chapterCode ?? "");

      commit(state.copyWith(
          status: TestListStatus.valid, testTabList: testTabList));
      AppLogger.log("getTestTabStatus true");
      if (testTabList.isNotEmpty) {
        await getTestList(testTabList, chapterCode);
        AppLogger.log("getTestTabStatus true");

        return true;
      }
      AppLogger.log("getTestTabStatus false");

      return false;
    } catch (e) {
      AppLogger.log(" error in getTestTabStatus ${e}");

      return false;
    }
  }

  Future<void> getTestList(List<bool> testTabList, String? _chapterCode) async {
    List<ProductContentDetailModel>? dataList;

    String? batchCode = '0';
    String? centerCode = '0';
    var userCode = SessionManager.instance.userModel.userCode;
    var productCode = SessionManager.instance.selectedProduct.productCode;
    var chapterCode = _chapterCode;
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
      if (testTabList.elementAtOrNull(0) == true) {
        //EOM
        dataList = await CourseDBHelper.getContentChapterWiseTestList(
            userCode: userCode ?? '',
            productCode: productCode ?? '',
            chapterCode: chapterCode ?? '',
            contentTypeCode: "02",
            centerCode: centerCode ?? '',
            batchCode: batchCode ?? '');
      } else if (testTabList.elementAtOrNull(1) == true) {
        //EOL
        dataList = await CourseDBHelper.getContentChapterWiseTestList(
            userCode: userCode ?? '',
            productCode: productCode ?? '',
            chapterCode: chapterCode ?? '',
            contentTypeCode: "04",
            centerCode: centerCode ?? '',
            batchCode: batchCode ?? '');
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
      } else {
        //EOC HOME
        dataList = await CourseDBHelper.getContentChapterWiseTestList(
            userCode: userCode ?? '',
            productCode: productCode ?? '',
            chapterCode: chapterCode ?? '',
            contentTypeCode: "'05','06'",
            centerCode: centerCode ?? '',
            batchCode: batchCode ?? '');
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
}

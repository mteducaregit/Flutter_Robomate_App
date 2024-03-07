import 'package:robomate/helpers/app_common.dart';
import 'package:robomate/models/dynamic_test_tile_model.dart';
import 'package:robomate/storage/roboassess_db_manager.dart';

import '../../models/subject_list_model.dart';
import '../../utils/enums/dynamic_test_filter.dart';
import '../../utils/roboassess_db_table_column.dart';

class TestDBHelper {
  static Future insertDynamicTestTile(TestTileModel testTile) async {
    try {
      RoboAssessDBManager db = await RoboAssessDBManager.getInstance();
      Map<String, dynamic> map = testTile.toJson();
      await db.insert(RoboAssessDBManager.databaseName,
          RoboAssessDBManager.dynamicTestTable, map, false);
    } catch (e) {
      AppLogger.log("error in  insertDynamicTestTile ${e.toString()}");
    }
  }

  static Future<List<SubjectListModel>?> getDynamicSubjectList(
      {productCode, userCode}) async {
    RoboAssessDBManager db = await RoboAssessDBManager.getInstance();
    String query = '''
    SELECT ${RoboAssessDBTableColumn.colDynamicTestSubjectCode}, ${RoboAssessDBTableColumn.colDynamicTestSubjectName}
    FROM ${RoboAssessDBTableColumn.tableDynamicTest}
    WHERE ${RoboAssessDBTableColumn.colDynamicTestProductCode} = '$productCode' AND
          ${RoboAssessDBTableColumn.colDynamicTestIsDeleted} = 0 AND
          ${RoboAssessDBTableColumn.colDynamicTestStudentUserCode} = '$userCode'
    GROUP BY ${RoboAssessDBTableColumn.colDynamicTestSubjectCode};
  ''';
    var subjectList = await db.rawQueryRows(query);
    if (subjectList != null) {
      return List<SubjectListModel>.from(
          subjectList.map((x) => SubjectListModel.fromJson(x)));
    }
    return [];
  }

  static Future<List<TestTileModel>?> getDynamicTestList(
      {userCode,
      subjectCode,
      productCode,
      fromDate,
      toDate,
      category,
      today}) async {
    RoboAssessDBManager db = await RoboAssessDBManager.getInstance();
    String categoryFilter = "";
    if (category.contains(DynamicTestFilter.ALL.getString) ||
        category.isEmpty) {
      categoryFilter = "";
    } else {
      if (category.contains(DynamicTestFilter.ATTEMPTED.getString) &&
          category.contains(DynamicTestFilter.UNATTEMPTED.getString)) {
        categoryFilter = "";
      } else {
        if (category.contains(DynamicTestFilter.ATTEMPTED.getString)) {
          categoryFilter +=
              "${RoboAssessDBTableColumn.colDynamicTestLastAttemptNumber} != 0 AND ";
        } else if (category.contains(DynamicTestFilter.UNATTEMPTED.getString)) {
          categoryFilter +=
              "${RoboAssessDBTableColumn.colDynamicTestLastAttemptNumber} = 0 AND ";
        }
      }

      if (!(category.contains(DynamicTestFilter.OBJECTIVE.toString()) &&
          category.contains(DynamicTestFilter.SUBJECTIVE.toString()))) {
        if (category.contains(DynamicTestFilter.OBJECTIVE.toString())) {
          categoryFilter +=
              "${RoboAssessDBTableColumn.colDynamicTestTestCategoryId} = '4' AND ";
        }
        if (category.contains(DynamicTestFilter.SUBJECTIVE.toString())) {
          categoryFilter +=
              "${RoboAssessDBTableColumn.colDynamicTestTestCategoryId} = '3' AND ";
        }
      }
    }

    String dateFilter = "";
    if (fromDate.isNotEmpty && toDate.isNotEmpty) {
      dateFilter =
          "((TestAssignStartDate between '$fromDate' and '$toDate') OR (TestAssignEndDate between '$fromDate' and '$toDate')) AND ";
    }

    String query =
        "select * from (  select test1.* from (  SELECT * FROM DynamicTestDetails  where TestAssignEndDate >= '$today' and NoOfAttempt <> LastAttemptNumber order by TestAssignEndDate DESC) as test1  union all  select test2.* from (  SELECT * FROM DynamicTestDetails  where TestAssignEndDate >= '$today' and NoOfAttempt = LastAttemptNumber order by TestAssignEndDate DESC) as test2  union all  select test3.* from (  SELECT * FROM DynamicTestDetails   where TestAssignEndDate <= '$today' order by TestAssignStartDate DESC ) as test3)  WHERE $categoryFilter$dateFilter${RoboAssessDBTableColumn.colDynamicTestStudentUserCode} =  '$userCode' AND ${RoboAssessDBTableColumn.colDynamicTestSubjectCode} =  '$subjectCode' AND ${RoboAssessDBTableColumn.colDynamicTestProductCode} =  '$productCode' AND ${RoboAssessDBTableColumn.colDynamicTestIsDeleted} = 0 ";
    var subjectWiseTest = await db.rawQueryRows(query);
    if (subjectWiseTest != null) {
      return List<TestTileModel>.from(
          subjectWiseTest.map((x) => TestTileModel.fromJson(x)));
    }
    return [];
  }
}

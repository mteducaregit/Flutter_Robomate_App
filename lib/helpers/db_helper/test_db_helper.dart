import 'package:robomate/helpers/app_common.dart';
import 'package:robomate/models/dynamic_test_tile_model.dart';
import 'package:robomate/storage/roboassess_db_manager.dart';

import '../../models/subject_list_model.dart';
import '../../utils/enums/dynamic_test_filter.dart';
import '../../utils/roboassess_db_table_column.dart';
import '../../utils/session_manager.dart';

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
    var contentList = await db.rawQueryRows(query);
    if (contentList != null) {
      List<SubjectListModel> subjectList = List<SubjectListModel>.from(
          contentList.map((x) => SubjectListModel.fromJson(x)));
      for (SubjectListModel subject in subjectList) {
        subject.percentage = await getPercentageCovered(
            subjectCode: subject.subjectCode,
            userCode: SessionManager.instance.userModel.userCode);
      }
      return subjectList;
    }
    return [];
  }

  static Future<double> getPercentageCovered(
      {String? subjectCode, String? userCode}) async {
    double percentCount = 0;
    RoboAssessDBManager db = await RoboAssessDBManager.getInstance();

    String query =
        "select  SUM(CASE WHEN c.ContentTypeCode = '01'  or c.ContentTypeCode = '09'   or c.ContentTypeCode = '10'   or c.ContentTypeCode = '11' THEN 1 else 0 end) 'AV Lecture',  SUM( CASE WHEN c.ContentTypeCode = '02'  or c.ContentTypeCode = '04' or c.ContentTypeCode = '05'  or c.ContentTypeCode = '06' or c.ContentTypeCode = '12' THEN 1 else 0 end) 'EOM',  count(s.ProductContentCode) , count(t.ProductContentCode) from ContentStructure  c   left outer join StudentContentActivitySummaryDetails s on c.ProductContentCode = s.ProductContentCode and s.studentusercode = '$userCode' left outer join TestScoreSummaryDetails t on c.ProductContentCode =  t.ProductContentCode  and t.TestTotalMarks is not null  and t.studentusercode = '${userCode ?? ""}' where c.SubjectCode ='${subjectCode ?? ""}' and c.ContentTypeCode in('01','02','04','05','06','09','10','11','12') ";

    final contentList = await db.rawQueryAllRows(query);
    if (contentList?.isNotEmpty == true) {
      var content = contentList?.first;
      int avCount = content?["avCount"];
      int testCount = content?["testCount"];
      int avViwedCount = content?["avViewedCount"];
      int textViewCount = content?["textViewCount"];
      double totalContents = avCount.toDouble() + testCount.toDouble();
      double viewedCount = avViwedCount.toDouble() + textViewCount.toDouble();
      percentCount = (viewedCount / totalContents) * 100;
    }
    return percentCount;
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

import 'package:mtcomman/models/subject_test_summary_model.dart';

class SubjectiveTestDeleteSummaryModel extends SubjectiveTestSummaryModel {
  bool isChecked;
  String? size;
  String? testName;

  SubjectiveTestDeleteSummaryModel({
    this.isChecked = false,
    this.size,
    this.testName,
  });

}



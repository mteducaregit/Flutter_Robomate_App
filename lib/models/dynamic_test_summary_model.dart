class DynamicTestSummaryModel {
  int? onlineStudentAssignmentId;
  int? testId;
  String? testCode;
  String? testName;
  String? onlineAssignTestId;
  String? studentUserCode;
  String? productCode;
  String? testActualDuration;
  String? testTotalMarks;
  String? totalQuestion;
  String? firstAttemptMarks;
  String? lastAttemptMarks;
  String? bestAttemptMarks;
  String? bestAttemptNumber;
  String? noOfAttempt;

  DynamicTestSummaryModel({
     this.onlineStudentAssignmentId,
     this.testId,
     this.testCode,
     this.testName,
     this.onlineAssignTestId,
     this.studentUserCode,
     this.productCode,
     this.testActualDuration,
     this.testTotalMarks,
     this.totalQuestion,
     this.firstAttemptMarks,
     this.lastAttemptMarks,
     this.bestAttemptMarks,
     this.bestAttemptNumber,
     this.noOfAttempt,
  });

  // Factory constructor to convert JSON to Dart object
  factory DynamicTestSummaryModel.fromJson(Map<String, dynamic> json) {
    return DynamicTestSummaryModel(
      onlineStudentAssignmentId: json['onlineStudentAssignmentId'],
      testId: json['testId'],
      testCode: json['testCode'],
      testName: json['testName'],
      onlineAssignTestId: json['onlineAssignTestId'],
      studentUserCode: json['studentUserCode'],
      productCode: json['productCode'],
      testActualDuration: json['testActualDuration'],
      testTotalMarks: json['testTotalMarks'],
      totalQuestion: json['totalQuestion'],
      firstAttemptMarks: json['firstAttemptMarks'],
      lastAttemptMarks: json['lastAttemptMarks'],
      bestAttemptMarks: json['bestAttemptMarks'],
      bestAttemptNumber: json['bestAttemptNumber'],
      noOfAttempt: json['noOfAttempt'],
    );
  }

  // Method to convert Dart object to JSON
  Map<String, dynamic> toJson() {
    return {
      'onlineStudentAssignmentId': onlineStudentAssignmentId,
      'testId': testId,
      'testCode': testCode,
      'testName': testName,
      'onlineAssignTestId': onlineAssignTestId,
      'studentUserCode': studentUserCode,
      'productCode': productCode,
      'testActualDuration': testActualDuration,
      'testTotalMarks': testTotalMarks,
      'totalQuestion': totalQuestion,
      'firstAttemptMarks': firstAttemptMarks,
      'lastAttemptMarks': lastAttemptMarks,
      'bestAttemptMarks': bestAttemptMarks,
      'bestAttemptNumber': bestAttemptNumber,
      'noOfAttempt': noOfAttempt,
    };
  }
}

import 'dynamic_test_Individual_model.dart';

class DynamicTestTileModel {
  List<TestTileModel>? testTile = [];
  DateTime? ludt;
  DynamicTestIndividualModel? individualModel;

  DynamicTestTileModel({this.testTile, this.ludt, this.individualModel});
  factory DynamicTestTileModel.fromJson(Map<String, dynamic> json) =>
      DynamicTestTileModel(
        testTile: json["TestList"] == null
            ? []
            : List<TestTileModel>.from(
                json["TestList"]?.map((x) => TestTileModel.fromJson(x))),
        ludt: json["ludt"] == null ? null : DateTime.parse(json["ludt"]),
      );
}

class TestTileModel {
  int? onlineStudentAssignmentID;
  String? testID;
  String? onlineAssignedTestId;
  String? studentUserCode;
  int? paperTotalDuration;
  String? batchCode;
  String? testAttemptDuration;
  String? paperTotalMarks;
  String? obtainedMarks;
  String? paperTotalQuestion;
  int? skipQuestionCount;
  int? rightAnswerCount;
  int? wrongAnswerCount;
  String? testAttemptDate;
  String? testCompletedDate;
  String? testCode;
  String? testName;
  String? instructions;
  String? subjectCode;
  String? subjectName;
  String? chapterCode;
  String? testAssignStartDate;
  String? startDate;
  String? startTime;
  String? testAssignSEndDate;
  String? endDate;
  String? endTime;
  int? noOfAttempts;
  int? testPaperID;
  String? testCategoryId;
  String? testCategoryCode;
  String? categoryName;
  String? paperCode;
  String? productCode;
  bool? isDemo;
  bool? showFeedback;
  bool? showSolutionImmediate;
  int? appliedTemplate;
  bool? showSolutionAfterTest;
  bool? isTestResume;
  String? onlineStudentAssignmentPaperId;
  bool? isActive;
  bool? isDeleted;
  int? lastAttemptNumber;
  bool? solutionActive;
  String? bestAttempt;
  String? firstAttempt;
  String? lastAttempt;
  bool? isShowEOMR;
  bool? isShowQuestionInSinglePage;
  bool? isRandom;
  bool? isShowDiagnosticReport;
  bool? isShowReport;
  bool? isDownloadQuestions;
  String? testStatus;
  bool? isViewSolution;
  String? viewSolution;
  bool? isViewReport;
  String? viewReport;
  bool? isViewDiagnostic;
  String? viewDiagnostic;
  bool? isEmailDiagnostic;
  String? emailDiagnostic;
  bool? isDownloadDiagnostic;
  String? downloadDiagnostic;

  TestTileModel(
      {this.onlineStudentAssignmentID,
      this.testID,
      this.onlineAssignedTestId,
      this.studentUserCode,
      this.paperTotalDuration,
      this.batchCode,
      this.testAttemptDuration,
      this.paperTotalMarks,
      this.obtainedMarks,
      this.paperTotalQuestion,
      this.skipQuestionCount,
      this.rightAnswerCount,
      this.wrongAnswerCount,
      this.testAttemptDate,
      this.testCompletedDate,
      this.testCode,
      this.testName,
      this.instructions,
      this.subjectCode,
      this.subjectName,
      this.chapterCode,
      this.testAssignStartDate,
      this.startDate,
      this.startTime,
      this.testAssignSEndDate,
      this.endDate,
      this.endTime,
      this.noOfAttempts,
      this.testPaperID,
      this.testCategoryId,
      this.testCategoryCode,
      this.categoryName,
      this.paperCode,
      this.productCode,
      this.isDemo,
      this.showFeedback,
      this.showSolutionImmediate,
      this.appliedTemplate,
      this.showSolutionAfterTest,
      this.isTestResume,
      this.onlineStudentAssignmentPaperId,
      this.isActive,
      this.isDeleted,
      this.lastAttemptNumber,
      this.solutionActive,
      this.bestAttempt,
      this.firstAttempt,
      this.lastAttempt,
      this.isShowEOMR,
      this.isShowQuestionInSinglePage,
      this.isRandom,
      this.isShowDiagnosticReport,
      this.isShowReport,
      this.isDownloadQuestions,
      this.testStatus,
      this.isViewSolution,
      this.viewSolution,
      this.isViewReport,
      this.viewReport,
      this.isViewDiagnostic,
      this.viewDiagnostic,
      this.isEmailDiagnostic,
      this.emailDiagnostic,
      this.isDownloadDiagnostic,
      this.downloadDiagnostic});

  factory TestTileModel.fromJson(Map<String, dynamic> json) {
    return TestTileModel(
        onlineStudentAssignmentID: json['OnlineStudentAssignmentId'],
        testID: json['TestId'].toString(),
        onlineAssignedTestId: json['OnlineAssignTestId'].toString(),
        studentUserCode: json['StudentUserCode'].toString(),
        paperTotalDuration: json['TestActualDuration'] ~/ 60,
        batchCode: json['BatchCode'],
        testAttemptDuration: json['TestAttemptedDuration'].toString(),
        paperTotalMarks: json['TestTotalMarks'].toString(),
        obtainedMarks: json['MarksObtained'].toString(),
        paperTotalQuestion: json['TotalQuestion'].toString(),
        skipQuestionCount: json['SkipQuestionCount'],
        rightAnswerCount: json['RightAnswerCount'],
        wrongAnswerCount: json['IncorrectAnswerCount'],
        testAttemptDate: json['TestAttemptedDate'],
        testCompletedDate: json['TestCompletedDate'],
        testCode: json['TestCode'],
        testName: json['TestName'],
        instructions: json['AssignTestDescription'],
        subjectCode: json['SubjectCode'],
        subjectName: json['SubjectName'] ?? 'Others',
        chapterCode: json['ChapterCode'],
        testAssignStartDate: json['TestAssignStartDate'],
        startDate: json['StartDate'],
        startTime: json['Starttime'],
        testAssignSEndDate: json['TestAssignEndDate'],
        endDate: json['EndDate'],
        endTime: json['Endtime'],
        noOfAttempts: json['NoOfAttempt'],
        testPaperID: json['TestPaperId'],
        testCategoryId: json['TestCategoryId'].toString(),
        testCategoryCode: json.containsKey("TestCategoryCode")
            ? json["TestCategoryCode"]
            : json['TestCategoryId'].toString(),
        categoryName: json['TestCategoryName'],
        paperCode: json['PaperId'].toString(),
        productCode: json['ProductCode'],
        isDemo: json['IsDemo'],
        showFeedback: json['IsShowFeedback'],
        showSolutionImmediate: json['IsShowSolutionImmediate'],
        appliedTemplate: json['AppliedTemplate'],
        showSolutionAfterTest: json['IsShowSolutionAfterTest'],
        isTestResume: json['IsTestResume'],
        onlineStudentAssignmentPaperId:
            (json['OnlineStudentAssignmentPaperId']).toString(),
        isActive: json['Active'] == 1,
        isDeleted: json['IsDeleted'] == 1,
        lastAttemptNumber: json['LastAttemptNumber'],
        solutionActive: json['SolutionActive'] == 1,
        bestAttempt: (json['BestAttempt']).toString(),
        firstAttempt: (json['FirstAttempt']).toString(),
        lastAttempt: (json['LastAttempt']).toString(),
        isShowEOMR: json['IsShowEOMR'],
        isShowQuestionInSinglePage: json['IsShowQuestionInSinglePage'],
        isRandom: json['IsQuestionRandomization'],
        isShowDiagnosticReport: json['IsShowDiagnosticReport'],
        isShowReport: json['IsShowReport'],
        isDownloadQuestions: json["IsDownloadQuestions"],
        testStatus: json["TestStatus"],
        isViewSolution: json["IsViewSolution"],
        viewSolution: json["ViewSolution"],
        isViewReport: json["IsViewReport"],
        viewReport: json["ViewReport"],
        isViewDiagnostic: json["IsViewDiagnostic"],
        viewDiagnostic: json["ViewDiagnostic"],
        isEmailDiagnostic: json["IsEmailDiagnostic"],
        emailDiagnostic: json["EmailDiagnostic"],
        isDownloadDiagnostic: json["IsDownloadDiagnostic"],
        downloadDiagnostic: json["DownloadDiagnostic"]);
  }

  factory TestTileModel.fromMap(Map<String, dynamic> json) {
    return TestTileModel(
        onlineStudentAssignmentID: json['OnlineStudentAssignmentId'],
        testID: json['TestId'].toString(),
        onlineAssignedTestId: json['OnlineAssignTestId'].toString(),
        studentUserCode: json['StudentUserCode'].toString(),
        paperTotalDuration: json['TestActualDuration'],
        batchCode: json['BatchCode'],
        testAttemptDuration: json['TestAttemptedDuration'].toString(),
        paperTotalMarks: json['TestTotalMarks'].toString(),
        obtainedMarks: json['MarksObtained'].toString(),
        paperTotalQuestion: json['TotalQuestion'].toString(),
        skipQuestionCount: json['SkipQuestionCount'],
        rightAnswerCount: json['RightAnswerCount'],
        wrongAnswerCount: json['IncorrectAnswerCount'],
        testAttemptDate: json['TestAttemptedDate'],
        testCompletedDate: json['TestCompletedDate'],
        testCode: json['TestCode'],
        testName: json['TestName'],
        instructions: json['AssignTestDescription'],
        subjectCode: json['SubjectCode'],
        subjectName: json['SubjectName'] ?? 'Others',
        chapterCode: json['ChapterCode'],
        testAssignStartDate: json['TestAssignStartDate'],
        startDate: json['StartDate'],
        startTime: json['Starttime'],
        testAssignSEndDate: json['TestAssignEndDate'],
        endDate: json['EndDate'],
        endTime: json['Endtime'],
        noOfAttempts: int.tryParse(json['NoOfAttempt']),
        testPaperID: int.tryParse(json['TestPaperId']),
        testCategoryId: json['TestCategoryId'].toString(),
        testCategoryCode: json.containsKey("TestCategoryCode")
            ? json["TestCategoryCode"]
            : json['TestCategoryId'].toString(),
        categoryName: json['TestCategoryName'],
        paperCode: json['PaperId'].toString(),
        productCode: json['ProductCode'],
        isDemo: json['IsDemo'] == 1,
        showFeedback: json['IsShowFeedback'] == 1,
        showSolutionImmediate: json['IsShowSolutionImmediate'] == 1,
        appliedTemplate: int.tryParse(json['AppliedTemplate']),
        showSolutionAfterTest: json['IsShowSolutionAfterTest'] == 1,
        isTestResume: json['IsTestResume'] == 1,
        onlineStudentAssignmentPaperId:
            (json['OnlineStudentAssignmentPaperId']).toString(),
        isActive: json['Active'] == 1,
        isDeleted: json['IsDeleted'] == 1,
        lastAttemptNumber: json['LastAttemptNumber'],
        solutionActive: json['SolutionActive'] == 1,
        bestAttempt: (json['Bestattempt']).toString(),
        firstAttempt: (json['Firstattempt']).toString(),
        lastAttempt: (json['Lastattempt']).toString(),
        isShowEOMR: json['IsShowEOMR'] == 1,
        isShowQuestionInSinglePage: json['IsShowQuestionInSinglePage'] == 1,
        isRandom: json['IsQuestionRandomization'] == 1,
        isShowDiagnosticReport: json['IsShowDiagnosticReport'] == 1,
        isShowReport: json['IsShowReport'] == 1,
        isDownloadQuestions: json["IsDownloadQuestions"] == 1,
        testStatus: json["TestStatus"],
        isViewSolution: json["IsViewSolution"] == 1,
        viewSolution: json["ViewSolution"],
        isViewReport: json["IsViewReport"] == 1,
        viewReport: json["ViewReport"],
        isViewDiagnostic: json["IsViewDiagnostic"] == 1,
        viewDiagnostic: json["ViewDiagnostic"],
        isEmailDiagnostic: json["IsEmailDiagnostic"] == 1,
        emailDiagnostic: json["EmailDiagnostic"],
        isDownloadDiagnostic: json["IsDownloadDiagnostic"] == 1,
        downloadDiagnostic: json["DownloadDiagnostic"]);
  }

  Map<String, dynamic> toJson() {
    return {
      'OnlineStudentAssignmentId': onlineStudentAssignmentID,
      'TestId': testID,
      'OnlineAssignTestId': onlineAssignedTestId,
      'StudentUserCode': studentUserCode,
      'TestActualDuration': paperTotalDuration! * 60,
      'BatchCode': batchCode,
      'TestAttemptedDuration': testAttemptDuration,
      'TestTotalMarks': paperTotalMarks.toString(),
      'MarksObtained': obtainedMarks,
      'TotalQuestion': paperTotalQuestion,
      'SkipQuestionCount': skipQuestionCount,
      'RightAnswerCount': rightAnswerCount,
      'IncorrectAnswerCount': wrongAnswerCount,
      'TestAttemptedDate': testAttemptDate,
      'TestCompletedDate': testCompletedDate,
      'TestCode': testCode,
      'TestName': testName,
      'AssignTestDescription': instructions,
      'SubjectCode': subjectCode,
      'SubjectName': subjectName,
      'ChapterCode': chapterCode,
      'TestAssignStartDate': testAssignStartDate,
      'StartDate': startDate,
      'Starttime': startTime,
      'TestAssignEndDate': testAssignSEndDate,
      'EndDate': endDate,
      'Endtime': endTime,
      'NoOfAttempt': noOfAttempts,
      'TestPaperId': testPaperID,
      'TestCategoryId': testCategoryId,
      'TestCategoryCode': testCategoryCode,
      'PaperId': paperCode,
      'ProductCode': productCode,
      'IsDemo': isDemo,
      'IsShowFeedback': showFeedback,
      'IsShowSolutionImmediate': showSolutionImmediate,
      'AppliedTemplate': appliedTemplate,
      'IsShowSolutionAfterTest': showSolutionAfterTest,
      'IsTestResume': isTestResume,
      'OnlineStudentAssignmentPaperId': onlineStudentAssignmentPaperId,
      'Active': isActive! ? 1 : 0,
      'IsDeleted': isDeleted! ? 1 : 0,
      'LastAttemptNumber': lastAttemptNumber,
      'SolutionActive': solutionActive! ? 1 : 0,
      'BestAttempt': bestAttempt,
      'FirstAttempt': firstAttempt,
      'LastAttempt': lastAttempt,
      'IsShowEOMR': isShowEOMR,
      'IsShowQuestionInSinglePage': isShowQuestionInSinglePage,
      'IsQuestionRandomization': isRandom,
      'IsShowDiagnosticReport': isShowDiagnosticReport,
      'IsShowReport': isShowReport,
      'IsDownloadQuestions': isDownloadQuestions,
      'TestStatus': testStatus,
      'IsViewSolution': isViewSolution,
      "ViewSolution": viewSolution,
      "IsViewReport": isViewReport,
      "ViewReport": viewReport,
      "IsViewDiagnostic": isViewDiagnostic,
      "ViewDiagnostic": viewDiagnostic,
      "IsEmailDiagnostic": isEmailDiagnostic,
      "EmailDiagnostic": emailDiagnostic,
      "IsDownloadDiagnostic": isDownloadDiagnostic,
      "DownloadDiagnostic": downloadDiagnostic
    };
  }

  Map<String, dynamic> toDBJson() {
    return {
      'OnlineStudentAssignmentId': onlineStudentAssignmentID,
      'TestId': testID,
      'OnlineAssignTestId': onlineAssignedTestId,
      'StudentUserCode': studentUserCode,
      'TestActualDuration': paperTotalDuration! * 60,
      'BatchCode': batchCode,
      'TestAttemptedDuration': testAttemptDuration,
      'TestTotalMarks': paperTotalMarks.toString(),
      'MarksObtained': obtainedMarks,
      'TotalQuestion': paperTotalQuestion,
      'SkipQuestionCount': skipQuestionCount,
      'RightAnswerCount': rightAnswerCount,
      'IncorrectAnswerCount': wrongAnswerCount,
      'TestAttemptedDate': testAttemptDate,
      'TestCompletedDate': testCompletedDate,
      'TestCode': testCode,
      'TestName': testName,
      'AssignTestDescription': instructions,
      'SubjectCode': subjectCode,
      'SubjectName': subjectName,
      'ChapterCode': chapterCode,
      'TestAssignStartDate': testAssignStartDate,
      'StartDate': startDate,
      'Starttime': startTime,
      'TestAssignEndDate': testAssignSEndDate,
      'EndDate': endDate,
      'Endtime': endTime,
      'NoOfAttempt': noOfAttempts,
      'TestPaperId': testPaperID,
      'TestCategoryId': testCategoryId,
      'TestCategoryCode': testCategoryCode,
      'PaperId': paperCode,
      'ProductCode': productCode,
      'IsDemo': isDemo == true ? 1 : 0,
      'IsShowFeedback': showFeedback == true ? 1 : 0,
      'IsShowSolutionImmediate': showSolutionImmediate == true ? 1 : 0,
      'AppliedTemplate': appliedTemplate,
      'IsShowSolutionAfterTest': showSolutionAfterTest == true ? 1 : 0,
      'IsTestResume': isTestResume == true ? 1 : 0,
      'OnlineStudentAssignmentPaperId': onlineStudentAssignmentPaperId,
      'Active': isActive == true ? 1 : 0,
      'IsDeleted': isDeleted == true ? 1 : 0,
      'LastAttemptNumber': lastAttemptNumber,
      'SolutionActive': solutionActive! ? 1 : 0,
      'BestAttempt': bestAttempt,
      'FirstAttempt': firstAttempt,
      'LastAttempt': lastAttempt,
      'IsShowEOMR': isShowEOMR == true ? 1 : 0,
      'IsShowQuestionInSinglePage': isShowQuestionInSinglePage == true ? 1 : 0,
      'IsQuestionRandomization': isRandom == true ? 1 : 0,
      'IsShowDiagnosticReport': isShowDiagnosticReport == true ? 1 : 0,
      'IsShowReport': isShowReport == true ? 1 : 0,
      'IsDownloadQuestions': isDownloadQuestions == true ? 1 : 0,
      'TestStatus': testStatus,
      'IsViewSolution': isViewSolution == true ? 1 : 0,
      "ViewSolution": viewSolution,
      "IsViewReport": isViewReport == true ? 1 : 0,
      "ViewReport": viewReport,
      "IsViewDiagnostic": isViewDiagnostic == true ? 1 : 0,
      "ViewDiagnostic": viewDiagnostic,
      "IsEmailDiagnostic": isEmailDiagnostic == true ? 1 : 0,
      "EmailDiagnostic": emailDiagnostic,
      "IsDownloadDiagnostic": isDownloadDiagnostic == true ? 1 : 0,
      "DownloadDiagnostic": downloadDiagnostic
    };
  }
}

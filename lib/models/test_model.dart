import 'package:robomate/models/question_model.dart';

class TestModel {
  String? studentUserCode;
  String? centerCode;
  String? batchCode;
  String? productCode;
  String? productContentCode;
  String? testAttemptDuration;
  String? testAttemptDate;
  int? skipQuestionCount;
  int? rightAnswerCount;
  int? wrongAnswerCount;
  double? obtainedMarks;
  double? percentage;
  String? timeTableId;
  String? testCode;
  String? testName;
  String? testTypeCode;
  String? testTypeName;
  String? testCategoryCode;
  String? difficultyLevel;
  String? testDirections;
  String? startDate;
  String? endDate;
  String? paperCode;
  String? paperName;
  String? pMarksOnRightAnswer;
  int? paperTotalDuration;
  String? paperTotalQuestion;
  String? paperTotalMarks;
  String? instructions;
  String? paperQuestionCode;
  String? pQMarks;
  String? atEndOfTestS;
  String? subjectiveTestHtml;
  bool? isTextSolution;
  bool? isAVSolution;
  bool? isPPTSolution;
  String? updatedOn;
  List<QuestionModel>? questionList;
  List<QuestionModel>? questionFirstAttemptList;
  List<QuestionModel>? questionLastAttemptList;
  bool? isQuestionUpdate;

  TestModel({
    this.studentUserCode,
    this.centerCode,
    this.batchCode,
    this.productCode,
    this.productContentCode,
    this.testAttemptDuration,
    this.testAttemptDate,
    this.skipQuestionCount,
    this.rightAnswerCount,
    this.wrongAnswerCount,
    this.obtainedMarks,
    this.percentage,
    this.timeTableId,
    this.testCode,
    this.testName,
    this.testTypeCode,
    this.testTypeName,
    this.testCategoryCode,
    this.difficultyLevel,
    this.testDirections,
    this.startDate,
    this.endDate,
    this.paperCode,
    this.paperName,
    this.pMarksOnRightAnswer,
    this.paperTotalDuration,
    this.paperTotalQuestion,
    this.paperTotalMarks,
    this.instructions,
    this.paperQuestionCode,
    this.pQMarks,
    this.atEndOfTestS,
    this.subjectiveTestHtml,
    this.isTextSolution,
    this.isAVSolution,
    this.isPPTSolution,
    this.updatedOn,
    this.questionList,
    this.questionFirstAttemptList,
    this.questionLastAttemptList,
    this.isQuestionUpdate,
  });

  factory TestModel.fromJson(Map<String, dynamic> json) {
    return TestModel(
      studentUserCode: json['studentUserCode'],
      centerCode: json['centerCode'],
      batchCode: json['batchCode'],
      productCode: json['productCode'],
      productContentCode: json['productContentCode'],
      testAttemptDuration: json['testAttemptDuration'],
      testAttemptDate: json['testAttemptDate'],
      skipQuestionCount: json['skipQuestionCount'],
      rightAnswerCount: json['rightAnswerCount'],
      wrongAnswerCount: json['wrongAnswerCount'],
      obtainedMarks: json['obtainedMarks'],
      percentage: json['percentage'],
      timeTableId: json['timeTableId'],
      testCode: json['testCode'],
      testName: json['testName'],
      testTypeCode: json['testTypeCode'],
      testTypeName: json['testTypeName'],
      testCategoryCode: json['testCategoryCode'],
      difficultyLevel: json['difficultyLevel'],
      testDirections: json['testDirections'],
      startDate: json['startDate'],
      endDate: json['endDate'],
      paperCode: json['paperCode'],
      paperName: json['paperName'],
      pMarksOnRightAnswer: json['pMarksOnRightAnswer'],
      paperTotalDuration: json['paperTotalDuration'],
      paperTotalQuestion: json['paperTotalQuestion'],
      paperTotalMarks: json['paperTotalMarks'],
      instructions: json['instructions'],
      paperQuestionCode: json['PaperQuestionCode'],
      pQMarks: json['pQMarks'],
      atEndOfTestS: json['atEndOfTestS'],
      subjectiveTestHtml: json['subjectiveTestHtml'],
      isTextSolution: json['isTextSolution'],
      isAVSolution: json['isAVSolution'],
      isPPTSolution: json['isPPTSolution'],
      updatedOn: json['updatedOn'],
      questionList: (json['questionList'] as List<dynamic>?)
          ?.map((e) => QuestionModel.fromJson(e))
          .toList(),
      questionFirstAttemptList:
      (json['questionFirstAttemptList'] as List<dynamic>?)
          ?.map((e) => QuestionModel.fromJson(e))
          .toList(),
      questionLastAttemptList:
      (json['questionLastAttemptList'] as List<dynamic>?)
          ?.map((e) => QuestionModel.fromJson(e))
          .toList(),
      isQuestionUpdate: json['isQuestionUpdate'],
    );
  }
  factory TestModel.fromMap(Map<String, dynamic> json) {
    return TestModel(
      studentUserCode: json['StudentUserCode'],
      centerCode: json['CenterCode'],
      batchCode: json['BatchCode'],
      productCode: json['ProductCode'],
      productContentCode: json['ProductContentCode'],
      testAttemptDuration: json['TestAttemptDuration'],
      testAttemptDate: json['TestAttemptDate'],
      skipQuestionCount: json['SkipQuestionCount'],
      rightAnswerCount: json['RightAnswerCount'],
      wrongAnswerCount: json['WrongAnswerCount'],
      obtainedMarks: json['ObtainedMarks'],
      percentage: json['Percentage'],
      timeTableId: json['TimeTableId'],
      testCode: json['TestCode'],
      testName: json['TestName'],
      testTypeCode: json['TestTypeCode'],
      testTypeName: json['TestTypeName'],
      testCategoryCode: json['TestCategoryCode'],
      difficultyLevel: json['DifficultyLevel'],
      testDirections: json['TestDirections'],
      startDate: json['StartDate'],
      endDate: json['EndDate'],
      paperCode: json['PaperCode'],
      paperName: json['PaperName'],
      pMarksOnRightAnswer: json['PMarksOnRightAnswer'],
      paperTotalDuration: json['PaperTotalDuration'],
      paperTotalQuestion: json['PaperTotalQuestion'],
      paperTotalMarks: json['PaperTotalMarks'],
      instructions: json['Instructions'],
      paperQuestionCode: json['PaperQuestionCode'],
      pQMarks: json['PQMarks'],
      atEndOfTestS: json['AtEndOfTestS'],
      subjectiveTestHtml: json['SubjectiveTestHtml'],
      isTextSolution: json['IsTextSolution'],
      isAVSolution: json['IsAVSolution'],
      isPPTSolution: json['IsPPTSolution'],
      updatedOn: json['UpdatedOn'],
      questionList: (json['QuestionList'] as List<dynamic>?)
          ?.map((e) => QuestionModel.fromJson(e))
          .toList(),
      questionFirstAttemptList:
      (json['QuestionFirstAttemptList'] as List<dynamic>?)
          ?.map((e) => QuestionModel.fromJson(e))
          .toList(),
      questionLastAttemptList:
      (json['QuestionLastAttemptList'] as List<dynamic>?)
          ?.map((e) => QuestionModel.fromJson(e))
          .toList(),
      isQuestionUpdate: json['QuestionUpdate'] == "1" ? true : false,
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'StudentUserCode': studentUserCode,
      'CenterCode': centerCode,
      'BatchCode': batchCode,
      'ProductCode': productCode,
      'ProductContentCode': productContentCode,
      'TestAttemptDuration': testAttemptDuration,
      'TestAttemptDate': testAttemptDate,
      'SkipQuestionCount': skipQuestionCount,
      'RightAnswerCount': rightAnswerCount,
      'WrongAnswerCount': wrongAnswerCount,
      'ObtainedMarks': obtainedMarks,
      'Percentage': percentage,
      'TimeTableId': timeTableId,
      'TestCode': testCode,
      'TestName': testName,
      'TestTypeCode': testTypeCode,
      'TestTypeName': testTypeName,
      'TestCategoryCode': testCategoryCode,
      'DifficultyLevel': difficultyLevel,
      'TestDirections': testDirections,
      'StartDate': startDate,
      'EndDate': endDate,
      'PaperCode': paperCode,
      'PaperName': paperName,
      'PMarksOnRightAnswer': pMarksOnRightAnswer,
      'PaperTotalDuration': paperTotalDuration,
      'PaperTotalQuestion': paperTotalQuestion,
      'PaperTotalMarks': paperTotalMarks,
      'Instructions': instructions,
      'PaperQuestionCode': paperQuestionCode,
      'PQMarks': pQMarks,
      'AtEndOfTestS': atEndOfTestS,
      'SubjectiveTestHtml': subjectiveTestHtml,
      'IsTextSolution': isTextSolution,
      'IsAVSolution': isAVSolution,
      'IsPPTSolution': isPPTSolution,
      'UpdatedOn': updatedOn,
      'QuestionList': questionList?.map((e) => e.toJson()).toList(),
      'QuestionFirstAttemptList':
      questionFirstAttemptList?.map((e) => e.toJson()).toList(),
      'QuestionLastAttemptList':
      questionLastAttemptList?.map((e) => e.toJson()).toList(),
      'TestUpdateStatus': isQuestionUpdate == true ? "1" : "0",
    };
  }
  Map<String, dynamic> toTestScoreIndividualDetailsJson(String id) {
    return {
      'TestScoreIndividualDetailsId': id,
      'TestTypeCode': testTypeCode,
      'StudentUserCode': studentUserCode,
      'CenterCode': centerCode,
      'BatchCode': batchCode,
      'ProductCode': productCode,
      'ProductContentCode': productContentCode,
      'TestCode': testCode,
      'TestActualDuration': paperTotalDuration,
      'TestAttemptedDuration': testAttemptDuration,
      'TestTotalMarks': paperTotalMarks,
      'MarksObtained': obtainedMarks,
      'TotalQuestion': paperTotalQuestion,
      'SkipQuestionCount': skipQuestionCount,
      'RightAnswerCount': rightAnswerCount,
      'WrongAnswerCount': wrongAnswerCount,
      'Percentage': percentage,
      'AttemptedTestDate': testAttemptDate,
      'IsSync': 0,
    };
  }

  Map<String, dynamic> toTestScoreSummaryDetailsJsonForFirstTime(String id) {
    return {
      'TestScoreSummaryDetailsId': id,
      'TestTypeCode': testTypeCode,
      'StudentUserCode': studentUserCode,
      'CenterCode': centerCode,
      'BatchCode': batchCode,
      'ProductCode': productCode,
      'ProductContentCode': productContentCode,
      'TestCode': testCode,
      'TestActualDuration': paperTotalDuration,
      'TestTotalAttemptedDuration': testAttemptDuration,
      'TestTotalMarks': paperTotalMarks,
      'TotalMarksObtained': obtainedMarks,
      'TestAttemptedCount': 1,
      'TestTotalQuestion': paperTotalQuestion,
      'TotalSkipQuestionCount': skipQuestionCount,
      'TotalRightAnswerCount': rightAnswerCount,
      'TotalWrongAnswerCount': wrongAnswerCount,
      'TestBestScoreObtained': obtainedMarks, // Assuming best score is current score
      'FirstAttemptMarksObtained': obtainedMarks,
      'TestRank': null, // Assuming rank is not calculated yet
      'TestRankBatch': null, // Assuming batch rank is not calculated yet
      'TestRankCenter': null, // Assuming center rank is not calculated yet
      'TestRankAllCenter': null, // Assuming all center rank is not calculated yet
      'FirstTestScoreIndividualDetailsId': id,
      'IsSolutionViewed': isTextSolution == true || isAVSolution == true || isPPTSolution == true ? 1 : 0,
      'TestStatus': null, // Assuming test status is not set yet
      'SolutionStatus': null, // Assuming solution status is not set yet
      'IsSync': 0,
      'TimeTableId': timeTableId,

    };
  }

  Map<String, dynamic> toUpdateTestScoreSummaryDetailsJson(String id, String attemptCount, String bestScore) {
    return {
      'TestTotalAttemptedDuration': testAttemptDuration,
      'TotalMarksObtained': obtainedMarks,
      'TestBestScoreObtained': bestScore,
      'TestAttemptedCount': attemptCount,
      'TotalSkipQuestionCount': skipQuestionCount,
      'TotalRightAnswerCount': rightAnswerCount,
      'TotalWrongAnswerCount': wrongAnswerCount,
      'LastTestScoreIndividualDetailsId': id,
      // 'FirstTestScoreIndividualDetailsId': id,
      'TimeTableId': timeTableId,
      'BatchCode': batchCode,
    };
  }
}
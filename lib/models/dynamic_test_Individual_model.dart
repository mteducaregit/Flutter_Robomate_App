class DynamicTestIndividualModel {
  String? deviceUniqueID;
  int? onlineStudentAssignmentID;
  String? onlineStudentAssignmentPaperID;
  int? testPaperId;
  int? paperQuestionId;
  int? attemptNumber;
  double? totalMarks;
  double? marksObtained;
  int? totalQuestion;
  int? skipQuestionCount;
  int? rightAnswerCount;
  int? wrongAnswerCount;
  String? attemptedDate;
  String? completedDate;
  bool? isSolutionViewed;
  bool? isTestSubmitted;
  int? testTime;
  int? totalTimeConsume;
  bool? isStartedByUser = false;
  bool? isSynced = false;
  bool? isAutoSubmitted = false;
  bool? isForcefulSubmit = false;
  bool? isShowQuestionInSinglePage = false;
  String? randomSequence;

  DynamicTestIndividualModel({
     this.deviceUniqueID,
     this.onlineStudentAssignmentID,
     this.onlineStudentAssignmentPaperID,
     this.testPaperId,
    this.paperQuestionId,
     this.attemptNumber,
     this.totalMarks,
     this.marksObtained,
     this.totalQuestion,
     this.skipQuestionCount,
     this.rightAnswerCount,
     this.wrongAnswerCount,
     this.attemptedDate,
     this.completedDate,
     this.isSolutionViewed,
     this.isTestSubmitted,
     this.testTime,
     this.totalTimeConsume,
    this.isStartedByUser = false,
    this.isSynced = false,
    this.isAutoSubmitted = false,
    this.isForcefulSubmit = false,
    this.isShowQuestionInSinglePage = false,
     this.randomSequence,
  });

  factory DynamicTestIndividualModel.fromJson(Map<String?, dynamic> json) {
    return DynamicTestIndividualModel(
      deviceUniqueID: json['deviceUniqueID'],
      paperQuestionId:json.containsKey("PaperQuestionID")?json["PaperQuestionID"]:null,
      onlineStudentAssignmentID: json['onlineStudentAssignmentID'],
      onlineStudentAssignmentPaperID: json['onlineStudentAssignmentPaperID'],
      testPaperId: json['testPaperId'],
      attemptNumber: json['attemptNumber'],
      totalMarks: json['totalMarks'].todouble(),
      marksObtained: json['marksObtained'].todouble(),
      totalQuestion: json['totalQuestion'],
      skipQuestionCount: json['skipQuestionCount'],
      rightAnswerCount: json['rightAnswerCount'],
      wrongAnswerCount: json['wrongAnswerCount'],
      attemptedDate: json['attemptedDate'],
      completedDate: json['completedDate'],
      isSolutionViewed: json['isSolutionViewed'],
      isTestSubmitted: json['isTestSubmitted'],
      testTime: json['testTime'],
      totalTimeConsume: json['totalTimeConsume'],
      isStartedByUser: json['isStartedByUser'] ?? false,
      isSynced: json['isSynced'] ?? false,
      isAutoSubmitted: json['isAutoSubmitted'] ?? false,
      isForcefulSubmit: json['isForcefulSubmit'] ?? false,
      isShowQuestionInSinglePage: json['isShowQuestionInSinglePage'] ?? false,
      randomSequence: json['randomSequence'],
    );
  }

  Map<String?, dynamic> toJson() {
    return {
      'deviceUniqueID': deviceUniqueID,
      'onlineStudentAssignmentID': onlineStudentAssignmentID,
      'onlineStudentAssignmentPaperID': onlineStudentAssignmentPaperID,
      'testPaperId': testPaperId,
      'attemptNumber': attemptNumber,
      'totalMarks': totalMarks,
      'marksObtained': marksObtained,
      'totalQuestion': totalQuestion,
      'skipQuestionCount': skipQuestionCount,
      'rightAnswerCount': rightAnswerCount,
      'wrongAnswerCount': wrongAnswerCount,
      'attemptedDate': attemptedDate,
      'completedDate': completedDate,
      'isSolutionViewed': isSolutionViewed,
      'isTestSubmitted': isTestSubmitted,
      'testTime': testTime,
      'totalTimeConsume': totalTimeConsume,
      'isStartedByUser': isStartedByUser,
      'isSynced': isSynced,
      'isAutoSubmitted': isAutoSubmitted,
      'isForcefulSubmit': isForcefulSubmit,
      'isShowQuestionInSinglePage': isShowQuestionInSinglePage,
      'randomSequence': randomSequence,
    };
  }
}

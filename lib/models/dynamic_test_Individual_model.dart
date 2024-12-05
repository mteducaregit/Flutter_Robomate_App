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
      deviceUniqueID:json.containsKey('deviceUniqueID') ? json['deviceUniqueID'] :json['DeviceUniqueID'],
      paperQuestionId:json.containsKey("PaperQuestionID")?json["PaperQuestionID"]:null,
      onlineStudentAssignmentID:  json.containsKey('OnlineStudentAssignmentId') ? json['OnlineStudentAssignmentId']:json['onlineStudentAssignmentID'],
      onlineStudentAssignmentPaperID:json.containsKey('OnlineStudentAssignmentPaperId') ? json['OnlineStudentAssignmentPaperId']:  json['onlineStudentAssignmentPaperID'],
      testPaperId: json.containsKey('TestPaperId')? int.tryParse( json['TestPaperId']) : json['testPaperId'],
      attemptNumber:json.containsKey('AttemptNumber')? json['AttemptNumber'] : json['attemptNumber'] ,
      totalMarks:  json.containsKey('TotalMarks') ?double.tryParse( json['TotalMarks']) :double.tryParse( json['totalMarks']),
      marksObtained:json.containsKey('MarksObtained') ?double.tryParse(  json['MarksObtained']):double.tryParse(  json['marksObtained']),
      totalQuestion: json.containsKey('TotalMarks') ? int.tryParse( json['TotalMarks']) :int.tryParse(  json['totalQuestion']),
      skipQuestionCount: json.containsKey('SkipQuestionCount') ? int.tryParse( json['SkipQuestionCount']) :int.tryParse( json['skipQuestionCount']),
      rightAnswerCount:json.containsKey('RightAnswerCount') ? int.tryParse( json['RightAnswerCount']) : int.tryParse( json['rightAnswerCount']),
      wrongAnswerCount: json.containsKey('WrongAnswerCount') ?int.tryParse(  json['WrongAnswerCount']) : int.tryParse(  json['wrongAnswerCount']),
      attemptedDate: json.containsKey('AttemptedDate') ? json['AttemptedDate']  :  json['attemptedDate'],
      completedDate: json.containsKey('CompletedDate') ? json['CompletedDate']  : json['completedDate'],
      isSolutionViewed: json.containsKey('IsSolutionViewed') ? int.tryParse( json['IsSolutionViewed'])==1?true :false  :  int.tryParse( json['isSolutionViewed'])==1?true :false ,
      isTestSubmitted: json.containsKey('IsTestSubmitted') ? json['IsTestSubmitted'] ==1?true:false  : json['isTestSubmitted']==1?true:false,
      testTime: json.containsKey('TestTime') ?  int.tryParse(json['TestTime'])  : int.tryParse( json['testTime']),
      totalTimeConsume: json.containsKey('TotalTimeConsume') ?  int.tryParse(json['TotalTimeConsume'] ) :  int.tryParse(json['totalTimeConsume']),
      isStartedByUser:json.containsKey('IsStarted') ? json['IsStarted'] ==1 ? true : false : json['isStartedByUser'] ==1 ? true :false,
      isSynced:json.containsKey('IsSync') ?  json['IsSync']==1 ? true : false :json['isSynced'] ==1 ? true : false,
      isAutoSubmitted: json['isAutoSubmitted']==1 ? true : false,
      isForcefulSubmit: json['isForcefulSubmit'] ==1 ? true : false,
      isShowQuestionInSinglePage:json.containsKey('IsShowQuestionInSinglePage') ?json['IsShowQuestionInSinglePage'] ==1? true:false :  json['isShowQuestionInSinglePage']==1 ? true: false,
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

class GamificationModel {
  String? productCode;
  String? userCode;
  String? subjectCode;
  String? chapterCode;
  String? moduleCode;
  String? productContentCode;
  String? sessionID;
  String? eventName;
  int? eventSeq;
  String? createdDateTime;
  String? testScore;
  int? rating;
  int? sessionTimeSpent;
  int? eventTotalTime;
  int? eventTimeSpent;
  bool? isSynced;

  GamificationModel({
    this.productCode,
    this.userCode,
    this.subjectCode,
    this.chapterCode,
    this.moduleCode,
    this.productContentCode,
    this.sessionID,
    this.eventName,
    this.eventSeq,
    this.createdDateTime,
    this.testScore,
    this.rating,
    this.sessionTimeSpent,
    this.eventTotalTime,
    this.eventTimeSpent,
    this.isSynced,
  });

  Map<String, dynamic> toJson() {
    return {
      'ProductCode': productCode,
      'UserCode': userCode,
      'SubjectCode': subjectCode,
      'ChapterCode': chapterCode,
      'ModuleCode': moduleCode,
      'ProductContentCode': productContentCode,
      'SessionID': sessionID,
      'EventName': eventName,
      'EventSeq': eventSeq,
      'CreatedDateTime': createdDateTime,
      'TestScore': testScore,
      'Rating': rating,
      'SessionTimeSpent': sessionTimeSpent,
      'EventTotalTime': eventTotalTime,
      'EventTimeSpent': eventTimeSpent,
      'IsSynced': isSynced,
    };
  }

  Map<String, dynamic> toMap() {
    return {
      'GamificationProductCode': productCode,
      'GamificationUserCode': userCode,
      'GamificationSubjectCode': subjectCode,
      'GamificationChapterCode': chapterCode,
      'GamificationModuleCode': moduleCode,
      'GamificationProductContentCode': productContentCode,
      'GamificationSessionID': sessionID,
      'GamificationEventName': eventName,
      'GamificationEventSeq': eventSeq,
      'GamificationCreatedDateTime': createdDateTime,
      'GamificationTestScore': testScore,
      'GamificationRating': rating,
      'GamificationSessionTimeSpent': sessionTimeSpent,
      'GamificationEventTotalTime': eventTotalTime,
      'GamificationEventTimeSpent': eventTimeSpent,
      'GamificationIsSynced': isSynced,
    };
  }
}

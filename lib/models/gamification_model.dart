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
}

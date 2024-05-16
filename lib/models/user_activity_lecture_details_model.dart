class UserActivityLectureDetailModel {
  String? lectureID;
  String? userCode;
  String? lectureDetailsCode;
  String? centerCode;
  String? batchCode;
  String? status;
  String? inTime;
  String? outTime;
  String? reasonCode;
  String? reason;

  UserActivityLectureDetailModel({
    this.lectureID,
    this.userCode,
    this.lectureDetailsCode,
    this.centerCode,
    this.batchCode,
    this.status,
    this.inTime,
    this.outTime,
    this.reasonCode,
    this.reason,
  });

  factory UserActivityLectureDetailModel.fromJson(Map<String, dynamic> json) {
    return UserActivityLectureDetailModel(
      lectureID: json['StudentLectureAttendanceDetailsId'],
      userCode: json['UserCode'],
      lectureDetailsCode: json['lectureDetailsCode'],
      centerCode: json['CenterCode'],
      batchCode: json['BatchCode'],
      status: json['Status'],
      inTime: json['InTime'],
      outTime: json['OutTime'],
      reasonCode: json['ReasonCode'],
      reason: json['ReasonText'],
    );
  }

  Map<String, dynamic> toJson() {
    final Map<String, dynamic> data = Map<String, dynamic>();
    data['StudentLectureAttendanceDetailsId'] = lectureID;
    data['UserCode'] = userCode;
    data['lectureDetailsCode'] = lectureDetailsCode;
    data['CenterCode'] = centerCode;
    data['BatchCode'] = batchCode;
    data['Status'] = status;
    data['InTime'] = inTime;
    data['OutTime'] = outTime;
    data['ReasonCode'] = reasonCode;
    data['ReasonText'] = reason;
    return data;
  }
}

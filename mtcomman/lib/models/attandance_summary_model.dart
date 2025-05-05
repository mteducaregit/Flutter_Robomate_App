import 'package:mtcomman/models/lecture_model.dart';

class AttendanceSummaryModel {
  String? groupName;
  int? totalAttendance;
  int? presentCount;
  List<LectureModel>? lectureList = [];

  AttendanceSummaryModel({
    this.groupName,
    this.totalAttendance,
    this.presentCount,
    this.lectureList,
  });

  AttendanceSummaryModel.fromJson(Map<String, dynamic> json) {
    groupName = json['GroupName'];
    totalAttendance = json['TotalAttendance'];
    presentCount = json['PresentCount'];
    if (json['LectureList'] != null) {
      lectureList = <LectureModel>[];
      json['LectureList'].forEach((v) {
        lectureList!.add(LectureModel.fromJson(v));
      });
    }
  }

  Map<String, dynamic> toJson() {
    final Map<String, dynamic> data = <String, dynamic>{};
    data['GroupName'] = groupName;
    data['TotalAttendance'] = totalAttendance;
    data['PresentCount'] = presentCount;
    if (lectureList != null) {
      data['LectureList'] = lectureList!.map((v) => v.toJson()).toList();
    }
    return data;
  }

  void addLectureList(List<LectureModel>? lectureLists) {
    lectureList = lectureLists;
  }
}

import '../utils/enums/robo_database_opration_mode.dart';
import 'activity_child_model.dart';
import 'lesson_plan_model.dart';

class LectureModel {
  String? timeTableId;
  String? academicYear;
  String? lectureCode;
  String? classRoomNo;
  String? slotNo;
  String? startTime;
  String? stopTime;
  String? subjectCode;
  String? subjectName;
  String? subjectDisplayName;
  String? chapterCode;
  String? chapterName;
  String? topicCode;
  String? subTopicCode;
  String? moduleCode;
  String? teacherCode;
  String? teacherName;
  LessonPlanModel? lessonPlan;
  bool? isReschedule;
  String? rescheduleDate;
  bool? isCancelled;
  bool? isTest;
  String? cancelledDate;
  bool? isDeleted;
  String? inTime;
  String? outTime;
  String? feedback;
  String? createdOn;
  bool? selected;
  RoboDatabaseOperationMode? mMode;

  List<ActivityChildModel>? arrChildList;
  int? totalActivity;
  int? activityCount;

  String? testCategory;
  String? attendanceStatus;
  String? reason;
  String? scheduleId;
  String? scheduleDate;
  String? scheduleStatus;
  String? statusCode;
  String? centerCode;
  String? batchCode;
  String? testID;
  String? onlineAssignTestId;
  String? onlineStudentAssignmentId;
  String? testName;
  String? duration;
  String? maxMarks;
  LectureModel({
    this.timeTableId,
    this.academicYear,
    this.lectureCode,
    this.classRoomNo,
    this.slotNo,
    this.startTime,
    this.stopTime,
    this.subjectCode,
    this.subjectName,
    this.subjectDisplayName,
    this.chapterCode,
    this.chapterName,
    this.topicCode,
    this.subTopicCode,
    this.moduleCode,
    this.teacherCode,
    this.teacherName,
    this.lessonPlan,
    this.isReschedule,
    this.rescheduleDate,
    this.isCancelled,
    this.isTest,
    this.cancelledDate,
    this.isDeleted,
    this.inTime,
    this.outTime,
    this.feedback,
    this.createdOn,
    this.selected,
    this.mMode,
    this.arrChildList,
    this.totalActivity,
    this.activityCount,
    this.testCategory,
    this.attendanceStatus,
    this.reason,
    this.scheduleId,
    this.scheduleDate,
    this.scheduleStatus,
    this.statusCode,
    this.centerCode,
    this.batchCode,
    this.testID,
    this.onlineAssignTestId,
    this.onlineStudentAssignmentId,
    this.testName,
    this.duration,
    this.maxMarks,
  });

  factory LectureModel.fromJson(Map<String, dynamic> json) {
    return LectureModel(
      timeTableId: json['TimeTableId'],
      academicYear: json['AcademicYear'],
      lectureCode: json.containsKey("LectureCode")
          ? json['LectureCode']
          : json["LectureDetailsCode"],
      classRoomNo: json['ClassRoomNo'],
      slotNo: json['SlotNo'],
      startTime: json['StartTime'],
      stopTime: json['StopTime'],
      subjectCode: json['SubjectCode'],
      subjectName: json['SubjectName'],
      subjectDisplayName: json['SubjectDisplayName'],
      chapterCode: json['ChapterCode'],
      chapterName: json['ChapterName'],
      topicCode: json['TopicCode'],
      subTopicCode: json['SubTopicCode'],
      moduleCode: json['ModuleCode'],
      teacherCode: json['TeacherCode'],
      teacherName: json['TeacherName'],
      lessonPlan: json['LessonPlanVo'] != null
          ? LessonPlanModel.fromJson(json['LessonPlanVo'])
          : null,
      isReschedule: json.containsKey("IsReschedule")
          ? json['IsReschedule']
          : json['IsRescheduled'],
      rescheduleDate: json['RescheduleDate'],
      isCancelled: json['IsCancelled'] == "1" ? true : false,
      isTest: json['IsTest'],
      cancelledDate: json['CancelledDate'],
      isDeleted: json['IsDeleted'] == "1" ? true : false,
      inTime: json['InTime'],
      outTime: json['OutTime'],
      feedback: json['Feedback'],
      createdOn: json['CreatedOn'],
      selected: json['selected'],
      /*  arrChildList: json['arrChildList'] != null
          ? (json['arrChildList'] as List)
              .map((e) => ActivityChildModel.fromJson(e))
              .toList()
          : null,*/
      totalActivity: json['TotalActivity'],
      activityCount: json['ActivityCount'],
      testCategory: json['TestCategory'],
      attendanceStatus: json['AttendanceStatus'],
      reason: json['Reason'],
      scheduleId: json['ScheduleId'],
      scheduleDate: json['ScheduleDate'],
      scheduleStatus: json['ScheduleStatus'],
      statusCode: json['StatusCode'],
      centerCode: json['CenterCode'],
      batchCode: json['BatchCode'],
      testID: json['TestID'],
      onlineAssignTestId: json['OnlineAssignTestId'],
      onlineStudentAssignmentId: json['OnlineStudentAssignmentId'],
      testName: json['TestName'],
      duration: json['Duration'],
      maxMarks: json['MaxMarks'],
    );
  }

  Map<String, dynamic> toJson() {
    final Map<String, dynamic> data = <String, dynamic>{};
    data['TimeTableId'] = timeTableId;
    data['AcademicYear'] = academicYear;
    data['LectureCode'] = lectureCode;
    data['ClassRoomNo'] = classRoomNo;
    data['SlotNo'] = slotNo;
    data['StartTime'] = startTime;
    data['StopTime'] = stopTime;
    data['SubjectCode'] = subjectCode;
    data['SubjectName'] = subjectName;
    data['SubjectDisplayName'] = subjectDisplayName;
    data['ChapterCode'] = chapterCode;
    data['ChapterName'] = chapterName;
    data['TopicCode'] = topicCode;
    data['SubTopicCode'] = subTopicCode;
    data['ModuleCode'] = moduleCode;
    data['TeacherCode'] = teacherCode;
    data['TeacherName'] = teacherName;
    if (lessonPlan != null) {
      data['LessonPlanVo'] = lessonPlan!.toJson();
    }
    data['IsReschedule'] = isReschedule;
    data['RescheduleDate'] = rescheduleDate;
    data['IsCancelled'] = isCancelled == true ? "1" : "0";
    data['IsTest'] = isTest;
    data['CancelledDate'] = cancelledDate;
    data['IsDeleted'] = isDeleted;
    data['InTime'] = inTime;
    data['OutTime'] = outTime;
    data['Feedback'] = feedback;
    data['CreatedOn'] = createdOn;
    data['selected'] = selected;
    /*   if (arrChildList != null) {
      data['arrChildList'] = arrChildList!.map((e) => e.toJson()).toList();
    }*/
    data['TotalActivity'] = totalActivity;
    data['ActivityCount'] = activityCount;
    data['TestCategory'] = testCategory;
    data['AttendanceStatus'] = attendanceStatus;
    data['Reason'] = reason;
    data['ScheduleId'] = scheduleId;
    data['ScheduleDate'] = scheduleDate;
    data['ScheduleStatus'] = scheduleStatus;
    data['StatusCode'] = statusCode;
    data['CenterCode'] = centerCode;
    data['BatchCode'] = batchCode;
    data['TestID'] = testID;
    data['OnlineAssignTestId'] = onlineAssignTestId;
    data['OnlineStudentAssignmentId'] = onlineStudentAssignmentId;
    data['TestName'] = testName;
    data['Duration'] = duration;
    data['MaxMarks'] = maxMarks;
    return data;
  }
}

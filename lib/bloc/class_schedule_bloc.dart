import 'package:intl/intl.dart';
import 'package:path_provider/path_provider.dart';
import 'package:robomate/helpers/app_common.dart';
import 'package:robomate/utils/enums/content_location.dart';
import 'package:robomate/utils/session_manager.dart';
import 'package:sqflite/sqflite.dart';

import '../helpers/db_helper/course_db_helper.dart';
import '../models/day.dart';
import '../models/demo_video_model.dart';
import '../models/lecture_model.dart';
import '../models/notification_model.dart';
import '../models/product_content_details_model.dart';
import '../models/subject_test_summary_model.dart';
import '../models/subjective_answer_sheet_model.dart';
import '../models/test_model.dart';
import '../repository/home_repo.dart';
import '../repository/test_repo.dart';
import '../utils/utils.dart';
import 'base_bloc.dart';
import 'dart:io';

enum ClassScheduleStatus {
  invalid,
  valid,
}

// State
class ClassScheduleState {
  ClassScheduleStatus status;
  String? lessonType = "Home";

  LectureModel? studLecture;
  LectureModel? lecture;
  String? contentTypeCode;
  bool? inContainerVisible = false;
  bool? outContainerVisible = false;
  bool? unStableContainerVisible = false;

  bool? inTimeVisible = false;
  bool? outTimeVisible = false;
  bool? unStableTimeVisible = false;

  bool? teacherVisible = false;
  bool? locationVisible = false;
  bool? attendanceVisible = false;

  bool? inContainerClickable = false;
  bool? outContainerClickable = false;
  bool? unStableContainerClickable = false;

  bool? spinReason = true;

  DateTime? startDate;
  DateTime? endDate;

  String? attendanceText;
  String? inTimeText;
  String? outTimeText;
  String? dateText;
  String? timeText;

  List<ProductContentDetailModel>? classSchedulerList = [];

  ClassScheduleState(
      {this.status = ClassScheduleStatus.invalid,
      this.lessonType,
      this.studLecture,
      this.lecture,
      this.contentTypeCode,
      this.inContainerVisible,
      this.outContainerVisible,
      this.unStableContainerVisible,
      this.inTimeVisible,
      this.outTimeVisible,
      this.unStableTimeVisible,
      this.teacherVisible,
      this.locationVisible,
      this.attendanceVisible,
      this.inContainerClickable,
      this.outContainerClickable,
      this.unStableContainerClickable,
      this.spinReason,
      this.startDate,
      this.endDate,
      this.attendanceText,
      this.inTimeText,
      this.outTimeText,
      this.dateText,
      this.timeText,
      this.classSchedulerList});

  ClassScheduleState copyWith(
      {ClassScheduleStatus? status,
      String? lessonType,
      LectureModel? studLecture,
      LectureModel? lecture,
      String? contentTypeCode,
      bool? inContainerVisible,
      bool? outContainerVisible,
      bool? unStableContainerVisible,
      bool? inTimeVisible,
      bool? outTimeVisible,
      bool? unStableTimeVisible,
      bool? teacherVisible,
      bool? locationVisible,
      bool? attendanceVisible,
      bool? inContainerClickable,
      bool? outContainerClickable,
      bool? unStableContainerClickable,
      bool? spinReason,
      DateTime? startDate,
      DateTime? endDate,
      String? attendanceText,
      String? inTimeText,
      String? outTimeText,
      String? dateText,
      String? timeText,
      List<ProductContentDetailModel>? classSchedulerList}) {
    return ClassScheduleState(
        status: status ?? this.status,
        lessonType: lessonType ?? this.lessonType,
        studLecture: studLecture ?? this.studLecture,
        lecture: lecture ?? this.lecture,
        contentTypeCode: contentTypeCode ?? this.contentTypeCode,
        inContainerVisible: inContainerVisible ?? this.inContainerVisible,
        outContainerVisible: outContainerVisible ?? this.outContainerVisible,
        unStableContainerVisible:
            unStableContainerVisible ?? this.unStableContainerVisible,
        inTimeVisible: inTimeVisible ?? this.inTimeVisible,
        outTimeVisible: outTimeVisible ?? this.outTimeVisible,
        unStableTimeVisible: unStableTimeVisible ?? this.unStableTimeVisible,
        teacherVisible: teacherVisible ?? this.teacherVisible,
        locationVisible: locationVisible ?? this.locationVisible,
        attendanceVisible: attendanceVisible ?? this.attendanceVisible,
        spinReason: spinReason ?? this.spinReason,
        inContainerClickable: inContainerClickable ?? this.inContainerClickable,
        outContainerClickable:
            outContainerClickable ?? this.outContainerClickable,
        unStableContainerClickable:
            unStableContainerClickable ?? this.unStableContainerClickable,
        startDate: startDate ?? this.startDate,
        endDate: endDate ?? this.endDate,
        attendanceText: attendanceText ?? this.attendanceText,
        inTimeText: inTimeText ?? this.inTimeText,
        outTimeText: outTimeText ?? this.outTimeText,
        dateText: dateText ?? this.dateText,
        timeText: timeText ?? this.timeText,
        classSchedulerList: classSchedulerList ?? this.classSchedulerList);
  }

  @override
  String toString() {
    return 'ClassScheduleState { status: $status }';
  }
}

class ClassScheduleBloc extends BaseCubit<ClassScheduleState> {
  ClassScheduleBloc() : super(initialValue: ClassScheduleState());

  final HomeRepository _homeRepository = HomeRepository();
  final TestRepository _testRepository = TestRepository();

  final DateFormat formatterEEE = DateFormat.E('en_US');

  DateFormat monthFormatter = DateFormat('MMMM');
  DateFormat yearFormatter = DateFormat('yyyy');

  DateTime now = DateTime.now();
  var selectedDate;

  LectureModel? studLecture;
  LectureModel? lecture;
  String? contentTypeCode;
  String? type;
  final DateFormat formatterHMMA = DateFormat('h:mm a');

  final DateFormat formatterYYYYMMDD = DateFormat('yyyy-MM-dd HH:mm');
  final DateFormat formatterDDMMMMYYYY = DateFormat('dd MMM yyyy');
  final DateFormat formatterKKMMA = DateFormat('KK:mm a');

  DateTime? startDate;
  DateTime? endDate;

  String? attendanceText;
  String? inTimeText;
  String? outTimeText;
  String? dateText;
  String? timeText;

  bool? inContainerVisible = false;
  bool? outContainerVisible = false;
  bool? unStableContainerVisible = false;

  bool? inTimeVisible = false;
  bool? outTimeVisible = false;
  bool? unStableTimeVisible = false;

  bool? teacherVisible = false;
  bool? locationVisible = false;
  bool? attendanceVisible = false;

  bool? inContainerClickable = false;
  bool? outContainerClickable = false;
  bool? unStableContainerClickable = false;

  String? endTime;
  String? strOutTime;

  String? lectureBatchCode;

  Future<void> iniDataLoad() async {
    try {
      startDate = formatterYYYYMMDD.parse(lecture?.startTime ?? "");
      endDate = formatterYYYYMMDD.parse(lecture?.stopTime ?? "");
    } catch (e) {
      print(" ERROR IN iniDataLoad :${e.toString()}");
    }
    lectureBatchCode = pref.lectureBatchCode;

    updateDateTimeWidgets(
        startDate ?? DateTime.now(), endDate ?? DateTime.now());
    if (type == "Home") {
      teacherVisible = false;
      locationVisible = false;
      attendanceVisible = false;
    } else {
      teacherVisible = true;
      locationVisible = true;
      attendanceVisible = true;

      if (studLecture?.feedback != null) {
        await feedBackNotNull();
      } else if (studLecture?.inTime != null) {
        await inTimeIsNotNull();
      } else {
        if (Utils.checkCurrentTimeInBetweenTwoDate(
            startDate.toString(), startDate.toString())) {
          inContainerVisible = false;
          outContainerVisible = false;
          unStableContainerVisible = false;
        } else {
          int noOfDays = int.parse(SessionManager.instance.appConfigurationModel
                      ?.noOfDaysAttendanceAllowed ??
                  "2") ??
              2;
          if (now.getSingleDateDiff(startDate.toString()) < noOfDays) {
            inContainerVisible = false;
            outContainerVisible = false;
          } else {
            inContainerVisible = false;
            outContainerVisible = false;
            unStableContainerVisible = false;
          }
        }
      }
    }

    List<ProductContentDetailModel>? classSchedulerList = [];

    classSchedulerList = await loadClassSchedulerList();

    commit(state.copyWith(
        startDate: startDate,
        endDate: endDate,
        teacherVisible: teacherVisible,
        locationVisible: locationVisible,
        attendanceVisible: attendanceVisible,
        inContainerVisible: inContainerVisible,
        outContainerVisible: outContainerVisible,
        unStableContainerVisible: unStableContainerVisible,
        inTimeVisible: inTimeVisible,
        outTimeVisible: outTimeVisible,
        unStableTimeVisible: unStableTimeVisible,
        inContainerClickable: inContainerClickable,
        outContainerClickable: outContainerClickable,
        unStableContainerClickable: unStableContainerClickable,
        attendanceText: attendanceText,
        inTimeText: inTimeText,
        outTimeText: outTimeText,
        dateText: dateText,
        timeText: timeText,
        classSchedulerList: classSchedulerList));
  }

  Future<List<ProductContentDetailModel>> loadClassSchedulerList() async {
    CourseDBHelper.dbPath = await getProductDatabasePath() ?? '';
    CourseDBHelper.dbName =
        '${SessionManager.instance.selectedProduct.productCode}.db';
    List<ProductContentDetailModel> lectureProductDetails = [];
    if (contentTypeCode.toString().equalsIgnoreCase("CLOC01")) {
      lectureProductDetails = await CourseDBHelper.getLectureProductDetails(
          lessonCode: lecture?.lessonPlan?.lessonPlanCode ?? "",
          contentLocation: ContentLocation.HOME,
          productCode:
              SessionManager.instance.selectedProduct.productCode ?? "",
          date: startDate.toString(),
          subscriptionType: SessionManager
              .instance.selectedProduct.subscriptionType
              .toString(),
          customLessonList: lecture?.lessonPlan?.homeModuleList);
    } else {
      lectureProductDetails = await CourseDBHelper.getLectureProductDetails(
          lessonCode: lecture?.lessonPlan?.lessonPlanCode ?? "",
          contentLocation: ContentLocation.CLASS,
          productCode:
              SessionManager.instance.selectedProduct.productCode ?? "",
          date: startDate.toString(),
          subscriptionType: SessionManager
              .instance.selectedProduct.subscriptionType
              .toString(),
          customLessonList: lecture?.lessonPlan?.classModuleList);
    }

    if (lectureProductDetails.isNotEmpty) {
      for (var details in lectureProductDetails) {
        if (details.testCategoryName != null &&
            details.testCategoryName
                .toString()
                .equalsIgnoreCase("subjective")) {
          bool? isSubjectiveTestUpload =
              await isSubjectiveTestUploaded(details.testCode);

          if (isSubjectiveTestUpload == true) {
            details.solutionStatus = "R";
            details.testAttemptCount = "1";
          }
        }
      }
    }

    return lectureProductDetails;
  }

  Future<String?> getProductDatabasePath() async {
    try {
      String? externalDir = await getDatabasesPath();
      if (Platform.isIOS) {
        externalDir = (await getApplicationSupportDirectory()).path;
      }
      String directory =
          "$externalDir${Platform.pathSeparator}${SessionManager.instance.selectedProduct.productCode}";
      AppLogger.log("getProductDatabasePath directory:$directory");
      return directory;
    } catch (e) {
      AppLogger.log(e.toString());
      return null;
    }
  }

  Future<bool?> isSubjectiveTestUploaded(String? testCode) async {
    try {
      CourseDBHelper.dbPath = await getProductDatabasePath() ?? '';
      CourseDBHelper.dbName =
          '${SessionManager.instance.selectedProduct.productCode}.db';
      var userCode = SessionManager.instance.userModel.userCode;

      return await CourseDBHelper.isSubjectiveTestUploaded(
          testCode: testCode, userCode: userCode);
    } catch (e) {
      return null;
    }
  }

  void updateDateTimeWidgets(DateTime startDate, DateTime stopDate) {
    try {
      final DateFormat inputFormatter = DateFormat('yyyy-MM-dd HH:mm:ss');

      String formattedStartDate = formatterHMMA.format(startDate);
      String formattedStartTime = formatterKKMMA.format(startDate);
      String formattedStopTime = formatterKKMMA.format(stopDate);

      dateText = formattedStartDate;
      timeText = '$formattedStartTime - $formattedStopTime';

      endTime = formattedStopTime;
      strOutTime = formattedStopTime;
    } catch (e) {
      print(e.toString());
    }
  }

  Future<void> feedBackNotNull() async {
    inContainerVisible = false;
    outContainerVisible = false;
    unStableContainerVisible = false;
    attendanceText = "Attendance : Absent ( ${studLecture?.feedback} )";
  }

  Future<void> inTimeIsNotNull() async {
    unStableContainerVisible = false;
    inContainerVisible = true;
    outContainerVisible = true;
    inContainerClickable = false;
    inTimeVisible = true;
    inTimeText =
        "In Time: ${Utils.getTimeInFormatKMMA(studLecture?.inTime ?? "")} ";
    attendanceText = "Attendance :";
    outTimeVisible = true;
    if (lecture?.stopTime != null) {
      outContainerClickable = false;
      outTimeText = "Out Time:  ${lecture?.stopTime}";

      if (await Utils.isTimeOver(endDate.toString())) {
        outContainerClickable = false;
        outTimeText = "Out Time: $endTime";
      } else {
        if (endTime.toString().equalsIgnoreCase(studLecture?.outTime)) {
          outTimeText = "";
          outContainerClickable = true;
        } else {
          outTimeText =
              "Out Time:  ${Utils.getTimeInFormatKMMA(studLecture?.outTime ?? "")}";
          outContainerClickable = true;
        }
      }
    }
  }

  Future<bool> goToClassSchedule(String _type, String _contentTypeCode,
      LectureModel? _studLecture, LectureModel? _lecture) async {
    type = _type;
    contentTypeCode = _contentTypeCode;
    studLecture = _studLecture;
    lecture = _lecture;

    commit(state.copyWith(
        lessonType: type,
        contentTypeCode: contentTypeCode,
        studLecture: studLecture,
        lecture: lecture));

    return true;
  }

  inContainerHandle(DateTime? endDate) async {
    var batchCode =
        SessionManager.instance.listBatchModel.elementAtOrNull(0)?.batchCode ??
            "";
    var centerCode = SessionManager.instance.userModel.centerCode ?? "";
    var batchCodeFromLocal = lectureBatchCode;
    if (batchCodeFromLocal != null) {
      batchCode = batchCodeFromLocal;
    }
    await insertStudentLectureAttendanceDetails(
        lectureID: Utils.getUniqueID(
            SessionManager.instance.userModel.userCode ?? "",
            "ACT-ATTENDENCE-ID"),
        userCode: SessionManager.instance.userModel.userCode ?? "",
        lectureDetailsCode: state.lecture?.lectureCode ?? "",
        status: "P",
        inTime: formatterYYYYMMDD.format(DateTime.now()),
        outTime: formatterYYYYMMDD.format(endDate ?? DateTime.now()),
        reasonCode: "",
        reason: "",
        createdOn: formatterYYYYMMDD.format(DateTime.now()),
        centerCode: centerCode,
        batchCode: batchCode,
        sync: 0);
    var inTimeText = "In Time: ${formatterYYYYMMDD.format(DateTime.now())}";
    commit(state.copyWith(
        status: ClassScheduleStatus.valid,
        inContainerVisible: true,
        inTimeVisible: true,
        inTimeText: inTimeText,
        outContainerVisible: false,
        spinReason: false,
        inContainerClickable: false));
  }

  outContainerHandle(DateTime? endDate) async {
    CourseDBHelper.dbPath = await getProductDatabasePath() ?? '';
    CourseDBHelper.dbName =
        '${SessionManager.instance.selectedProduct.productCode}.db';

    var batchCode =
        SessionManager.instance.listBatchModel.elementAtOrNull(0)?.batchCode ??
            "";
    var centerCode = SessionManager.instance.userModel.centerCode ?? "";
    var batchCodeFromLocal = lectureBatchCode;
    if (batchCodeFromLocal != null) {
      batchCode = batchCodeFromLocal;
    }
    await CourseDBHelper.updateStudentLectureAttendanceDetails(
      lectureID: Utils.getUniqueID(
          SessionManager.instance.userModel.userCode ?? "",
          "ACT-ATTENDENCE-ID"),
      userCode: SessionManager.instance.userModel.userCode ?? "",
      outTime: formatterYYYYMMDD.format(endDate ?? DateTime.now()),
    );
    var inTimeText = "In Time: ${formatterYYYYMMDD.format(DateTime.now())}";
    commit(state.copyWith(
        status: ClassScheduleStatus.valid,
        inContainerVisible: true,
        outContainerVisible: true,
        inTimeVisible: true,
        outTimeVisible: true,
        inTimeText: inTimeText,
        spinReason: false,
        inContainerClickable: false,
        outContainerClickable: endDate != null ? false : true));
  }

  onStableContainerHandle() async {
    commit(state.copyWith(
        status: ClassScheduleStatus.valid,
        spinReason: true,
        outContainerClickable: false));
  }

  Future<void> insertStudentLectureAttendanceDetails(
      {required String lectureID,
      required String userCode,
      required String lectureDetailsCode,
      required String status,
      required String inTime,
      required String outTime,
      required String reasonCode,
      required String reason,
      required String createdOn,
      required String centerCode,
      required String batchCode,
      required int sync}) async {
    CourseDBHelper.dbPath = await getProductDatabasePath() ?? '';
    CourseDBHelper.dbName =
        '${SessionManager.instance.selectedProduct.productCode}.db';

    await CourseDBHelper.insertStudentLectureAttendanceDetails(
        lectureID,
        userCode,
        lectureDetailsCode,
        status,
        inTime,
        outTime,
        reasonCode,
        reason,
        createdOn,
        centerCode,
        batchCode,
        sync);
  }

  Future<SubjectiveTestSummaryModel?> getSubjectiveAnswerSummeryVo(
      String? testCode) async {
    try {
      CourseDBHelper.dbPath = await getProductDatabasePath() ?? '';
      CourseDBHelper.dbName =
          '${SessionManager.instance.selectedProduct.productCode}.db';
      var userCode = SessionManager.instance.userModel.userCode;
      return await CourseDBHelper.getSubjectiveAnswerSummeryVo(
          testCode: testCode ?? "", userCode: userCode ?? '');
    } catch (e) {
      return null;
    }
  }

  Future<List<SubjectiveAnswerSheetModel>?> getSubjectiveAnswersheetList(
      String? testCode, String? testTypeCode) async {
    try {
      CourseDBHelper.dbPath = await getProductDatabasePath() ?? '';
      CourseDBHelper.dbName =
          '${SessionManager.instance.selectedProduct.productCode}.db';
      var userCode = SessionManager.instance.userModel.userCode;
      return await CourseDBHelper.getSubjectiveAnswersheetList(
          testCode: testCode ?? "", userCode: userCode ?? '', testTypeCode: "");
    } catch (e) {
      return null;
    }
  }

  Future<bool?> getCorrectedAnswerDetails(
      {SubjectiveTestSummaryModel? testSummary,
      NotificationModel? notification}) async {
    await _testRepository
        .getCorrectSubjectAnswerSheet(testSummary)
        .then((value) {
      if (value.statusCode == 200) {
        return true;
      }
      return false;
    });
  }

  Future<TestModel?> getTestCodeWiseTestList(
      ProductContentDetailModel? model, bool isTest) async {
    try {
      CourseDBHelper.dbPath = await getProductDatabasePath() ?? '';
      CourseDBHelper.dbName =
          '${SessionManager.instance.selectedProduct.productCode}.db';

      TestModel? test =
          await CourseDBHelper.getTestCodeWiseTestList(model?.testCode ?? "");
      return test;
    } catch (e) {
      return null;
    }
  }
}

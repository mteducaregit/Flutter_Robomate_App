import 'dart:developer';

import 'package:intl/intl.dart';
import 'package:path_provider/path_provider.dart';
import 'package:mtcomman/helpers/app_common.dart';
import 'package:mtcomman/utils/session_manager.dart';
import 'package:sqflite/sqflite.dart';

import 'package:mtcomman/helpers/db_helper/course_db_helper.dart';
import 'package:mtcomman/models/day.dart';
import 'package:mtcomman/models/lecture_model.dart';
import '../repository/home_repo.dart';
import 'package:mtcomman/utils/utils.dart';
import 'package:mtcomman/bloc/base_bloc.dart';
import 'dart:io';

enum ScheduleStatus {
  invalid,
  valid,
}

// State
class ScheduleState {
  ScheduleStatus status;

  String monthAndYear;
  List<Day>? lessonPlanDates;

  int? lessonPlanSelectedIndex = 0;
  String? lessonType = "Home";
  List<LectureModel>? lessonLecture = [];
  String? selectedDate;

  ScheduleState({
    this.status = ScheduleStatus.invalid,
    this.monthAndYear = "",
    this.lessonPlanDates,
    this.lessonPlanSelectedIndex,
    this.lessonType,
    this.lessonLecture,
    this.selectedDate,
  });

  ScheduleState copyWith({
    ScheduleStatus? status,
    String? monthAndYear,
    List<Day>? lessonPlanDates,
    int? lessonPlanSelectedIndex,
    String? lessonType,
    List<LectureModel>? lessonLecture,
    String? selectedDate,
  }) {
    return ScheduleState(
      status: status ?? this.status,
      monthAndYear: monthAndYear ?? this.monthAndYear,
      lessonPlanDates: lessonPlanDates ?? this.lessonPlanDates,
      lessonPlanSelectedIndex:
          lessonPlanSelectedIndex ?? this.lessonPlanSelectedIndex,
      lessonType: lessonType ?? this.lessonType,
      lessonLecture: lessonLecture ?? this.lessonLecture,
      selectedDate: selectedDate ?? this.selectedDate,
    );
  }

  @override
  String toString() {
    return 'ScheduleState { status: $status }';
  }
}

class ScheduleBloc extends BaseCubit<ScheduleState> {
  ScheduleBloc() : super(initialValue: ScheduleState());

  final HomeRepository _homeRepository = HomeRepository();

  final DateFormat formatterYYYYMMDD = DateFormat('yyyy-MM-dd');
  final DateFormat formatterEEE = DateFormat.E('en_US');

  DateFormat monthFormatter = DateFormat('MMMM');
  DateFormat yearFormatter = DateFormat('yyyy');

  DateTime now = DateTime.now();
  var selectedDate;

  Future<bool> initData() async {
    var mothAndYear =
        "${monthFormatter.format(now)}  ${yearFormatter.format(now)}";

    selectedDate = pref.calenderSelectedDate;

    await fillDayInMonth(formatterYYYYMMDD.parse(selectedDate ?? ""));
    int lectureScheduleType =
        SessionManager.instance.selectedProduct.lectureScheduleType ?? 3;

    // CourseDBHelper.dbPath = await getProductDatabasePath() ?? '';

    CourseDBHelper.dbName =
        '${SessionManager.instance.selectedProduct.productCode}.db';
    var lessons = await CourseDBHelper.getDateWiseLectureDetails(
        selectedDate ?? "", lectureScheduleType);

    commit(state.copyWith(
      status: ScheduleStatus.valid,
      monthAndYear: mothAndYear,
      lessonLecture: lessons,
      selectedDate: selectedDate,
    ));
    return true;
  }

  Future<void> fillDayInMonth(DateTime date) async {
    try {
      var selectedIndex = 0;
      var dayList = await generateDayList(date);
      dayList.asMap().forEach((index, element) {
        if (element.dayMonthYear == selectedDate) {
          selectedIndex = index;
        }
      });

      commit(state.copyWith(
          status: ScheduleStatus.valid,
          lessonPlanDates: dayList,
          lessonPlanSelectedIndex: selectedIndex));
    } catch (e) {
      AppLogger.log(e.toString());
    }
  }

  Future<List<Day>> generateDayList(
    DateTime selectedDate,
  ) async {
    List<Day> days = [];
    DateTime nextMonth = DateTime(selectedDate.year, selectedDate.month + 1, 1);
    DateTime lastDayOfMonth = nextMonth.subtract(const Duration(days: 1));
    int last = lastDayOfMonth.day;

    DateTime firstDayOfNextMonth = DateTime(nextMonth.year, nextMonth.month, 1);
    int firstDayOfMonth = firstDayOfNextMonth.weekday;

    int lectureScheduleType =
        SessionManager.instance.selectedProduct.lectureScheduleType ?? 3;

    DateTime calendar = DateTime(selectedDate.year, selectedDate.month, 1);
    for (int i = 1; i <= last; i++) {
      Day dayVo = Day();
      dayVo.day = i;
      dayVo.dayName = formatterEEE.format(calendar);
      dayVo.dayMonthYear = formatterYYYYMMDD.format(calendar);
      var strLecture = await getLectureSchedule(
          dayVo.dayMonthYear ?? "", lectureScheduleType);
      dayVo.lectureScheduled = strLecture;

      dayVo.isCompleted = await Utils.isTimeOver(strLecture);
      days.add(dayVo);
      calendar = calendar.add(const Duration(days: 1));
    }
    return days;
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

  Future<String> getLectureSchedule(
      String dayMonthYear, int lectureScheduleType) async {
    CourseDBHelper.dbPath = await getProductDatabasePath() ?? '';
    CourseDBHelper.dbName =
        '${SessionManager.instance.selectedProduct.productCode}.db';
    return await CourseDBHelper.isLectureScheduled(
            dayMonthYear, lectureScheduleType) ??
        "";
  }

  Future<void> selectDate(String type, String date, int index) async {
    pref.calenderSelectedDate = date;
    getLessons(type);
    commit(state.copyWith(
        status: ScheduleStatus.valid, lessonPlanSelectedIndex: index));
  }

  Future<void> getLessons(String type) async {
    var selectedDate = pref.calenderSelectedDate;
    int lectureScheduleType =
        SessionManager.instance.selectedProduct.lectureScheduleType ?? 3;

    CourseDBHelper.dbPath = await getProductDatabasePath() ?? '';
    CourseDBHelper.dbName =
        '${SessionManager.instance.selectedProduct.productCode}.db';
    var lessons = await CourseDBHelper.getDateWiseLectureDetails(
        selectedDate ?? "", lectureScheduleType);

    commit(state.copyWith(
        status: ScheduleStatus.valid,
        lessonType: type,
        lessonLecture: lessons,
        selectedDate: selectedDate));
  }

  sendFeedback(String featureRequest) {
    _homeRepository.sendFeedBack(featureRequest);
  }

  Future<LectureModel?> getStudentLectureDetails(String lectureCode) async {
    if (lectureCode.contains("%")) {
      pref.lectureBatchCode = lectureCode.split("%").elementAtOrNull(1);
    }

    CourseDBHelper.dbPath = await getProductDatabasePath() ?? '';
    CourseDBHelper.dbName =
        '${SessionManager.instance.selectedProduct.productCode}.db';

    return await CourseDBHelper.getStudentLectureDetails(lectureCode);
  }

  Future<void> calenderPick(DateTime? date, String type) async {
    try {
      pref.calenderSelectedDate =
          formatterYYYYMMDD.format(date ?? now).toString();
      selectedDate = pref.calenderSelectedDate;

      AppLogger.log("calenderPick  selectedDate$selectedDate");

      await fillDayInMonth(formatterYYYYMMDD.parse(selectedDate ?? ""));
      await getLessons(type);
    } catch (e) {
      AppLogger.log("calenderPick ${e.toString()}");
    }
  }

  getLectureAbsentReason() {}
}

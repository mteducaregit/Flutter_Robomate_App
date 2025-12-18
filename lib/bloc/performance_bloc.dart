import 'dart:io';

import 'package:connectivity_plus/connectivity_plus.dart';
import 'package:intl/intl.dart';
import 'package:path_provider/path_provider.dart';
import 'package:mtcomman/helpers/app_common.dart';
import 'package:mtcomman/utils/mt_constants.dart';
import 'package:sprintf/sprintf.dart';
import 'package:sqflite/sqflite.dart';

import 'package:mtcomman/helpers/db_helper/course_db_helper.dart';
import 'package:mtcomman/models/activity_child_model.dart';
import 'package:mtcomman/models/attandance_summary_model.dart';
import 'package:mtcomman/models/chapter_model.dart';
import 'package:mtcomman/models/demo_video_model.dart';
import 'package:mtcomman/models/product_content_details_model.dart';
import 'package:mtcomman/models/subject_list_model.dart';
import 'package:mtcomman/models/test_model.dart';
import 'package:mtcomman/models/user_activity_content_details_model.dart';
import '../repository/home_repo.dart';
import '../utils/encryption_manager.dart';
import 'package:mtcomman/utils/session_manager.dart';
import 'package:mtcomman/bloc/base_bloc.dart';

enum PerformanceStatus {
  invalid,
  valid,
}

// State
class PerformanceState {
  PerformanceStatus status;
  List<SubjectListModel>? listSubject = [];
  double? maxChartY = 10.0;
  bool isPerformanceActive = true;
  List<ChapterModel>? chapterList;
  List<AttendanceSummaryModel>? attendanceList = [];
  List<ActivityChildModel>? activityChildList = [];

  PerformanceState(
      {this.status = PerformanceStatus.invalid,
      this.listSubject,
      this.maxChartY,
      this.isPerformanceActive = true,
      this.chapterList,
      this.attendanceList,
      this.activityChildList});

  PerformanceState copyWith(
      {PerformanceStatus? status,
      List<SubjectListModel>? listSubject,
      double? maxChartY,
      bool? isPerformance,
      List<ChapterModel>? chapterList,
      List<AttendanceSummaryModel>? attendanceList,
      List<ActivityChildModel>? activityChildList}) {
    return PerformanceState(
        status: status ?? this.status,
        listSubject: listSubject ?? this.listSubject,
        maxChartY: maxChartY ?? this.maxChartY,
        isPerformanceActive: isPerformance ?? isPerformanceActive,
        chapterList: chapterList ?? this.chapterList,
        attendanceList: attendanceList ?? this.attendanceList,
        activityChildList: activityChildList ?? this.activityChildList);
  }

  @override
  String toString() {
    return 'PerformanceState { status: $status }';
  }
}

class PerformanceBloc extends BaseCubit<PerformanceState> {
  PerformanceBloc() : super(initialValue: PerformanceState());

  final Connectivity _connectivity = Connectivity();

  final HomeRepository _homeRepository = HomeRepository();
  final DateFormat formatDDMMYYYY = DateFormat('dd-MM-yyyy');
  final DateFormat formatYYYYMMDD = DateFormat('yyyy-MM-dd');
  String? selectedSubjectCode = "";
  String? subjectProgressColor = "";

  initData() async {
    selectedSubjectCode =
        SessionManager.instance.selectedProduct.subjectCodes?.first ?? "";

    bool? isActivityRestore = pref.isPerformanceRestoreAfterQRCode;
    if (isActivityRestore == true && !(_connectivity == ConnectionState.none)) {
      String? lastModDate = pref.contentRestoreLastDownloadDate;

      var url = sprintf(
          "${SessionManager.instance.appConfigurationModel?.apiRootUrl ?? MtConstants.baseUrl}lmsService/getContentAccessDetails?userCode=%1\$s&productCode=%2\$s",
          [
            SessionManager.instance.userModel.userCode,
            SessionManager.instance.selectedProduct.productCode
          ]);

      if (lastModDate?.isNotEmpty == true) {
        lastModDate =
            EncryptionManager.instance.encodeString(lastModDate ?? "");
        url = sprintf(
            "${SessionManager.instance.appConfigurationModel?.apiRootUrl ?? MtConstants.baseUrl}lmsService/getContentAccessDetails?userCode=%1\$s&productCode=%2\$s&lutd=%3\$s",
            [
              SessionManager.instance.userModel.userCode,
              SessionManager.instance.selectedProduct.productCode,
              lastModDate
            ]);
      }
      await contentRestore(url);
    } else {
      await initializeDatesSubjectCode();
    }
  }

  loadData({String? selectedTap = "0"}) async {
    String startFromDate = pref.selectedFromDate ?? "";
    String startToDate = pref.toDateToday ?? "";
    CourseDBHelper.dbPath = await getProductDatabasePath() ?? '';
    CourseDBHelper.dbName =
        '${SessionManager.instance.selectedProduct.productCode}.db';

    switch (selectedTap) {
      case "0": //ACTIVITY
        {
          try {
            List<ChapterModel> chapterList =
                await CourseDBHelper.getPerformanceParentData(
                    subjectCode: selectedSubjectCode ?? "",
                    userCode: SessionManager.instance.userModel.userCode ?? "",
                    FromDate: startFromDate,
                    ToDate: startToDate);

            AppLogger.log("loadData chapterList : ${chapterList}");
            commit(state.copyWith(chapterList: chapterList));
          } catch (e) {
            print("error in loadData : ${e}");
          }
        }
        break;
      case "1": //ATTENDANCE
        {
          try {
            int lectureType = int.tryParse(SessionManager
                        .instance.appConfigurationModel?.lectureScheduleType ??
                    "3") ??
                3;
            List<AttendanceSummaryModel> attendanceList =
                await CourseDBHelper.getAttendanceSummaryList(
                    subjectCode: selectedSubjectCode ?? "",
                    fromDate: startFromDate, // Directly using the start date
                    toDate: startToDate, // Directly using the end date
                    lectureScheduleType: lectureType);

            commit(state.copyWith(attendanceList: attendanceList));
          } catch (e) {
            print("error in loadData : ${e}");
          }
        }
        break;
    }
  }

  /* loadData({String? selectedTap = "0"}) async {
    String startFromDate = pref.selectedFromDate ?? "";
    String startToDate = pref.toDateToday ?? "";
    CourseDBHelper.dbPath = await getProductDatabasePath() ?? '';
    CourseDBHelper.dbName =
        '${SessionManager.instance.selectedProduct.productCode}.db';

    switch (selectedTap) {
      case "0": //ACTIVITY
        {
          String fromDateToQuery = "";
          String toDateToQuery = "";
          try {
            if (startFromDate.isNotEmpty && startToDate.isNotEmpty) {
              fromDateToQuery =
                  "${formatYYYYMMDD.format(formatDDMMYYYY.parse(startFromDate))}00:00";

              DateTime date2 = formatDDMMYYYY.parse(startToDate);

              // Create a DateTime object and add one day
              DateTime calendar2 = date2.add(Duration(days: 1));

              String oneDayAfter = "${formatYYYYMMDD.format(calendar2)}00:00";
              toDateToQuery = oneDayAfter;
            }
          } catch (e) {
            print("error in loadData : ${e}");
          }
          List<ChapterModel> chapterList =
              await CourseDBHelper.getPerformanceParentData(
                  subjectCode: selectedSubjectCode ?? "",
                  userCode: SessionManager.instance.userModel.userCode ?? "",
                  FromDate: fromDateToQuery,
                  ToDate: toDateToQuery);
          AppLogger.log("loadData chapterList : ${chapterList}");
          commit(state.copyWith(chapterList: chapterList));
        }
        break;
      case "1": //ATTENDANCE
        {
          try {
            int lectureType = int.tryParse(SessionManager
                        .instance.appConfigurationModel?.lectureScheduleType ??
                    "3") ??
                3;
            String fromDate = "", toDate = "";
            if (startFromDate.isNotEmpty && startToDate.isNotEmpty) {
              fromDate =
                  formatYYYYMMDD.format(formatDDMMYYYY.parse(startFromDate));
              toDate = formatYYYYMMDD.format(DateTime.now());
            }
            List<AttendanceSummaryModel> attendanceList =
                await CourseDBHelper.getAttendanceSummaryList(
                    subjectCode: selectedSubjectCode ?? "",
                    fromDate: fromDate,
                    toDate: toDate,
                    lectureScheduleType: lectureType);

            commit(state.copyWith(attendanceList: attendanceList));
          } catch (e) {}
        }
        break;
    }
  }*/

  contentRestore(String url) async {
    try {
      await setUserActivityContentData();
    } catch (e) {
      initializeDatesSubjectCode();
    }
  }

  setUserActivityContentData() async {
    String? lastModDate = pref.contentRestoreLastDownloadDate;
    bool responseIsEmpty = true;
    var url = sprintf(
        "${SessionManager.instance.appConfigurationModel?.apiRootUrl ?? MtConstants.baseUrl}lmsService/getContentAccessDetails?userCode=%1\$s&productCode=%2\$s",
        [
          SessionManager.instance.userModel.userCode,
          SessionManager.instance.selectedProduct.productCode
        ]);

    if (lastModDate?.isNotEmpty == true) {
      lastModDate = EncryptionManager.instance.encodeString(lastModDate ?? "");
      url = sprintf(
          "${SessionManager.instance.appConfigurationModel?.apiRootUrl ?? MtConstants.baseUrl}lmsService/getContentAccessDetails?userCode=%1\$s&productCode=%2\$s&lutd=%3\$s",
          [
            SessionManager.instance.userModel.userCode,
            SessionManager.instance.selectedProduct.productCode,
            lastModDate
          ]);
    }

    await _homeRepository.getServiceData(url).then((value) async {
      List<UserActivityContentDetailModel> contentActivityList =
          List<UserActivityContentDetailModel>.from(value.data["ContentData"]
              .map((x) => UserActivityContentDetailModel.fromJson(x)));

      String date = value.data["ludt"] ?? "";

      if (date.isNotEmpty) {
        pref.contentRestoreLastDownloadDate = date;
      }

      if (contentActivityList.length > 0) {
        responseIsEmpty = false;
        for (UserActivityContentDetailModel contentActivity
            in contentActivityList) {
          CourseDBHelper.dbPath = await getProductDatabasePath() ?? '';
          CourseDBHelper.dbName =
              '${SessionManager.instance.selectedProduct.productCode}.db';
          bool isUpdated = await CourseDBHelper
              .insertStudentContentActivityIndividualDetails(
                  contentActivity, 1);
          int accessCount = await CourseDBHelper.getStudentActivityAccessCount(
              productContentCode: contentActivity.productContentCode ?? "",
              userCode: SessionManager.instance.userModel.userCode ?? "",
              batchCode: contentActivity.batchCode ?? "",
              centerCode: contentActivity.centerCode ?? "");

          if (!isUpdated) {
            accessCount += 1;
            await CourseDBHelper.manipulateStudentContentActivitySummaryDetails(
                contentActivity, accessCount.toString(), "");
          }
        }
      }
    });
    if (!responseIsEmpty) {
      pref.isPerformanceRestoreAfterQRCode = false;
      await initializeDatesSubjectCode();
    } else {
      await setUserActivityContentData();
    }
  }

  initializeDatesSubjectCode() async {
    CourseDBHelper.dbPath = await getProductDatabasePath() ?? '';
    CourseDBHelper.dbName =
        '${SessionManager.instance.selectedProduct.productCode}.db';
    List<SubjectListModel>? subjectList = await CourseDBHelper.getSubjectList(
        subjectCodes:
            SessionManager.instance.selectedProduct.subjectCodes.toString(),
        userCode: SessionManager.instance.userModel.userCode);

    List<SubjectListModel> list = await sortSubjects(subjectList ?? []);
    selectedSubjectCode = list.first.subjectCode;
    subjectProgressColor = list.first.subjectColor;
    pref.selectedFromDate = "";
    pref.toDateToday = "";
  }

  Future<List<SubjectListModel>> sortSubjects(
      List<SubjectListModel> list) async {
    list.sort((SubjectListModel o1, SubjectListModel o2) {
      double i1 = double.tryParse(o1.percentage.toString()) ?? 0;
      double i2 = double.tryParse(o2.percentage.toString()) ?? 0;
      return i2.compareTo(i1);
    });
    return list;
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

  Future<double?> goToPerformanceCourseScreen() async {
    List<SubjectListModel>? subjectList = SessionManager.instance.listSubject;
    double? maxChartY;
    maxChartY = await getMaxChartYValue(subjectList);
    commit(state.copyWith(
        status: PerformanceStatus.valid,
        listSubject: subjectList,
        maxChartY: maxChartY));
    return maxChartY;
  }

  Future<double> getMaxChartYValue(List<SubjectListModel> subjectList) async {
    double maxY = 0.0;

    for (var element in subjectList) {
      maxY = (element.percentage ?? 0.0) > maxY
          ? (element.percentage ?? 0.0)
          : maxY;
    }

    return maxY;
  }

  Future<bool> handleChartPointer(SubjectListModel value) async {
    try {
      selectedSubjectCode = value.subjectCode;
      await loadData();
      return true;
    } catch (e) {
      return false;
    }
    return false;
  }

  Future<void> handleActiveExpansionChanged(String? chapterCode) async {
    CourseDBHelper.dbPath = await getProductDatabasePath() ?? '';
    CourseDBHelper.dbName =
        '${SessionManager.instance.selectedProduct.productCode}.db';

    List<ActivityChildModel> childList =
        await CourseDBHelper.getPerformanceChildData(
            subjectCode: selectedSubjectCode ?? "",
            chapterCode: chapterCode ?? "",
            userCode: SessionManager.instance.userModel.userCode ?? "",
            fromDate: "",
            toDate: "");

    commit(state.copyWith(activityChildList: childList));
  }

  Future<ProductContentDetailModel?> handleViewSoluction(
      ActivityChildModel? activityChild, String? moduleName) async {
    CourseDBHelper.dbPath = await getProductDatabasePath() ?? '';
    CourseDBHelper.dbName =
        '${SessionManager.instance.selectedProduct.productCode}.db';

    return await CourseDBHelper.getTestDetailsToViewSolution(
        activityChild?.testCode ?? "",
        SessionManager.instance.userModel.userCode ?? "");
  }

  Future<TestModel?> getTestCodeWiseTestList(
      ProductContentDetailModel? model) async {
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

  void onChangeProgress(bool value) {
    var isPerformance = value;
    commit(state.copyWith(isPerformance: isPerformance));
  }
}

import 'dart:async';
import 'dart:convert';
import 'dart:io';

import 'package:archive/archive.dart';
import 'package:dio/src/response.dart';
import 'package:intl/intl.dart';
import 'package:mtcomman/helpers/db_helper/db_helper.dart';
import 'package:path_provider/path_provider.dart';
import 'package:mtcomman/helpers/app_common.dart';
import 'package:mtcomman/helpers/app_message.dart';
import 'package:mtcomman/helpers/db_helper/test_db_helper.dart';
import 'package:mtcomman/models/VNoteModel.dart';
import 'package:mtcomman/models/lms_model.dart';
import 'package:mtcomman/models/test_model.dart';
import 'package:mtcomman/models/user_activity_lecture_details_model.dart';
import 'package:robomate/repository/auth_repo.dart';
import 'package:mtcomman/utils/enums/test_content_restore_service_type.dart';
import 'package:mtcomman/utils/session_manager.dart';
import 'package:sprintf/sprintf.dart';
import 'package:sqflite/sqflite.dart';

import 'package:mtcomman/helpers/db_helper/course_db_helper.dart';
import 'package:mtcomman/models/chapter_activation_model.dart';
import 'package:mtcomman/models/lecture_model.dart';
import 'package:mtcomman/models/lesson_plan_model.dart';
import 'package:mtcomman/models/product_model.dart';
import 'package:mtcomman/models/questiom_image_model.dart';
import 'package:mtcomman/models/question_model.dart';
import 'package:mtcomman/models/user_activity_content_details_model.dart';
import 'package:mtcomman/models/user_activity_test_details_model.dart';
import 'package:mtcomman/models/user_batch_model.dart';
import 'package:mtcomman/models/user_model.dart';
import '../repository/home_repo.dart';
import '../repository/sync_repo.dart';
import 'package:mtcomman/utils/course_db_table_column.dart';
import '../utils/encryption_manager.dart';
import 'package:mtcomman/utils/enums/question_type.dart';
import 'package:mtcomman/utils/mt_constants.dart';
import 'package:mtcomman/utils/utils.dart';
import 'package:mtcomman/bloc/base_bloc.dart';

enum SyncStatus {
  invalid,
  valid,
}

// State
class SyncState {
  SyncStatus status;
  String? dlSubTitle;

  bool? dlContentDetailsEnable;
  bool? dlContentIconVisible;

  bool? upActivityEnabled = true;
  bool? upActivityIconVisible = false;

  bool? upAttendanceEnabled = true;
  bool? upAttendanceIconVisible = false;

  bool? upTestScoreEnabled = true;
  bool? upTestScoreIconVisible = false;

  bool? dlTestEnabled = true;
  bool? dlTestIconVisible = false;

  bool? dlLectureEnabled = true;
  bool? dlLectureIconVisible = false;

  bool? dlTestActivationEnabled = true;
  bool? dlTestActivationIconVisible = false;

  bool? dlChapterActivationEnabled = false;
  bool? dlChapterActivationIconVisible = false;

  bool? dlBatchDetailsTick = false;
  bool? dlProductDetailsTick = false;
  bool? dlUserDetailsTick = false;
  bool? dlRestoreTick = false;

  String? updateContentSubTitle;
  String? updateLectureSubTitle;
  String? updateNewTestSubTitle;
  String? updateChapterActivationSubTitle;
  String? updateTestActivationSubTitle;
  List<UserActivityTestDetailModel>? testList;
  List<UserActivityContentDetailModel>? activityList;
  List<UserActivityLectureDetailModel>? lectureList;
  SyncState(
      {this.status = SyncStatus.invalid,
      this.dlSubTitle,
      this.dlContentDetailsEnable,
      this.dlContentIconVisible,
      this.upActivityEnabled,
      this.upActivityIconVisible,
      this.upAttendanceEnabled,
      this.upAttendanceIconVisible,
      this.upTestScoreEnabled,
      this.upTestScoreIconVisible,
      this.dlTestEnabled,
      this.dlTestIconVisible,
      this.dlLectureEnabled,
      this.dlLectureIconVisible,
      this.dlTestActivationEnabled,
      this.dlTestActivationIconVisible,
      this.dlChapterActivationEnabled,
      this.dlChapterActivationIconVisible,
      this.dlBatchDetailsTick,
      this.dlProductDetailsTick,
      this.dlUserDetailsTick,
      this.dlRestoreTick,
      this.testList,
      this.activityList,
      this.lectureList,
      this.updateContentSubTitle,
      this.updateLectureSubTitle,
      this.updateNewTestSubTitle,
      this.updateChapterActivationSubTitle,
      this.updateTestActivationSubTitle});

  SyncState copyWith(
      {SyncStatus? status,
      String? dlSubTitle,
      bool? dlContentDetailsEnable,
      bool? dlContentIconVisible,
      bool? upActivityEnabled,
      bool? upActivityIconVisible,
      bool? upAttendanceEnabled,
      bool? upAttendanceIconVisible,
      bool? upTestScoreEnabled,
      bool? upTestScoreIconVisible,
      bool? dlTestEnabled,
      bool? dlTestIconVisible,
      bool? dlLectureEnabled,
      bool? dlLectureIconVisible,
      bool? dlTestActivationEnabled,
      bool? dlTestActivationIconVisible,
      bool? dlChapterActivationEnabled,
      bool? dlChapterActivationIconVisible,
      bool? dlBatchDetailsTick,
      bool? dlProductDetailsTick,
      bool? dlUserDetailsTick,
      bool? dlRestoreTick,
      List<UserActivityTestDetailModel>? testList,
      List<UserActivityContentDetailModel>? activityList,
      List<UserActivityLectureDetailModel>? lectureList,
      String? updateContentSubTitle,
      String? updateLectureSubTitle,
      String? updateNewTestSubTitle,
      String? updateChapterActivationSubTitle,
      String? updateTestActivationSubTitle}) {
    return SyncState(
        status: status ?? this.status,
        dlSubTitle: dlSubTitle ?? this.dlSubTitle,
        dlContentDetailsEnable:
            dlContentDetailsEnable ?? this.dlContentDetailsEnable,
        dlContentIconVisible: dlContentIconVisible ?? this.dlContentIconVisible,
        upActivityEnabled: upActivityEnabled ?? this.upActivityEnabled,
        upActivityIconVisible:
            upActivityIconVisible ?? this.upActivityIconVisible,
        upAttendanceEnabled: upAttendanceEnabled ?? this.upAttendanceEnabled,
        upAttendanceIconVisible:
            upAttendanceIconVisible ?? this.upAttendanceIconVisible,
        upTestScoreEnabled: upTestScoreEnabled ?? this.upTestScoreEnabled,
        upTestScoreIconVisible:
            upTestScoreIconVisible ?? this.upTestScoreIconVisible,
        dlTestEnabled: dlTestEnabled ?? this.dlTestEnabled,
        dlTestIconVisible: dlTestIconVisible ?? this.dlTestIconVisible,
        dlLectureEnabled: dlLectureEnabled ?? this.dlLectureEnabled,
        dlLectureIconVisible: dlLectureIconVisible ?? this.dlLectureIconVisible,
        dlTestActivationEnabled:
            dlTestActivationEnabled ?? this.dlTestActivationEnabled,
        dlTestActivationIconVisible:
            dlTestActivationIconVisible ?? this.dlTestActivationIconVisible,
        dlChapterActivationEnabled:
            dlChapterActivationEnabled ?? this.dlChapterActivationEnabled,
        dlChapterActivationIconVisible: dlChapterActivationIconVisible ??
            this.dlChapterActivationIconVisible,
        dlBatchDetailsTick: dlBatchDetailsTick ?? this.dlBatchDetailsTick,
        dlProductDetailsTick: dlProductDetailsTick ?? this.dlProductDetailsTick,
        dlUserDetailsTick: dlUserDetailsTick ?? this.dlUserDetailsTick,
        dlRestoreTick: dlRestoreTick ?? this.dlRestoreTick,
        testList: testList ?? this.testList,
        activityList: activityList ?? this.activityList,
        lectureList: lectureList ?? this.lectureList,
        updateContentSubTitle:
            updateContentSubTitle ?? this.updateContentSubTitle,
        updateLectureSubTitle:
            updateLectureSubTitle ?? this.updateLectureSubTitle,
        updateNewTestSubTitle:
            updateNewTestSubTitle ?? this.updateNewTestSubTitle,
        updateChapterActivationSubTitle: updateChapterActivationSubTitle ??
            this.updateChapterActivationSubTitle,
        updateTestActivationSubTitle:
            updateTestActivationSubTitle ?? this.updateTestActivationSubTitle);
  }

  @override
  String toString() {
    return 'SyncState { status: $status }';
  }
}

class SyncBloc extends BaseCubit<SyncState> {
  SyncBloc() : super(initialValue: SyncState());

  final DateFormat formatter = DateFormat('yyyy-MM-dd');
  final DateFormat formateYYYYMMDDHHMMSS = DateFormat('yyyy-MM-ddTHH:mm:ss');
  final DateFormat formateDMYH = DateFormat('dd MMM yyyy HH:mm:ss');
  final DateFormat formateYMD = DateFormat('yyyy-MM-dd HH:mm:ss');
  final HomeRepository _homeRepository = HomeRepository();
  final SyncRepository syncRepository = SyncRepository();
  final AuthRepository _authRepository = AuthRepository();

  List<UserActivityTestDetailModel>? testList = [];
  // List<UserActivityContentDetailModel>? contentActivityDetailsList = [];
  String updatedDBVersion = "1.0";
  Future<String> getContentStructure(
      {String? dates, String? courseId, String? productId}) async {
    String? testCode = "false";
    String updateDataCounts = "";
    await _homeRepository
        .getContentStructure(date: dates ?? "", courseId: courseId ?? "")
        .then((value) async {
      try {
        LMSModel model = LMSModel.fromJson(value.data);
        CourseDBHelper.insertContentStructure(model);
        updateDataCounts =
            "#${model.addContentStructure?.subject?.length},${model.deleteContentStructure?.subject?.length},${model.addContentStructure?.chapter?.length} ,${model.deleteContentStructure?.chapter?.length},${model.addContentStructure?.topic?.length} ,${model.deleteContentStructure?.topic?.length},${model.addContentStructure?.subTopic?.length} ,${model.deleteContentStructure?.subTopic?.length},${model.addContentStructure?.module?.length},${model.deleteContentStructure?.module?.length},${model.addContentStructure?.lessonPlan?.length},${model.deleteContentStructure?.lessonPlan?.length}";
        if (model.courseVersion != null) {
          updateDataCounts = updateDataCounts + model.courseVersion.toString();
        }
        if (model.addContentStructure?.testCodes != null) {
          testCode = model.addContentStructure?.testCodes.toString();
        } else {
          testCode = "true";
        }
      } catch (e) {
        AppLogger.log(e.toString());
      }
    });
    String downloadSubTitle = "";
    String? date = pref.contentStructureLastDownloadDate;
    if (date != null) {
      downloadSubTitle =
          "Last Update ${formateDMYH.format(formateYMD.parse(date ?? ""))}";
    }
    AppMessage.successMessage("Your data has been successfully updated.");
    pref.contentStructureDownloadDiff = 0;
    commit(
        state.copyWith(status: SyncStatus.valid, dlSubTitle: downloadSubTitle));
    return ((testCode ?? "false") + updateDataCounts);
  }

  Future<String> setCourseStructure(data) async {
    String? testCode = "false";
    String updateDataCounts = "";
    try {
      LMSModel model = LMSModel.fromJson(data);
      CourseDBHelper.insertContentStructure(model);
      updateDataCounts =
          "#${model.addContentStructure?.subject?.length},${model.deleteContentStructure?.subject?.length},${model.addContentStructure?.chapter?.length} ,${model.deleteContentStructure?.chapter?.length},${model.addContentStructure?.topic?.length} ,${model.deleteContentStructure?.topic?.length},${model.addContentStructure?.subTopic?.length} ,${model.deleteContentStructure?.subTopic?.length},${model.addContentStructure?.module?.length},${model.deleteContentStructure?.module?.length},${model.addContentStructure?.lessonPlan?.length},${model.deleteContentStructure?.lessonPlan?.length}";
      if (model.courseVersion != null) {
        updateDataCounts = updateDataCounts + model.courseVersion.toString();
      }
      if (model.addContentStructure?.testCodes != null) {
        testCode = model.addContentStructure?.testCodes.toString();
      } else {
        testCode = "true";
      }
    } catch (e) {
      AppLogger.log(e.toString());
    }

    return ((testCode ?? "false") + updateDataCounts);
  }

  setDownloadIcon() {
    bool dlContentDetailEnabled = false;
    bool dlContainerIconVisible = false;

    bool dlTestEnabled = false;
    bool dlTestIconVisible = false;

    bool dlLectureEnabled = false;
    bool dlLectureIconVisible = false;

    bool dlTestActivationEnabled = false;
    bool dlTestActivationIconVisible = false;

    bool dlChapterActivationEnabled = false;
    bool dlChapterActivationIconVisible = false;
    String downLoadSubMsg = "";
    // Content Structure setting
    if (pref.contentStructureDownloadDiff != null) {
      if (pref.contentStructureDownloadDiff! > 0 ||
          pref.contentStructureDownloadDiff! == -1) {
        dlContentDetailEnabled = true;
        dlContainerIconVisible = true;
      } else {
        dlContentDetailEnabled = false;
        dlContainerIconVisible = false;
      }
    }
    // New Test setting
    if (pref.testDownloadDiff != null) {
      if (pref.testDownloadDiff! > 0 || pref.testDownloadDiff! == -1) {
        dlTestEnabled = true;
        dlTestIconVisible = true;
      } else {
        dlTestEnabled = false;
        dlTestIconVisible = false;
      }
    }

    // Lecture schedule setting

    if (pref.lectureDownloadDiff != null) {
      if (pref.lectureDownloadDiff! > 0 || pref.lectureDownloadDiff! == -1) {
        dlLectureEnabled = true;
        dlLectureIconVisible = true;
      } else {
        dlLectureEnabled = false;
        dlLectureIconVisible = false;
      }
    }

    // Test activation setting
    if (pref.testActivationDownloadDiff != null) {
      if (pref.testActivationDownloadDiff! > 0 ||
          pref.testActivationDownloadDiff! == -1) {
        dlTestActivationEnabled = true;
        dlTestActivationIconVisible = true;
      } else {
        dlTestActivationEnabled = false;
        dlTestActivationIconVisible = false;
      }
    }

    // Chapter activation setting
    if (pref.chapterActivationDownloadDiff != null) {
      if (pref.chapterActivationDownloadDiff! > 0 ||
          pref.chapterActivationDownloadDiff! == -1) {
        dlChapterActivationEnabled = true;
        dlChapterActivationIconVisible = true;
      } else {
        dlChapterActivationEnabled = false;
        dlChapterActivationIconVisible = false;
      }
    }

    // Main all Download setting
    if (pref.contentStructureDownloadDiff != null) {
      if (pref.contentStructureDownloadDiff! > 0 ||
          pref.testDownloadDiff! > 0 ||
          pref.lectureDownloadDiff! > 0 ||
          pref.testActivationDownloadDiff! > 0 ||
          pref.chapterActivationDownloadDiff! > 0) {
        downLoadSubMsg =
            "Tap the \'download\' icon against each item to update.";
      } else {
        downLoadSubMsg = "No data available to download.";
      }
    }
    var csLastDownloadDate = pref.contentStructureLastDownloadDate;
    var llDownloadDate = pref.lectureLastDownloadDate;
    var tlDownloadDate = pref.testLastDownloadDate;
    var tADownloadDate = pref.testActivationLastDownloadDate;
    var cADownloadDate = pref.chapterActivationLastDownloadDate;

    String? updateContentSubTitle;
    String? updateLectureSubTitle;
    String? updateNewTestSubTitle;
    String? updateTestActivationSubTitle;
    String? updateChapterActivationSubTitle;
    try {
      updateContentSubTitle = csLastDownloadDate != null
          ? "Last Update ${formateDMYH.format(formateYMD.parse(csLastDownloadDate ?? ""))}"
          : "";
      updateLectureSubTitle = llDownloadDate != null
          ? "Last Update ${formateDMYH.format(formateYMD.parse(llDownloadDate ?? ""))}"
          : "";
      updateNewTestSubTitle = tlDownloadDate != null
          ? "Last Update ${formateDMYH.format(formateYMD.parse(tlDownloadDate ?? ""))}"
          : "";

      updateTestActivationSubTitle = tADownloadDate != null
          ? "Last Update ${formateDMYH.format(formateYMD.parse(tADownloadDate ?? ""))}"
          : "";
      updateChapterActivationSubTitle = cADownloadDate != null
          ? "Last Update ${formateDMYH.format(formateYMD.parse(cADownloadDate ?? ""))}"
          : "";
    } catch (e) {
      AppLogger.log("error in fetchTestData : ${e}");
    }
    commit(state.copyWith(
        status: SyncStatus.valid,
        dlSubTitle: downLoadSubMsg,
        dlContentDetailsEnable: dlContentDetailEnabled,
        dlContentIconVisible: dlContainerIconVisible,
        dlTestEnabled: dlTestEnabled,
        dlTestIconVisible: dlTestIconVisible,
        dlLectureEnabled: dlLectureEnabled,
        dlLectureIconVisible: dlLectureIconVisible,
        dlTestActivationEnabled: dlTestActivationEnabled,
        dlTestActivationIconVisible: dlTestActivationIconVisible,
        dlChapterActivationEnabled: dlChapterActivationEnabled,
        dlChapterActivationIconVisible: dlChapterActivationIconVisible,
        updateContentSubTitle:
            csLastDownloadDate != null ? updateContentSubTitle : "",
        updateLectureSubTitle:
            llDownloadDate != null ? updateLectureSubTitle : "",
        updateNewTestSubTitle:
            tlDownloadDate != null ? updateNewTestSubTitle : "",
        updateTestActivationSubTitle: updateTestActivationSubTitle ?? ""));
  }

  Future<String?> getProductDatabasePath() async {
    try {
      String? externalDir = await getDatabasesPath();
      if (Platform.isIOS) {
        externalDir = (await getApplicationSupportDirectory()).path;
      }
      String directory =
          "$externalDir${Platform.pathSeparator}${SessionManager.instance.selectedProduct.productCode}";
      return directory;
    } catch (e) {
      AppLogger.log(e.toString());
      return null;
    }
  }

  fetchTestData() async {
    CourseDBHelper.dbPath = await getProductDatabasePath() ?? '';
    CourseDBHelper.dbName =
        '${SessionManager.instance.selectedProduct.productCode}.db';

    List<UserActivityTestDetailModel> testList =
        await CourseDBHelper.getStudentTestDetails(
                testCode: "",
                userCode: SessionManager.instance.userModel.userCode ?? "") ??
            [];

    setDownloadIcon();
    commit(state.copyWith(
      testList: testList,
      upTestScoreEnabled: testList.isNotEmpty ? true : false,
    ));
  }

  fetchActivityData() async {
    CourseDBHelper.dbPath = await getProductDatabasePath() ?? '';
    CourseDBHelper.dbName =
        '${SessionManager.instance.selectedProduct.productCode}.db';
    List<UserActivityContentDetailModel> activityList = [];
    await CourseDBHelper.getStudentActivityDetails(
            SessionManager.instance.userModel.userCode ?? "", "")
        .then((value) {
      activityList = value ?? [];
    });

    commit(state.copyWith(
        activityList: activityList,
        upActivityEnabled: activityList.isNotEmpty ? true : false));
  }

  fetchLectureAttendanceData() async {
    CourseDBHelper.dbPath = await getProductDatabasePath() ?? '';
    CourseDBHelper.dbName =
        '${SessionManager.instance.selectedProduct.productCode}.db';
    List<UserActivityLectureDetailModel>? contentList =
        await CourseDBHelper.getLectureDetails(
            lectureCode: "",
            userCode: SessionManager.instance.userModel.userCode ?? "");

    commit(state.copyWith(
        lectureList: contentList,
        upAttendanceEnabled: contentList?.isNotEmpty == true ? true : false));
  }

  Future<bool> getCoursePath() async {
    try {
      final String? externalDir = await getUnZipTempDirectory();
      String directory =
          "$externalDir${Platform.pathSeparator}${SessionManager.instance.selectedProduct.productCode}.zip";

      return await _homeRepository.getCoursePath().then((value) async {
        AppLogger.log("getCoursePath :${value.data['coursedbpath']}");
        AppLogger.log("getCoursePath externalDir  path :$directory");

        pref.contentStructureLastDownloadDate = value.data["ludt"];
        pref.testLastDownloadDate = value.data["ludt"];

        return await downloadCourse(
          url: value.data['coursedbpath'],
          destinationFileName: directory,
        );
      });
    } catch (e) {
      rethrow;
    }
  }

  Future<bool> downloadCourse({
    required String url,
    required String destinationFileName,
  }) async {
    try {
      var completer =
          Completer<bool>(); // Completer to handle asynchronous result
      String? externalDir = await getDatabasesPath();
      if (Platform.isIOS) {
        externalDir = (await getApplicationSupportDirectory()).path;
      }
      String directory = "$externalDir${Platform.pathSeparator}";

      double progress = 0;

      await _homeRepository.downloadCourseDB(url, destinationFileName,
          (received, total) async {
        if (total != -1) {
          progress = (received / total) * 100;
          AppLogger.log("${progress.toStringAsFixed(0)}%");
          if (progress == 100) {
            // Call the unzipAndDeleteFile method and complete the completer
            completer.complete(
                await unzipAndDeleteFile(destinationFileName, directory));
          }
        }
      });
      // Wait for the completer to complete and return its result
      return await completer.future;
    } catch (e) {
      AppLogger.log('Error downloading course: ${e}');
      // Rethrow the error to be handled elsewhere.
      rethrow;
    }
  }

  Future<bool> unzipAndDeleteFile(
      String zipFilePath, String extractToPath) async {
    try {
      final File zipFile = File(zipFilePath);
      final bytes = await zipFile.readAsBytes();
      final Archive archive = ZipDecoder().decodeBytes(bytes);

      for (final ArchiveFile file in archive) {
        final String filename = file.name;
        if (file.isFile) {
          final data = file.content as List<int>;
          File('$extractToPath/$filename')
            ..createSync(recursive: true)
            ..writeAsBytesSync(data);
        } else {
          Directory('$extractToPath/$filename').create(recursive: true);
        }
      }

      await zipFile.delete(); // Delete the zip file after extraction.
      return true;
    } catch (e) {
      AppLogger.log('Error unzipping and deleting file: $e');
      return false;
    }
  }

  Future<String?> getUnZipTempDirectory() async {
    try {
      // Get the external storage directory
      Directory? externalDir = Platform.isAndroid
          ? await getExternalStorageDirectory()
          : await getApplicationSupportDirectory();

      String directory =
          "${externalDir?.path}${Platform.pathSeparator}unZipTemp${Platform.pathSeparator}";
      AppLogger.log('getUnZipTempDirectory Path: $directory');
      return directory;
    } catch (e) {
      AppLogger.log('Error creating getUnZipTempDirectory: $e');
      return null;
    }
  }

  Future<bool> updateContent() async {
    String? lastModDate = pref.contentStructureLastDownloadDate;
    if (lastModDate != null) {
      AppLogger.log("updateContent getContentStructure");
      await getContentStructure(
          dates: lastModDate,
          courseId: SessionManager.instance.selectedProduct.courseCode,
          productId: SessionManager.instance.selectedProduct.productCode);
      AppMessage.successMessage("Your data has been successfully updated.");
      setDownloadIcon();
      pref.contentStructureDownloadDiff = 0;
      return true;
    } else {
      AppLogger.log("updateContent getCoursePath");
      await getCoursePath();
      setDownloadIcon();
      return true;
    }
  }

  Future<String> getVersionUpdate() async {
    String content = "";
    await _homeRepository
        .getVersionUpdate(
            currentVersion: pref.dbVersion,
            productCode: SessionManager.instance.selectedProduct.productCode)
        .then((value) async {
      content = await setCourseStructure(value.data);
    });
    return content;
  }

  getServiceData(String url,{required Function(int received, int total) onProgress}) async {
    await _homeRepository.getServiceData(url).then((value) async {
      if (!(pref.isUATProduct == true)) {
        TestModel test = TestModel();
        test.testTypeCode = value.data["TestTypeCode"];
        test.subjectiveTestHtml = value.data["SubjectiveTestHtml"];
        test.isPPTSolution = value.data["IsPPTSolution"];
        test.paperQuestionCode = value.data["PaperQuestionCode"];
        test.testName = value.data["TestName"];
        test.paperTotalMarks = value.data["PaperTotalMarks"];
        test.paperName = value.data["PaperName"];
        test.testCode = value.data["TestCode"];
        test.testDirections = value.data["TestDirections"];
        test.paperTotalQuestion = value.data["PaperTotalQuestion"];
        test.testTypeName = value.data["TestTypeName"];
        test.isAVSolution = value.data["IsAVSolution"];
        test.isTextSolution = value.data["IsTextSolution"];
        test.paperTotalDuration = value.data["PaperTotalDuration"];
        test.instructions = value.data["Instructions"];
        test.difficultyLevel = value.data["DifficultyLevel"];
        test.testCategoryCode = value.data["TestCategoryCode"];
        test.pQMarks = value.data["PQMarks"];
        test.paperCode = value.data["PaperCode"];
        test.isQuestionUpdate = value.data["QuestionUpdate"];
        setTestDetailAfterDbUpdate(test);
      } else {
        await setUserTestDetails(value,onProgress: (received, total) {
          onProgress(received, total);
        });
      }
    });
  }

  setTestDetailAfterDbUpdate(TestModel testModel) async {
    CourseDBHelper.dbPath = await getProductDatabasePath() ?? '';
    CourseDBHelper.dbName =
        '${SessionManager.instance.selectedProduct.productCode}.db';

    await CourseDBHelper.updateTestDetails(testModel);
  }

  Future<List<TestModel>> setUserTestDetails(Response value,{required Function(int received, int total) onProgress}) async {
    List<TestModel> testList = [];

    for (var data in value.data["add"]) {
      TestModel test = TestModel();

    test.testTypeCode = data["TestTypeCode"];
    test.subjectiveTestHtml = data["SubjectiveTestHtml"];
    test.isPPTSolution = data["IsPPTSolution"];
    test.paperQuestionCode = data["PaperQuestionCode"];
    test.testName = data["TestName"];
    test.paperTotalMarks = data["PaperTotalMarks"].toString();
    test.paperName = data["PaperName"];
    test.testCode = data["TestCode"];
    test.testDirections = data["TestDirections"];
    test.paperTotalQuestion = data["PaperTotalQuestion"].toString();
    test.testTypeName = data["TestTypeName"];
    test.isAVSolution = data["IsAVSolution"];
    test.isTextSolution = data["IsTextSolution"];
    test.paperTotalDuration =int.tryParse( data["PaperTotalDuration"]??"0");
    test.instructions = data["Instructions"];
    test.difficultyLevel = data["DifficultyLevel"];
    test.testCategoryCode = data["TestCategoryCode"];
    test.pQMarks = data["PQMarks"];
    test.paperCode = data["PaperCode"];
    test.isQuestionUpdate = data["QuestionUpdate"];

    testList.add(test);
  }

  for (var data in value.data["upd"]) {
    TestModel test = TestModel();

    test.testTypeCode = data["TestTypeCode"];
    test.subjectiveTestHtml = data["SubjectiveTestHtml"];
    test.isPPTSolution = data["IsPPTSolution"];
    test.paperQuestionCode = data["PaperQuestionCode"];
    test.testName = data["TestName"];
    test.paperTotalMarks = data["PaperTotalMarks"].toString();
    test.paperName = data["PaperName"];
    test.testCode = data["TestCode"];
    test.testDirections = data["TestDirections"];
    test.paperTotalQuestion = data["PaperTotalQuestion"].toString();
    test.testTypeName = data["TestTypeName"];
    test.isAVSolution = data["IsAVSolution"];
    test.isTextSolution = data["IsTextSolution"];
    test.paperTotalDuration =int.tryParse( data["PaperTotalDuration"]??"0");
    test.instructions = data["Instructions"];
    test.difficultyLevel = data["DifficultyLevel"];
    test.testCategoryCode = data["TestCategoryCode"];
    test.pQMarks = data["PQMarks"];
    test.paperCode = data["PaperCode"];
    test.isQuestionUpdate = data["QuestionUpdate"];

      testList.add(test);
    }

    /*  List<String> deleteList = value.data['del'].map((x) => x.toString());

    for (String testCode in deleteList) {
      await CourseDBHelper.deleteTestDetails(testCode);
    }*/
    String lastDownloadDate = value.data['ludt'] ?? "";
    if (lastDownloadDate.isNotEmpty) {
      pref.testLastDownloadTempDate = lastDownloadDate;
    }

    if (testList.isNotEmpty) {
      await CourseDBHelper.manipulateTestData(testList);
    }
    if (!(pref.isUATProduct == true)) {
      CourseDBHelper.dbPath = await getProductDatabasePath() ?? '';
      CourseDBHelper.dbName =
          '${SessionManager.instance.selectedProduct.productCode}.db';
      CourseDBHelper.updateDatabaseVersion(
          versionCode: updatedDBVersion,
          userCode: SessionManager.instance.userModel.userCode,
          productCode: SessionManager.instance.selectedProduct.productCode);
    }
    if (!(SessionManager.instance.selectedProduct.isOnline == true)) {
    var totalList=testList.length-1;
      for (int i = 0; i < testList.length; i++) {
        try {
          onProgress(i,totalList);
          await syncRepository
              .getTestQuestionDetails(
                  date: "Downloading Test ${i + 1} of ${testList.length}",
                  testCode: testList.elementAtOrNull(i)?.testCode)
              .then((value) async {
            testList.removeLast();

            if (testList.length > 0) {
              await setUserTestQuestionData(value);
              pref.testDownloadDiff = 0;
            } else {
              var tempDate = pref.testLastDownloadTempDate;
              if (tempDate?.isNotEmpty == true) {
                pref.testLastDownloadTempDate = tempDate;
                try {
                  String? lastDate = pref.testLastDownloadTempDate;
                  String data =
                      formateDMYH.format(formateYMD.parse(lastDate ?? ""));
                  if (lastDate?.isNotEmpty == true) {
                    commit(state.copyWith(
                        updateNewTestSubTitle: "Last Update ${data}"));
                  }
                } catch (e) {}
              }
              pref.testDownloadDiff = 0;
            }
          });
        } catch (e) {}
      }
    } else {
      var tempDate = pref.testLastDownloadTempDate;
      if (tempDate?.isNotEmpty == true) {
        pref.testLastDownloadTempDate = tempDate;
        try {
          String? lastDate = pref.testLastDownloadTempDate;
          String data = formateDMYH.format(formateYMD.parse(lastDate ?? ""));
          if (lastDate?.isNotEmpty == true) {
            commit(
                state.copyWith(updateNewTestSubTitle: "Last Update ${data}"));
          }
        } catch (e) {}
      }
    }
    pref.testDownloadDiff = 0;
    setDownloadIcon();

    return testList;
  }

  Future<bool> handleUpdateLecture() async {
    try {
      await syncRepository
          .getUserLectureScheduleDetails(
              date: pref.lectureLastDownloadDate,
              userCode: SessionManager.instance.userModel.userCode,
              courseCode: SessionManager.instance.selectedProduct.courseCode)
          .then((value) {
        setUserLectureDetails(value.data);
        AppMessage.successMessage("Your data has been successfully updated.");
        setDownloadIcon();
        return true;
      });
    } catch (e) {
      return false;
    }
    pref.lectureDownloadDiff = 0;
    return false;
  }

  setUserLectureDetails(data) async {
    List<LectureModel> lectureList = [];

    List<LectureModel> addLectureList = List<LectureModel>.from(
        data["add"].map((x) => LectureModel.fromJson(x)));
    lectureList.addAll(addLectureList);
    List<LectureModel> updLectureList = List<LectureModel>.from(
        data["upd"].map((x) => LectureModel.fromJson(x)));
    lectureList.addAll(updLectureList);

    List<String> deleteList = data['del'].map((x) => x.toString());

    for (String testCode in deleteList) {
      await CourseDBHelper.deleteCustomLectureDetails(testCode);
      await CourseDBHelper.deleteLectureDetails(testCode);
    }
    List<LessonPlanModel> lesson = List<LessonPlanModel>.from(
        data["CustomLP"].map((x) => LessonPlanModel.fromJson(x)));

    if (data['lud'].toString().isNotEmpty) {
      pref.lectureLastDownloadDate = data['lud'];
    }
    await CourseDBHelper.insertUserLectureDetails(lectureList, lesson);
    pref.lectureDownloadDiff = 0;
  }

  Future<bool> handleUpdateTest({required Function(int received, int total) onProgress}) async {
    List<TestModel> testList = [];
    try {
      CourseDBHelper.dbPath = await getProductDatabasePath() ?? '';
      CourseDBHelper.dbName =
          '${SessionManager.instance.selectedProduct.productCode}.db';

      await syncRepository
          .getTestDetails(
        date: pref.testLastDownloadDate,
        courseId: SessionManager.instance.selectedProduct.courseCode,
      )
          .then((value) async {
        if (!(pref.isUATProduct == true)) {
          TestModel test = TestModel();
          test.testTypeCode = value.data["TestTypeCode"];
          test.subjectiveTestHtml = value.data["SubjectiveTestHtml"];
          test.isPPTSolution = value.data["IsPPTSolution"];
          test.paperQuestionCode = value.data["PaperQuestionCode"];
          test.testName = value.data["TestName"];
          test.paperTotalMarks = value.data["PaperTotalMarks"];
          test.paperName = value.data["PaperName"];
          test.testCode = value.data["TestCode"];
          test.testDirections = value.data["TestDirections"];
          test.paperTotalQuestion = value.data["PaperTotalQuestion"];
          test.testTypeName = value.data["TestTypeName"];
          test.isAVSolution = value.data["IsAVSolution"];
          test.isTextSolution = value.data["IsTextSolution"];
          test.paperTotalDuration = value.data["PaperTotalDuration"];
          test.instructions = value.data["Instructions"];
          test.difficultyLevel = value.data["DifficultyLevel"];
          test.testCategoryCode = value.data["TestCategoryCode"];
          test.pQMarks = value.data["PQMarks"];
          test.paperCode = value.data["PaperCode"];
          test.isQuestionUpdate = value.data["QuestionUpdate"];

          await setTestDetailAfterDbUpdate(test);
        } else {
          testList = await setUserTestDetails(value,onProgress: (received, total) {
            onProgress(received, total);
          });
        }
        setDownloadIcon();
        if (!(pref.isUATProduct == true)) {
          return true;
        } else {
          if (!(SessionManager.instance.selectedProduct.isOnline == true)) {
            if (testList.isNotEmpty) {}
          } else {}
          return false;
        }
      });
    } catch (e) {
      return false;
    }
    return false;
  }

  setUserTestQuestionData(Response value) async {
    List<QuestionModel> questionList = [];
    List<QuestionImageModel> questionImageList = [];
    String? pdfUrl;

    try {
      pdfUrl = value.data["TestPaperURL"];

      for (var addObjQuestion in value.data["qadd"] ?? []) {
        QuestionModel question = QuestionModel();
        question.questionCode = addObjQuestion["QuestionCode"];
        question.hasOptionalQuestion =
            addObjQuestion["HasOptionalQuestions"] ?? false == true ? 1 : 0;
        question.maxAnswers = addObjQuestion["MaxAnswerallow"];
        question.questionId = addObjQuestion["QuestionID"];
        question.paperQuestionId = addObjQuestion["PaperQuestionID"];
        question.wrongAns = addObjQuestion["IncorrectMark"].toString();
        question.rightAns = addObjQuestion["CorrectMark"].toString();
        question.questionType = addObjQuestion["QuestionTypeCode"];
        var questionOption = addObjQuestion["Options"];

        for (var objOption in questionOption["OptionItems"]??[]) {
          try {
            int? id = int.tryParse(objOption["Id"]);
            switch (id) {
              case 1:
                question.option1 = objOption["Value"];
                break;
              case 2:
                question.option2 = objOption["Value"];
                break;
              case 3:
                question.option3 = objOption["Value"];
                break;
              case 4:
                question.option4 = objOption["Value"];
                break;
              case 5:
                question.option5 = objOption["Value"];
                break;
              case 6:
                question.option6 = objOption["Value"];
                break;
            }
          } catch (e) {}
        }

        question.skipMarks = addObjQuestion["SkipMark"];
        question.questionText = addObjQuestion["QuestionText"];
        question.explanation = addObjQuestion["Explanation"];
        question.isAVExpl =
            addObjQuestion["IsAVSolution"].toString().equalsIgnoreCase("true")  ? true : false;
        question.isTextualExpl =
            addObjQuestion["IsTextSolution"].toString().equalsIgnoreCase("true")  ? true : false;

        if (question.questionType
            .toString()
            .equalsIgnoreCase(QuestionType.MATCHCOLUMN.getName)) {
          String answer = addObjQuestion["Answer"];
          if (answer.isNotEmpty) {
            String sortedAnswer = Utils.generateSortedAnswer(answer);
            question.answerText = sortedAnswer;
          }
        } else {
          question.answerText = addObjQuestion["Answer"];
        }

        question.productContentCodeAV = addObjQuestion["ProductContentCodeAV"];
        question.productContentCodeTAT =
            addObjQuestion["ProductContentCodeTAT"];
        question.startTime = addObjQuestion["StartTime"];
        question.endTime = addObjQuestion["EndTime"];
        question.paragraphText = addObjQuestion["ParagraphText"];
        question.paragraphCode = addObjQuestion["ParagraphCode"] ?? "";
        question.instructions = addObjQuestion["Direction"];
        question.matchA = addObjQuestion["ColumnA"];
        question.matchB = addObjQuestion["ColumnB"];
        question.matchC = addObjQuestion["ColumnC"];
        question.sectionId = addObjQuestion["PaperSectionID"];
        question.sectionName = addObjQuestion["SectionName"];
        question.sectionSequence = addObjQuestion["SectionSequence"];
        question.questionNo = addObjQuestion["QuestionNo"];
        question.paperId = addObjQuestion["PaperID"];
        question.isFIBInteger =
            addObjQuestion["IsIntegerType"] == true ? true : false;
        question.optionCount = addObjQuestion["OptionCount"];
        question.columnACount = addObjQuestion["ColumnACount"];
        question.columnBCount = addObjQuestion["ColumnBCount"];
        question.columnCCount = addObjQuestion["ColumnCCount"];
        questionList.add(question);
      }

      for (var updObjQuestion in value.data["qupd"] ?? []) {
        QuestionModel question = QuestionModel();
        question.questionCode = updObjQuestion["QuestionCode"];
        question.hasOptionalQuestion =
            question.wrongAns = updObjQuestion["IncorrectMark"];
        question.rightAns = updObjQuestion["CorrectMark"];
        question.questionType = updObjQuestion["QuestionTypeCode"];
        var questionOption = updObjQuestion["Options"];

        for (var objOption in questionOption["OptionItems"]) {
          try {
            int? id = int.tryParse(objOption["Id"]);
            switch (id) {
              case 1:
                question.option1 = objOption["Value"];
                break;
              case 2:
                question.option2 = objOption["Value"];
                break;
              case 3:
                question.option3 = objOption["Value"];
                break;
              case 4:
                question.option4 = objOption["Value"];
                break;
              case 5:
                question.option5 = objOption["Value"];
                break;
              case 6:
                question.option6 = objOption["Value"];
                break;
            }
          } catch (e) {}
        }

        question.skipMarks = updObjQuestion["SkipMark"];
        question.questionText = updObjQuestion["QuestionText"];
        question.explanation = updObjQuestion["Explanation"];
        question.isAVExpl =
            updObjQuestion["IsAVSolution"].toString().equalsIgnoreCase("true")  ? true : false;
        question.isTextualExpl =
            updObjQuestion["IsTextSolution"].toString().equalsIgnoreCase("true")  ? true : false;

        question.answerText = updObjQuestion["Answer"];

        question.productContentCodeAV = updObjQuestion["ProductContentCodeAV"];
        question.productContentCodeTAT =
            updObjQuestion["ProductContentCodeTAT"];
        question.startTime = updObjQuestion["StartTime"];
        question.endTime = updObjQuestion["EndTime"];
        question.paragraphText = updObjQuestion["ParagraphText"];
        question.paragraphCode = updObjQuestion["ParagraphCode"] ?? "";
        question.instructions = updObjQuestion["Direction"];
        question.matchA = updObjQuestion["ColumnA"];
        question.matchB = updObjQuestion["ColumnB"];
        //added for handling question image issue for column B ,Because of bse 64 image containes comma.
        question.matchB = updObjQuestion["MatchB"];

        question.matchC = updObjQuestion["ColumnC"];
        question.sectionId = updObjQuestion["PaperSectionID"];
        question.sectionName = updObjQuestion["SectionName"];
        question.sectionSequence = updObjQuestion["SectionSequence"];
        question.questionNo = updObjQuestion["QuestionNo"];
        question.paperId = updObjQuestion["PaperID"];
        question.isFIBInteger =
            updObjQuestion["IsIntegerType"].toString().equalsIgnoreCase("true")  ? true : false;
        questionList.add(question);
      }

      /* for( var questionCode in value.data["qdel"] ?? [])
        {

        }*/

        for (var imgAdd in value.data["qimgadd"] ?? []) {
          String? questionCode = imgAdd["QuestionCode"];
          for (var addImageObj in imgAdd["ImageList"]) {
            QuestionImageModel questionImage = QuestionImageModel();
            questionImage.questionCode = questionCode;
            questionImage.imageName = addImageObj["ImageName"];
            if (addImageObj["DataUri"].toString().contains("base64")) {
              questionImage.imageDataUri = addImageObj["DataUri"];
            }
            questionImageList.add(questionImage);
          }
        }


  for (var imgUpd in value.data["qimgupd"] ?? []) {
    String? questionCode = imgUpd["QuestionCode"];
    for (var updImageObj in imgUpd["ImageList"]) {
      QuestionImageModel questionImage = QuestionImageModel();
      questionImage.questionCode = questionCode;
      questionImage.imageName = updImageObj["ImageName"];

      if (updImageObj["DataUri"].toString().contains("base64")) {
        questionImage.imageDataUri = updImageObj["DataUri"];
      }
      questionImageList.add(questionImage);
    }

}
    } catch (e) {
      AppLogger.log("error in setUserTestQuestionData --> ${e.toString()}");
    }

    if (questionList.isNotEmpty) {
      CourseDBHelper.dbPath = await getProductDatabasePath() ?? '';
      CourseDBHelper.dbName =
          '${SessionManager.instance.selectedProduct.productCode}.db';
      await CourseDBHelper.manipulateTestQuestionData(questionList);
    }

    if(questionImageList.isNotEmpty)
      {
        CourseDBHelper.dbPath = await getProductDatabasePath() ?? '';
        CourseDBHelper.dbName =
        '${SessionManager.instance.selectedProduct.productCode}.db';
        await CourseDBHelper.manipulateQuestionImageData(questionImageList);
      }
  }

  Future<bool> handleUpdateTestActivation() async {
    try {
      CourseDBHelper.dbPath = await getProductDatabasePath() ?? '';
      CourseDBHelper.dbName =
          '${SessionManager.instance.selectedProduct.productCode}.db';

      await syncRepository
          .getTestActivation(
              date: pref.testActivationLastDownloadDate,
              userCode: SessionManager.instance.userModel.userCode,
              courseCode: SessionManager.instance.selectedProduct.courseCode)
          .then((value) async {
        await setUserTestActivationDetails(value.data);
        pref.testActivationDownloadDiff = 0;
        AppMessage.successMessage("Your data has been successfully updated.");
        setDownloadIcon();
        return true;
      });
    } catch (e) {
      return false;
    }
    return false;
  }

  Future<bool> handleChapterLock() async {
    return await setChapterActivation();
  }

  handleRestoreMyData(BuildContext context) async {
    await setUserActivityContentData();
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
      await EOMtestContentRestore();
    } else {
      /*  String? lastModeDate = pref.contentRestoreLastDownloadDate;
      var url = sprintf(
          "${SessionManager.instance.appConfigurationModel?.apiRootUrl ?? "https://roboapi.robomateplus.in/"}lmsService/getContentAccessDetails?userCode=%1\$s&amp;productCode=%2\$s",
          [
            SessionManager.instance.userModel.userCode,
            SessionManager.instance.selectedProduct.productCode
          ]);

      if (lastModeDate?.isNotEmpty == true) {
        url = sprintf(
            "${SessionManager.instance.appConfigurationModel?.apiRootUrl ?? "https://roboapi.robomateplus.in/"}lmsService/getContentAccessDetails?userCode=%1\$s&amp;productCode=%2\$s&amp;lutd=%3\$s",
            [
              SessionManager.instance.userModel.userCode,
              SessionManager.instance.selectedProduct.productCode,
              lastModeDate
            ]);
      }*/
      await setUserActivityContentData();
    }
  }

  EOMtestContentRestore() async {
    bool responseIsEmpty = true;

    String? lastModeDate = pref.studentActivityEOMRestoreLastDownloadDate;
    var url = sprintf(
        "${SessionManager.instance.appConfigurationModel?.apiRootUrl ?? MtConstants.baseUrl}lmsService/getTestDetails?TestType=%1\$s&userCode=%2\$s&productCode=%3\$s",
        [
          "EOM",
          SessionManager.instance.userModel.userCode,
          SessionManager.instance.selectedProduct.productCode
        ]);

    if (lastModeDate?.isNotEmpty == true) {
      lastModeDate =
          EncryptionManager.instance.encodeString(lastModeDate ?? "");

      url = sprintf(
          "${SessionManager.instance.appConfigurationModel?.apiRootUrl ?? MtConstants.baseUrl}lmsService/getTestDetails?TestType=%1\$s&amp;userCode=%2\$s&amp;productCode=%3\$s&amp;lutd=%4\$s",
          [
            "EOM",
            SessionManager.instance.userModel.userCode,
            SessionManager.instance.selectedProduct.productCode,
            lastModeDate
          ]);
    }

    await _homeRepository.getServiceData(url).then((value) async {
      List<UserActivityTestDetailModel> userTestList = [];

      userTestList = List<UserActivityTestDetailModel>.from(value
          .data["TestData"]
          .map((x) => UserActivityTestDetailModel.fromJson(x)));

      if (userTestList.isNotEmpty) {
        responseIsEmpty = false;
      }
      if (!responseIsEmpty) {
        await setUserTestData(userTestList, value,
            TestContentRestoreServiceType.EOM_CONTENT_RESTORE);
      } else {
        EOMtestContentRestore();
      }
    });
  }

  EOLTestContentRestore() async {
    bool responseIsEmpty = true;

    String? lastModeDate = pref.studentActivityEOLRestoreLastDownloadDate;
    var url = sprintf(
        "${SessionManager.instance.appConfigurationModel?.apiRootUrl ?? MtConstants.baseUrl}lmsService/getTestDetails?TestType=%1\$s&userCode=%2\$s&productCode=%3\$s",
        [
          "EOL",
          SessionManager.instance.userModel.userCode,
          SessionManager.instance.selectedProduct.productCode
        ]);

    if (lastModeDate?.isNotEmpty == true) {
      lastModeDate =
          EncryptionManager.instance.encodeString(lastModeDate ?? "");

      url = sprintf(
          "${SessionManager.instance.appConfigurationModel?.apiRootUrl ?? MtConstants.baseUrl}lmsService/getTestDetails?TestType=%1\$s&amp;userCode=%2\$s&amp;productCode=%3\$s&amp;lutd=%4\$s",
          [
            "EOL",
            SessionManager.instance.userModel.userCode,
            SessionManager.instance.selectedProduct.productCode,
            lastModeDate
          ]);
    }

    await _homeRepository.getServiceData(url).then((value) async {
      List<UserActivityTestDetailModel> userTestList = [];

      userTestList = List<UserActivityTestDetailModel>.from(value
          .data["TestData"]
          .map((x) => UserActivityTestDetailModel.fromJson(x)));

      if (userTestList.isNotEmpty) {
        responseIsEmpty = false;
      }
      if (!responseIsEmpty) {
        await setUserTestData(userTestList, value,
            TestContentRestoreServiceType.EOL_CONTENT_RESTORE);
      } else {
        EOLTestContentRestore();
      }
    });
  }

  EOCTestContentRestore() async {
    bool responseIsEmpty = true;

    String? lastModeDate = pref.studentActivityEOLRestoreLastDownloadDate;
    var url = sprintf(
        "${SessionManager.instance.appConfigurationModel?.apiRootUrl ?? MtConstants.baseUrl}lmsService/getTestDetails?TestType=%1\$s&userCode=%2\$s&productCode=%3\$s",
        [
          "EOC",
          SessionManager.instance.userModel.userCode,
          SessionManager.instance.selectedProduct.productCode
        ]);

    if (lastModeDate?.isNotEmpty == true) {
      lastModeDate =
          EncryptionManager.instance.encodeString(lastModeDate ?? "");

      url = sprintf(
          "${SessionManager.instance.appConfigurationModel?.apiRootUrl ?? MtConstants.baseUrl}lmsService/getTestDetails?TestType=%1\$s&amp;userCode=%2\$s&amp;productCode=%3\$s&amp;lutd=%4\$s",
          [
            "EOC",
            SessionManager.instance.userModel.userCode,
            SessionManager.instance.selectedProduct.productCode,
            lastModeDate
          ]);
    }

    await _homeRepository.getServiceData(url).then((value) async {
      List<UserActivityTestDetailModel> userTestList = [];

      userTestList = List<UserActivityTestDetailModel>.from(value
          .data["TestData"]
          .map((x) => UserActivityTestDetailModel.fromJson(x)));

      if (userTestList.isNotEmpty) {
        responseIsEmpty = false;
      }
      if (!responseIsEmpty) {
        await setUserTestData(userTestList, value,
            TestContentRestoreServiceType.EOL_CONTENT_RESTORE);
      } else {
        EOCTestContentRestore();
      }
    });
  }

  setUserTestData(List<UserActivityTestDetailModel> userTestList, var value,
      TestContentRestoreServiceType serviceType) async {
    // List<UserActivityTestDetailModel> userTestList = [];
    try {
      /*  userTestList = List<UserActivityTestDetailModel>.from(value
          .data["TestData"]
          .map((x) => UserActivityTestDetailModel.fromJson(x)));*/

      var date = value.data["ludt"] ?? "";
      if (serviceType == TestContentRestoreServiceType.EOM_CONTENT_RESTORE) {
        pref.studentActivityEOMRestoreLastDownloadDate = date;
      } else if (serviceType ==
          TestContentRestoreServiceType.EOL_CONTENT_RESTORE) {
        pref.studentActivityEOLRestoreLastDownloadDate = date;
      } else if (serviceType ==
          TestContentRestoreServiceType.EOC_CONTENT_RESTORE) {
        pref.studentActivityEOCRestoreLastDownloadDate = date;
      }
    } catch (e) {}
    if (userTestList.isNotEmpty) {
      CourseDBHelper.dbPath = await getProductDatabasePath() ?? '';
      CourseDBHelper.dbName =
          '${SessionManager.instance.selectedProduct.productCode}.db';
      for (UserActivityTestDetailModel userTest in userTestList) {
        await CourseDBHelper.insertStudentTestActivityDetails(userTest);
      }
    }

    if (serviceType == TestContentRestoreServiceType.EOM_CONTENT_RESTORE) {
      EOLTestContentRestore();
    } else if (serviceType ==
        TestContentRestoreServiceType.EOL_CONTENT_RESTORE) {
      EOCTestContentRestore();
    } else if (serviceType ==
        TestContentRestoreServiceType.EOC_CONTENT_RESTORE) {
      attendaceContentStore();
    }
  }

  Future<bool> setChapterActivation() async {
    try {
      var date = pref.chapterActivationLastDownloadDate;
      await _homeRepository
          .getChapterActivation(
              userCode: SessionManager.instance.userModel.userCode,
              productCode: SessionManager.instance.selectedProduct.productCode,
              date: date)
          .then((response) async {
        List<ActivationDetails> chapterList = [];

        final chapterActivation =
            ChapterActivationModel.fromJson(response.data);

        if (chapterActivation.activationDetails != null) {
          for (var activationDetail in chapterActivation.activationDetails!) {
            List<String>? listString =
                await CourseDBHelper.getSubjectNameOfChapter(
                    activationDetail.chapterCode ?? "");

            activationDetail
                .setChapterDisplayName(listString.elementAtOrNull(0) ?? "");
            activationDetail
                .setSubjectDisplayName(listString.elementAtOrNull(1) ?? "");

            chapterList.add(activationDetail);
          }
        }
        pref.chapterActivationLastDownloadDate = chapterActivation.ludt ?? "";

        if (chapterList.isNotEmpty) {
          await CourseDBHelper.manipulateChapterActivation(
              chapterList,
              SessionManager.instance.userModel.userCode ?? "",
              SessionManager.instance.selectedProduct.productCode ?? "");
          await setDownloadIcon();
          pref.chapterActivationDownloadDiff = 0;
          AppLogger.log(" return : true");

          return true;
        }
        pref.chapterActivationDownloadDiff = 0;
      });
    } catch (e) {
      AppLogger.log(" error in ${e.toString()}");
    }
    AppLogger.log(" return : false");
    return false;
  }

  Future<List<List<String?>?>?> setUserTestActivationDetails(data) async {
    List<List<String?>?>? testList = [];
    for (var addTestActivation in data["add"]) {
      List<String?> stringList = List.filled(7, '');
      stringList[0] = addTestActivation["ProductContentCode"].toString();
      stringList[1] = addTestActivation["TestStatus"].toString();
      stringList[2] = addTestActivation["SolutionStatus"].toString();
      List<String?>? names =
          await CourseDBHelper.getSubjectNameOfTest(stringList[0] ?? "");

      stringList[3] = names != null && names.isNotEmpty ? names[0] ?? "" : "";
      stringList[4] = names != null && names.isNotEmpty ? names[1] ?? "" : "";
      stringList[5] = addTestActivation["BatchCode"].toString();
      stringList[6] = addTestActivation["CenterCode"].toString();
      testList.add(stringList);
    }

    for (var updateTestActivation in data["upd"] ?? []) {
      List<String?> stringList = List.filled(7, '');
      stringList[0] = updateTestActivation["ProductContentCode"].toString();
      stringList[1] = updateTestActivation["TestStatus"].toString();
      stringList[2] = updateTestActivation["SolutionStatus"].toString();
      List<String?>? names =
          await CourseDBHelper.getSubjectNameOfTest(stringList[0] ?? "");
      stringList[3] = names != null && names.isNotEmpty ? names[0] ?? "" : "";
      stringList[4] = names != null && names.isNotEmpty ? names[1] ?? "" : "";
      stringList[5] = updateTestActivation["BatchCode"].toString();
      stringList[6] = updateTestActivation["CenterCode"].toString();
      testList.add(stringList);
    }

    if (data['lud'].toString().isNotEmpty) {
      pref.testActivationLastDownloadDate = data['lud'];
    }

    return testList;
  }

  Future<bool> handleBatchDetails() async {
    await _authRepository.getUserBatchDetails().then((response) async {
      final userBatchResponse = UserBatchModelResponse.fromJson(response.data);
      await saveUserDetails(userBatchResponse);
      commit(state.copyWith(dlBatchDetailsTick: true));
      return true;
    });
    return false;
  }

  Future<bool> handleProductDetails() async {
    await getUserProductDetails().then((value) {
      if (value) {
        commit(state.copyWith(dlProductDetailsTick: value));
        return true;
      }
    });
    return false;
  }

  Future<bool> handleUserDetails() async {
    await getUserDetails().then((value) {
      if (value) {
        commit(state.copyWith(dlUserDetailsTick: value));
        return true;
      }
    });
    return false;
  }

  Future<bool> getUserDetails() async {
    try {
      await _authRepository.getUserDetail().then((response) async {
        final userModel = UserModel.fromJson(response.data);
        bool isSuccess = await DBHelper.insertUserDetails(userModel);
        return isSuccess;
      });
    } catch (e) {
      AppMessage.errorMessage(e.toString());
      rethrow;
    }
    return false;
  }

  Future<bool> getUserProductDetails() async {
    try {
      return await _authRepository
          .getUserProductDetails()
          .then((response) async {
        final productResponse = ProductModelResponse.fromJson(response.data);
        pref.isUATProduct = productResponse.isUatUser;
        List<ProductModel> listProductModels = [];

        listProductModels.addAll(productResponse.addList ?? []);
        listProductModels.addAll(productResponse.updateList ?? []);
        //

        SessionManager.instance.listProductModel = listProductModels;
        if (listProductModels.isNotEmpty) {
          pref.selectedProduct = listProductModels.first;
          SessionManager.instance.selectedProduct = listProductModels.first;
          pref.productStartDate =
              pref.selectedProduct?.validityStartDate.toString();
          pref.productEndDate =
              pref.selectedProduct?.validityEndDate.toString();
        }

        if (productResponse.addList != null) {
          for (var addList in productResponse.addList ?? []) {
            pref.isStoreEnabled = addList.isStoreEnabled ?? false;
            pref.isGroupEnabled = addList.isGroupEnabled ?? false;
            pref.lectureScheduleType =
                addList.lectureScheduleType == 0 ? false : true;
            pref.marketingAnalyticsAppsflyerEnabled =
                addList.marketingAnalyticsAppsflyerEnabled;
            pref.isShareShow = addList.isShareShow;
            pref.isVideoSlowLoadingShow = addList.isVideoSlowLoadingShow;
            pref.isTestNative = addList.isTestNative;
            pref.isDynamicTestEnabled = addList.isDynamicTestEnabled;
            pref.isBooksEnabled = addList.isBooksEnabled;
            pref.isPerformanceEnabled = addList.isPerformanceEnabled;
            pref.isSubjectivePaperUploadEnabled =
                addList.isSubjectivePaperUploadEnabled;
            pref.isMessageEnabled = addList.isMessageEnabled;
            pref.isDownloadContentStructure =
                addList.isDownloadContentstructure;
            pref.isDownloadTest = addList.isDownloadTest;
            pref.isDownloadLecture = addList.isDownloadLecture;
            pref.isDownloadTestActivation = addList.isDownloadTestActivation;
            pref.isTestomaniaEnabled = false;
            pref.isReferalShow = addList.isReferalShow;
            pref.isQrScannerShow = addList.isQrScannerShow;
          }
        }

        //save user batch details to local db

        if (productResponse.isUatUser == true) {
          int isUatUser = productResponse.isUatUser == false ? 0 : 1;
          bool isSuccess = await DBHelper.updateUserPropertyIsUat(
              isUatUser, SessionManager.instance.userModel.userCode ?? "");

          if (isSuccess) {
            pref.isUATProduct = productResponse.isUatUser;
          }

          await saveProductDetails(listProductModels);
        }

        return true;
      });
    } catch (e) {
      AppMessage.errorMessage(e.toString());
      rethrow;
    }
  }

  saveProductDetails(List<ProductModel> listProductModels) async {
    if (listProductModels.length > 0) {
      await DBHelper.saveUserProductDetails(listProductModels);
    } else {
      await DBHelper.deleteAllUserProduct(
          SessionManager.instance.userModel.userCode);
    }
  }

  saveUserDetails(UserBatchModelResponse userBatch) async {
    await DBHelper.manipulateUserBatchDetails(
        userBatch, SessionManager.instance.userModel.userCode ?? "");
  }

  attendaceContentStore() async {
    bool isResponseEmpty = true;

    try {
      String? lastModeDate =
          pref.studentActivityAttendanceRestoreLastDownloadDate;
      var url = sprintf(
          "${SessionManager.instance.appConfigurationModel?.apiRootUrl ?? MtConstants.baseUrl}lmsService/getAttendanceDetails?userCode=%1\$s&productCode=%2\$s",
          [
            SessionManager.instance.userModel.userCode,
            SessionManager.instance.selectedProduct.productCode
          ]);

      if (lastModeDate?.isNotEmpty == true) {
        lastModeDate =
            EncryptionManager.instance.encodeString(lastModeDate ?? "");

        url = sprintf(
            "${SessionManager.instance.appConfigurationModel?.apiRootUrl ?? MtConstants.baseUrl}lmsService/getAttendanceDetails?userCode=%1\$s&productCode=%2\$s&lutd=%3\$s",
            [
              SessionManager.instance.userModel.userCode,
              SessionManager.instance.selectedProduct.productCode,
              lastModeDate
            ]);
      }
      List<UserActivityLectureDetailModel> studentAttendanceList = [];
      await _homeRepository.getServiceData(url).then((value) async {
        studentAttendanceList = List<UserActivityLectureDetailModel>.from(value
            .data["Attendance"]
            .map((x) => UserActivityLectureDetailModel.fromJson(x)));

        if (studentAttendanceList.isNotEmpty) {
          isResponseEmpty = false;
        }

        if (!isResponseEmpty) {
          pref.studentActivityAttendanceRestoreLastDownloadDate =
              value.data["ludt"];
        }
      });

      if (!isResponseEmpty) {
        await setUserAttendanceData(studentAttendanceList);
      } else {
        await attendaceContentStore();
      }
    } catch (e) {}
  }

  Future<void> setUserAttendanceData(
      List<UserActivityLectureDetailModel> studentAttendanceList) async {
    CourseDBHelper.dbPath = await getProductDatabasePath() ?? '';
    CourseDBHelper.dbName =
        '${SessionManager.instance.selectedProduct.productCode}.db';

    for (UserActivityLectureDetailModel lectureDetail
        in studentAttendanceList) {
      await CourseDBHelper.insertStudentLectureAttendanceDetails(
          lectureID: lectureDetail.lectureID ?? "",
          userCode: lectureDetail.userCode ?? "",
          lectureDetailsCode: lectureDetail.lectureDetailsCode ?? "",
          status: lectureDetail.status ?? "",
          inTime: lectureDetail.inTime ?? "",
          outTime: lectureDetail.outTime ?? "",
          reasonCode: lectureDetail.reasonCode ?? "",
          reason: lectureDetail.reason ?? "",
          createdOn: "",
          centerCode: lectureDetail.centerCode ?? "",
          batchCode: lectureDetail.batchCode ?? "",
          sync: 0);
    }

    try {
      String? updateLectureSubTitle;
      String data = formateDMYH
          .format(formateYMD.parse(pref.lectureLastDownloadDate ?? ""));
      if (data.isNotEmpty) {
        updateLectureSubTitle = "Last Update ${data}";
        commit(state.copyWith(updateLectureSubTitle: updateLectureSubTitle));
      }
    } catch (e) {}

    await handleUpdateLecture().then((value) async {
      if (value) {
        await handleUpdateTestActivation().then((value) async {
          if (value) {
            await VNoteRestore();
          }
        });
      }
    });
  }

  VNoteRestore() async {
    bool responseIsEmpty = true;

    String? lastModeDate = pref.studentActivityVNoteRestoreLastDownloadDate;
    var url = sprintf(
        "${SessionManager.instance.appConfigurationModel?.apiRootUrl ?? MtConstants.baseUrl}lmsService/getUserProductVnoteDetails?userCode=%1\$s&courseCode=%2\$s",
        [
          SessionManager.instance.userModel.userCode,
          SessionManager.instance.selectedProduct.courseCode
        ]);

    if (lastModeDate?.isNotEmpty == true) {
      lastModeDate =
          EncryptionManager.instance.encodeString(lastModeDate ?? "");

      url = sprintf(
          "${SessionManager.instance.appConfigurationModel?.apiRootUrl ?? MtConstants.baseUrl}lmsService/getUserProductVnoteDetails?userCode=%1\$s&courseCode=%2\$s&ludt=%3\$s",
          [
            SessionManager.instance.userModel.userCode,
            SessionManager.instance.selectedProduct.courseCode,
            lastModeDate
          ]);
    }
    await _homeRepository.getServiceData(url).then((value) async {
      await setUserVNoteData(value.data).then((value) {
        if (!value) {
          AppMessage.successMessage("Your data has been successfully updated.");
          commit(state.copyWith(dlRestoreTick: true));
        } else {
          VNoteRestore();
        }
      });
    });
  }

  Future<bool> setUserVNoteData(data) async {
    bool isResponseEmpty = true;
    List<VNotesModel> vNoteList = [];

    List<VNotesModel>.from(
        data["VNoteList"].map((x) => VNotesModel.fromJson(x)));
    try {
      for (VNotesModel vNote in vNoteList) {
        vNote.isSynced = true;
        vNote.position = (vNote.seekBarProgress?.toDouble() ??
                0.0 / vNote.totalDuration!.toDouble())
            .toDouble();
      }
      isResponseEmpty = false;
    } catch (e) {}

    if (vNoteList.isNotEmpty) {
      String date = data["ludt"];
      pref.studentActivityVNoteRestoreLastDownloadDate = date;
      CourseDBHelper.dbPath = await getProductDatabasePath() ?? '';
      CourseDBHelper.dbName =
          '${SessionManager.instance.selectedProduct.productCode}.db';
      for (VNotesModel vNote in vNoteList) {
        await CourseDBHelper.manipulateStudentVNoteActivityData(
            vNote: vNote,
            userCode: SessionManager.instance.userModel.userCode ?? "",
            mode: "add");
      }
    }
    return isResponseEmpty;
  }

  Future<bool> handleMyActivity(
      List<UserActivityContentDetailModel>? activityList) async {
    CourseDBHelper.dbPath = await getProductDatabasePath() ?? '';
    CourseDBHelper.dbName =
        '${SessionManager.instance.selectedProduct.productCode}.db';

    if (activityList?.isNotEmpty == true) {
      for (UserActivityContentDetailModel activityContent
          in activityList ?? []) {
        await syncRepository
            .sendContentAccessDetails(activityContent)
            .then((value) async {
          Map<String, dynamic> obj = value.data[0];
          if (obj.toString().contains("Success")) {
            await CourseDBHelper.updateSyncStatus(
                    CourseDBTableColumn.tableStudentConActIndDetails,
                    CourseDBTableColumn
                        .columnStudentConActIndDetailsIndividualId,
                    activityContent.userActivityIndividualID ?? "",
                    CourseDBTableColumn.columnStudentConActIndDetailsIsSync)
                .then((value) {
              if (value) {
                pref.activityUploadDiff = 0;
              }
            });
          }
          await VNoteData();
        });
      }
    } else {
      await VNoteData();
    }

    return true;
  }

  VNoteData() async {
    try {
      List<VNotesModel>? contentList = await CourseDBHelper.getVNoteData(
          courseCode: SessionManager.instance.selectedProduct.courseCode ?? "",
          productCode:
              SessionManager.instance.selectedProduct.productCode ?? "",
          userCode: SessionManager.instance.userModel.userCode ?? "");
      if (contentList?.isNotEmpty == true) {
        syncRepository
            .sendVNoteList(
                contentList ?? [],
                SessionManager.instance.userModel.userCode ?? "",
                SessionManager.instance.selectedProduct.courseCode ?? "")
            .then((value) async {
          Map<String, dynamic> _obj = value.data[0];
          try {
            Map<String, dynamic> obj = jsonDecode(_obj.toString());
            List<dynamic> arrVNoteIDs = obj['VNoteIDs'];
            if (arrVNoteIDs.isNotEmpty) {
              for (int i = 0; i < arrVNoteIDs.length; i++) {
                String vNoteID = arrVNoteIDs[i];
                await CourseDBHelper.updateVNoteSyncStatus(vNoteId: vNoteID);
              }
            }
          } catch (e) {
            print(e);
          }
        });
        AppMessage.successMessage("Your data has been successfully uploaded.");
        commit(state.copyWith(upActivityEnabled: false));
      } else {
        AppMessage.successMessage("Your data has been successfully uploaded.");
        commit(state.copyWith(upActivityEnabled: false));
      }
    } catch (e) {}
  }

  Future<bool> handleUploadUserLecture(
      {List<UserActivityLectureDetailModel>? contentList}) async {
    try {
      CourseDBHelper.dbPath = await getProductDatabasePath() ?? '';
      CourseDBHelper.dbName =
          '${SessionManager.instance.selectedProduct.productCode}.db';

      for (UserActivityLectureDetailModel data in contentList ?? []) {
        syncRepository
            .sendStudentLectureActivityDetails(data)
            .then((value) async {
          Map<String, dynamic> obj = value.data[0];
          if (obj.toString().contains("Success")) {
            String oldSummeryID =
                obj.containsKey("OldSummaryID") ? obj["OldSummaryID"] : "";
            await CourseDBHelper.updateSyncStatus(
                    CourseDBTableColumn.tableStudentConActIndDetails,
                    CourseDBTableColumn
                        .columnStudentConActIndDetailsIndividualId,
                    data.lectureID ?? "",
                    CourseDBTableColumn.columnStudentConActIndDetailsIsSync)
                .then((value) {
              if (value) {
                pref.lectureUploadDiff = 0;
              }
            });
          }
        });
      }
    } catch (e) {}
    return true;
  }

  Future<bool> handleChapterTest(
      List<UserActivityTestDetailModel>? testList) async {
    if (testList?.isNotEmpty == true) {
      try {
        CourseDBHelper.dbPath = await getProductDatabasePath() ?? '';
        CourseDBHelper.dbName =
            '${SessionManager.instance.selectedProduct.productCode}.db';

        for (UserActivityTestDetailModel test in testList ?? []) {
          await syncRepository
              .sendTestActivityDetails(test)
              .then((value) async {
            Map<String, dynamic> obj = value.data[0];
            if (obj.toString().contains("Success")) {
              String oldSummeryID =
                  obj.containsKey("OldSummaryID") ? obj["OldSummaryID"] : "";
              await CourseDBHelper.updateSyncStatusOfObjectiveTest(
                      test, oldSummeryID)
                  .then((value) {
                if (value) {
                  pref.testScoreUploadDiff = 0;
                }
              });
            }
          });
        }
        AppMessage.successMessage("Your data has been successfully uploaded.");
      } catch (e) {}

      commit(state.copyWith(upTestScoreEnabled: false));
    } else {
      commit(state.copyWith(upTestScoreEnabled: false));
    }
    return true;
  }
}

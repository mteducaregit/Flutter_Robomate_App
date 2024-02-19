import 'dart:io';

import 'package:path_provider/path_provider.dart';
import 'package:sqflite/sqflite.dart';

import '../../helpers/app_common.dart';
import '../../helpers/course_db_helper.dart';
import '../../models/chapter_model.dart';
import '../../models/chapter_module_model.dart';
import '../../models/subject_list_model.dart';
import '../../models/topic_model.dart';
import '../../utils/session_manager.dart';
import '../base_bloc.dart';

enum TestStatus {
  invalid,
  valid,
}

// State
class TestState {
  TestStatus status;
  List<TopicModel> topicList = [];
  List<ChapterModuleModel> chapterModuleList = [];
  final SubjectListModel? selectedSubject;
  bool? isSearchEnable = false;
  TestState(
      {this.status = TestStatus.invalid,
      this.topicList = const [],
      this.chapterModuleList = const [],
      this.isSearchEnable = false,
      this.selectedSubject});

  TestState copyWith(
      {TestStatus? status,
      List<TopicModel>? topicList,
      List<ChapterModuleModel>? chapterModuleList,
      SubjectListModel? selectedSubject,
      bool? isSearchEnable}) {
    return TestState(
        status: status ?? this.status,
        topicList: topicList ?? this.topicList,
        chapterModuleList: chapterModuleList ?? this.chapterModuleList,
        selectedSubject: selectedSubject ?? this.selectedSubject,
        isSearchEnable: isSearchEnable ?? this.isSearchEnable);
  }

  @override
  String toString() {
    return 'TestState { status: $status }';
  }
}

class TestBloc extends BaseCubit<TestState> {
  TestBloc() : super(initialValue: TestState());

  late TextEditingController searchController;
  String get _searchChapterModule => searchController.text;
  bool get _isSearchChapterModuleValid => _searchChapterModuleValid;

  bool get _searchChapterModuleValid => searchController.text.length >= 3;
  validator() async {
    if (_isSearchChapterModuleValid) {
      await searchChapterModuleList();
    }
  }

  createController() {
    searchController = TextEditingController();
    searchController.addListener(() {
      validator();
    });
  }

  disableSearchItems() async {
    searchController.clear();
    commit(state.copyWith(status: TestStatus.valid, isSearchEnable: false));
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

  Future<void> searchChapterModuleList() async {
    try {
      CourseDBHelper.dbPath = await getProductDatabasePath() ?? '';
      CourseDBHelper.dbName =
          '${SessionManager.instance.selectedProduct.productCode}.db';
      List<ChapterModuleModel> chapterModuleList =
          await CourseDBHelper.getChapterModuleList(
              _searchChapterModule,
              SessionManager.instance.selectedSubject?.subjectCode.toString() ??
                  "",
              "",
              "",
              SessionManager.instance.userModel.userCode ?? "");

      commit(state.copyWith(
          status: TestStatus.valid,
          isSearchEnable: true,
          chapterModuleList: chapterModuleList));
    } catch (e) {
      AppLogger.log("$e");
    }
  }

  Future<bool> getModelList(
      {required String chapterCode,
      required String topicCode,
      required String subTopicCode,
      required String type,
      required String userCode}) async {
    try {
      CourseDBHelper.dbPath = await getProductDatabasePath() ?? '';
      CourseDBHelper.dbName =
          '${SessionManager.instance.selectedProduct.productCode}.db';
      List<ChapterModuleModel> chapterModuleList = [];
      await CourseDBHelper.getChapterModuleList(
              chapterCode, topicCode, subTopicCode, type, userCode)
          .then((value) {
        chapterModuleList = value;
      });

      commit(state.copyWith(
          status: TestStatus.valid, chapterModuleList: chapterModuleList));
      return true;
    } catch (e) {
      return false;
    }
  }

  Future<bool> getTopicList(
      {required String chapterCode,
      required String subjectCode,
      required String userCode}) async {
    try {
      CourseDBHelper.dbPath = await getProductDatabasePath() ?? '';
      CourseDBHelper.dbName =
          '${SessionManager.instance.selectedProduct.productCode}.db';
      List<TopicModel> topicList = [];
      await CourseDBHelper.getTopicList(chapterCode, subjectCode, userCode)
          .then((value) {
        topicList = value;
      });
      commit(state.copyWith(status: TestStatus.valid, topicList: topicList));

      return true;
    } catch (e) {
      AppLogger.log("$e");
      return false;
    }
  }
}

import 'dart:io';

import 'package:intl/intl.dart';
import 'package:path_provider/path_provider.dart';
import 'package:sqflite/sqflite.dart';

import 'package:mtcomman/helpers/app_common.dart';
import 'package:mtcomman/helpers/db_helper/course_db_helper.dart';
import 'package:mtcomman/helpers/db_helper/test_db_helper.dart';
import 'package:mtcomman/models/chapter_module_model.dart';
import 'package:mtcomman/models/dynamic_test_tile_model.dart';
import 'package:mtcomman/models/subject_list_model.dart';
import 'package:mtcomman/models/topic_model.dart';
import '../../repository/test_repo.dart';
import 'package:mtcomman/utils/session_manager.dart';
import 'package:mtcomman/bloc/base_bloc.dart';

enum TestStatus {
  invalid,
  valid,
}

// State
class TestState {
  TestStatus status;
  List<TopicModel>? topicList = [];
  List<TestTileModel>? testTileList = [];
  List<ChapterModuleModel>? chapterModuleList = [];
  List<SubjectListModel>? subjectList = [];
  // List<TestTileModel>? subjectWiseTests = [];
  final SubjectListModel? selectedSubject;
  bool? isSearchEnable = false;
  TestState(
      {this.status = TestStatus.invalid,
      this.topicList,
      this.testTileList,
      this.chapterModuleList,
      this.subjectList,
      //   this.subjectWiseTests ,
      this.isSearchEnable = false,
      this.selectedSubject});

  TestState copyWith(
      {TestStatus? status,
      List<TopicModel>? topicList,
      List<TestTileModel>? testTileList,
      List<ChapterModuleModel>? chapterModuleList,
      List<SubjectListModel>? subjectList,
    //  List<TestTileModel>? subjectWiseTests,
      SubjectListModel? selectedSubject,
      bool? isSearchEnable}) {
    return TestState(
        status: status ?? this.status,
        topicList: topicList ?? this.topicList,
        testTileList: testTileList ?? this.testTileList,
        chapterModuleList: chapterModuleList ?? this.chapterModuleList,
        subjectList: subjectList ?? this.subjectList,
      //  subjectWiseTests: subjectWiseTests ?? this.subjectWiseTests,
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
  final TestRepository _testRepository = TestRepository();

  final DateFormat formatter = DateFormat('yyyy-MM-dd');

  String searchHelpText =
      "Search \n Quickly search a particular book by typing say the book title";
  String subjectListHelpText =
      "Subject \n Select a to view books associated with it.";
  String buyNowHelpText =
      "BUY NOW \n Buy/Subscribe/Renew your courses,Test Series,eBooks,etc.online.";
  String testName = "Name of the test \n Displays name of the test.";
  String timer = "Timer \n Timer displays the time left for this test. ";
String filterHelpText="Quickly find the test of your interest by applying filters such as attempted/non-attempted, subjective/objective, active, etc.";


  String question =
      "Question Number \n Highlights the question you are attempting or skipped.";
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
    } catch (e) {}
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
      return false;
    }
  }

  Future<bool> getDynamicTestTile({userCode, productCode, type, date}) async {
    try {
      await _testRepository
          .getDynamicTestTile(userCode, productCode, type, date)
          .then((value) async {
        var isResponseEmpty = true;

        DynamicTestTileModel? dynamicTestTile = DynamicTestTileModel.fromJson(value.data);

        if (dynamicTestTile.testTile?.isNotEmpty ?? false) {
          isResponseEmpty = false;
        }
        if (!isResponseEmpty &&
            (SessionManager.instance.selectedProduct.productCode?.isNotEmpty ??
                false)) {
          pref.dynamicTestTileLastDownload = dynamicTestTile.ludt.toString();
        }
        /*       if (dynamicTestTile.testTile?.isNotEmpty ?? false) {
           dynamicTestTile.testTile?.forEach((element)  async{
           await  saveDynamicTestTile(element);
          });
        }*/

        if ((dynamicTestTile.testTile?.length ?? 0) > 0) {
          await insertDynamicTestTileData(dynamicTestTile?.testTile);
        }

        if(pref.isFirstDynamicTestTileLastDownload==true){
          commit(state.copyWith(
              status: TestStatus.valid, testTileList: dynamicTestTile.testTile));
        }else{
             String? date = pref.dynamicTestTileLastDownload ?? "";
             pref.isFirstDynamicTestTileLastDownload=true;
           await    getDynamicTestTile(
                 userCode: userCode,
                 productCode: productCode,
                 type: type,
                 date: date);

        }


        await getDynamicSubjectListFromDB();

        return true;
      });
    } catch (e) {
      AppLogger.log(" error  in getDynamicTestTile : ${e}");
    }
    return false;
  }

  Future<void> insertDynamicTestTileData(List<TestTileModel>? testTile) async {
    await TestDBHelper.insertDynamicTestTile(listOfTestTile: testTile);
  }

  Future<void> getDynamicSubjectListFromDB() async {
    try {
      await TestDBHelper.getDynamicSubjectList(
              productCode: SessionManager.instance.selectedProduct.productCode,
              userCode: SessionManager.instance.userModel.userCode)
          .then((value) async {
        String? filter = "1";
        String? fromDate = pref.dynamicSelectFromDate;
        String? toDate = pref.dynamicSelectFromDate;
        try {
          try {
            fromDate = isEmpty(fromDate)
                ? ""
                : formatter.format(formatter.parse(fromDate!));

            DateTime date2 =
                formatter.parse(toDate ?? DateTime.now().toString());
            DateTime tomorrow = date2.add(const Duration(days: 1));
            toDate = formatter.format(tomorrow);
          } catch (e) {
            fromDate = "";
            toDate = "";
          }
          String? todayDate;
          try {
            DateTime now = DateTime.now();
            String formattedDate =
                DateFormat('yyyy-MM-dd HH:mm:ss').format(now);
            todayDate = formattedDate;
          } catch (e) {
            todayDate = pref.appConfiguration?.config?.today.toString() ?? "";
          }

          await getDynamicTestTileFromDB(
             subjectCode:   value?.first.subjectCode ?? "",
             fromDate:  fromDate,
             toDate:   toDate,
              category: filter,
             today:   todayDate);
        } on FormatException catch (e) {
          print("FormatException in  getDynamicSubjectListFromDB : ${e}");
        }
        commit(state.copyWith(status: TestStatus.valid, subjectList: value));
      });
    } catch (e) {
      AppLogger.log(" error  in getDynamicSubjectListFromDB : ${e}");
    }
  }

  Future<void> getDynamicTestTileFromDB({ required String subjectCode,required String fromDate,
    required  String toDate,required String category,required String today}) async {
    var userCode = SessionManager.instance.userModel.userCode;
    var productCode = SessionManager.instance.selectedProduct.productCode;

    await TestDBHelper.getDynamicTestList(
            userCode: userCode,
            productCode: productCode,
            subjectCode: subjectCode,
            fromDate: fromDate,
            toDate: toDate,
            category: category,
            today: today)
        .then((value) {
      AppLogger.log(
          "testTileList  in getDynamicTestTileFromDB : ${state.testTileList?.length}");

      commit(state.copyWith(status: TestStatus.valid, testTileList: value));
    });
  }
}

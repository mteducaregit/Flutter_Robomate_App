import 'package:bloc/bloc.dart';
import 'package:connectivity_plus/connectivity_plus.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:package_info_plus/package_info_plus.dart';
import 'package:robomate/klt/welcome/event/welcome_one_time_bloc.dart';
import 'package:robomate/klt/welcome/model/welcome_model.dart';
import 'package:robomate/models/test_model.dart';

import '../../../helpers/db_helper/course_db_helper.dart';
import '../../../storage/app_shared_pref.dart';

part 'welcome_event.dart';
part 'welcome_state.dart';

class KTWelcomeBloc extends Bloc<KTWelcomeEvent, KTWelcomeState> {
  KTWelcomeBloc() : super(KTWelcomeState.initial()) {
    on<KTWelcomeEvent>((event, emit) async {
      switch (event) {
        case KTWelcomePassDataEvent():
          await _setupData(emitter: emit, data: event.data, color: event.color);
          break;
        case KTWelcomeLoadDataEvent():
          await _loadTestData(emitter: emit);
          break;
        case KTWelcomeClickStartEvent():
          _onClickStart(oneTimeBloc: event.oneTimeBloc);
          break;
      }
    });
  }

  Future<void> _setupData(
      {required Emitter<KTWelcomeState> emitter,
      required KTWelcomeModel data,
      required String color}) async {
    final info = await PackageInfo.fromPlatform();
    emitter(state.setData(data: data, appName: info.appName, color: color));
  }

  Future<void> _loadTestData({required Emitter<KTWelcomeState> emitter}) async {
    final sharedPref = AppSharedPref.instance;
    String userCode = sharedPref.userModel?.userCode ?? '';
    String productContentCode = state.data.productContentCode;
    String testCode = state.data.testCode;

    String? completedTest = await _loadTestCompletedDataFromDb(
        userCode: userCode, productContentCode: productContentCode);

    if (completedTest != null && completedTest.isNotEmpty) {
      List<String> data = completedTest.split(',');
      String best = data[0];
      String first = data[1];
      String last = data[2];
      String attempt = data[3];
      emitter(state.setCompletedData(
          best: best, first: first, last: last, attemptCount: attempt));
    }

    TestModel? testModel = await _loadTestModelFromDb(testCode: testCode);

    // if (testVo != null) {
    //   QuestionPaperCode = testVo.getPaperQuestionCode();
    //   TotalMarks = testVo.getPaperTotalMarks();
    //   mIsAvSol = testVo.IsAVSolution();
    //   mIsTestSol = testVo.IsTextSolution();
    // }
    // todo  : this need to get question data

    // emitter(state.setData(data: data, appName: info.appName, color:color ));
  }

// todo : on click start test ( Android Logic )
// DO THIS IF NETWORK AVAILABLE
// get questions from DB
// if ( questions is not Empty )
//      - if ( isQuestionChanged )
//              - show dialog ( Title: Update Questions. Description: The questions of this test have been updated. Do you want to update the questions? )
//                  -- yes ( REST API ) -- no dismiss dialog
//      - else
//              - startTestScreen( with duration )
// else ( questions is empty )
//      - download ( REST API )
//      - show loading dialog ( The questions of this test are getting downloaded. Please wait... )

// DO THIS IF NETWORK NOT AVAILABLE
// get questions from DB
// if ( questions is not Empty )
//      - if ( isQuestionChanged )
//              - show dialog ( Questions of this test are not available. Please connect to the Internet and try again. )
//      - else
//              - startTestScreen( with duration )
// else ( questions is empty )
//      - show snack bar ( Questions of this test are not available. Please connect to the Internet and try again. )

  Future<void> _onClickStart({required WelcomeOneTimeBloc oneTimeBloc}) async {
    final connection = await (Connectivity().checkConnectivity());
    bool hasConnection = connection != ConnectivityResult.none;
    // todo : add logic

    oneTimeBloc.add(WelcomeOneTimeSnackBarEvent(message: "Start"));
  }

  // db
  Future<TestModel?> _loadTestModelFromDb({
    required String testCode,
  }) async {
    return CourseDBHelper.getTestCodeWiseTestList(testCode);
  }

  Future<String?> _loadTestCompletedDataFromDb({
    required String userCode,
    required String productContentCode,
  }) async {
    return CourseDBHelper.getTestSummaryDetails(
        productContentCode: productContentCode, userCode: userCode);
  }
}

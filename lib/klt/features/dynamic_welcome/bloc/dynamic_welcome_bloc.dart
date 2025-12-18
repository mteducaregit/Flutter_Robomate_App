import 'package:connectivity_plus/connectivity_plus.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:package_info_plus/package_info_plus.dart';
import 'package:robomate/klt/features/questions/model/questions_model.dart';
import 'package:mtcomman/models/question_model.dart';
import 'package:mtcomman/models/test_model.dart';
import 'package:mtcomman/utils/extensions.dart';

import 'package:mtcomman/helpers/app_logger.dart';
import '../../../../routes/routes.dart';
import 'package:mtcomman/storage/app_shared_pref.dart';
import 'package:mtcomman/utils/enums/switch_test.dart';
import 'package:mtcomman/utils/utils.dart';
import '../../../repository/roboassess_test_module_repository.dart';
import '../../../repository/test_module_repo.dart';
import 'package:mtcomman/models/dynamic_questions_model.dart';
import '../event/dynamic_welcome_one_time_bloc.dart';
import 'package:mtcomman/models/dynamic_welcome_model.dart';

part 'dynamic_welcome_event.dart';
part 'dynamic_welcome_state.dart';

class KTDynamicWelcomeBloc extends Bloc<KTDynamicWelcomeEvent, KTDynamicWelcomeState> {
  RoboAssessTestModuleRepository repository;
  AppSharedPref pref = AppSharedPref.instance;

  KTDynamicWelcomeBloc({required this.repository}) : super(KTDynamicWelcomeState.initial()) {
    on<KTDynamicWelcomeEvent>((event, emit) async {
      switch (event) {
        case KTDynamicWelcomePassDataEvent():
          await _setupData(emitter: emit, data: event.data, color: event.color);
          break;
        case KTDynamicWelcomeLoadAttemptEvent():
          await _loadForAttempt(emitter: emit);
          break;
        case KTDynamicWelcomeClickStartEvent():
          await _onClickStart(oneTimeBloc: event.oneTimeBloc);
          break;
        case KTDynamicWelcomeLoadTestModelEvent():
          await _loadTestModel(emitter: emit);
          break;
        case KTDynamicWelcomeFetchQuestionsEvent():
          await _onFetchQuestions(oneTimeBloc: event.oneTimeBloc);
          break;
      }
    });
  }

  Future<void> _setupData(
      {required Emitter<KTDynamicWelcomeState> emitter,
      required KTDynamicWelcomeModel data,
      required String color}) async {
    final info = await PackageInfo.fromPlatform();
    emitter(state.setData(data: data, appName: info.appName, color: color));
  }

  Future<void> _loadTestModel(
      {required Emitter<KTDynamicWelcomeState> emitter}) async {
    String testCode = state.data.testCode;
    TestModel? testModel =  await repository.loadTestModelFromDb(testCode: testCode);

    if (testModel != null) {
      String questionCode = testModel.paperQuestionCode ?? '';
      String totalMarks = testModel.paperTotalMarks ?? '';
      bool avSolution = testModel.isAVSolution ?? false;
      bool testSolution = testModel.isTextSolution ?? false;
      emitter(state.setTestModelData(
          questionCode: questionCode,
          totalMark: totalMarks,
          avSolution: avSolution,
          textSolution: testSolution));
    } else {}
  }

  // test model for UI
  Future<void> _loadForAttempt(
      {required Emitter<KTDynamicWelcomeState> emitter}) async {
    final sharedPref = AppSharedPref.instance;
    String userCode = sharedPref.userModel?.userCode ?? '';
    String productContentCode = state.data.productContentCode;

    AppLogger.debug(
        tag: "linn.welcome.attempt.code",
        message: state.data.productContentCode);

    List<dynamic> completedTest = await repository.getTestSummaryDetails(
        userCode: userCode, productContentCode: productContentCode);
    AppLogger.debug(tag: "linn.welcome.attempt.from.db", message: completedTest);

    if (completedTest.isNotEmpty) {
      AppLogger.debug(
          tag: "linn.welcome.attempt.from.db.notNull",
          message: completedTest[0]);
      AppLogger.debug(
          tag: "linn.welcome.attempt.from.db.notNull",
          message: completedTest[1]);
      AppLogger.debug(
          tag: "linn.welcome.attempt.from.db.notNull",
          message: completedTest[2]);
      AppLogger.debug(
          tag: "linn.welcome.attempt.from.db.notNull",
          message: completedTest[3]);
      AppLogger.debug(
          tag: "linn.welcome.attempt.from.db.notNull",
          message: completedTest[4]);
      AppLogger.debug(
          tag: "linn.welcome.attempt.from.db.notNull",
          message: completedTest[5]);
      // best, first, last, total , id1, id2

      String bestAttempt =
          completedTest[0] == null ? 'NA' : "${completedTest[0]}";
      String firstAttempt =
          completedTest[1] == null ? 'NA' : "${completedTest[1]}";
      String lastAttempt =
          completedTest[3] == null ? 'NA' : "${completedTest[2]}";

      emitter(state.setCompletedData(
          best: bestAttempt,
          first: firstAttempt,
          last: lastAttempt,
          attemptCount: completedTest[3]?.toInt() ?? 0));
    }
  }

/*
// ANDROID LOGIC WHEN CLICKING START TEST BUTTON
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
*/

  Future<void> _onClickStart({required DynamicWelcomeOneTimeBloc oneTimeBloc}) async {

    AppLogger.debug(tag: "lee.lar.click.start", message: "$oneTimeBloc");

    final connection = await (Connectivity().checkConnectivity());
    bool hasConnection = connection != ConnectivityResult.none;

    final onlineAssignmentId = state.data.onlineStudentAssignmentId;
     var questionList=await repository.getQuestionList(state.data.questionCode);

// todo :implement the  launchTestScreen
if( pref.testType?.equalsIgnoreCase(SwitchTest.NORMAL.name)==true)
  {
if(hasConnection)
  {
    if(questionList.isNotEmpty) {
      if (state.data.isQuestionChanged) {
        //show test update alertbox
        oneTimeBloc.add(
            DynamicWelcomeOneTimeShowUpdaterAlertEvent(shouldShow: true));
      } else {
        // startTestScreen
        add(KTDynamicWelcomeFetchQuestionsEvent(oneTimeBloc: oneTimeBloc));
      }
    }else
      {
        add(KTDynamicWelcomeFetchQuestionsEvent(oneTimeBloc: oneTimeBloc));
      }
  }else
    {
      if(questionList.isNotEmpty) {
        if (state.data.isQuestionChanged) {
          //show test update alertbox
          oneTimeBloc.add(
              DynamicWelcomeOneTimeShowUpdaterAlertEvent(shouldShow: true));
        } else {
          // startTestScreen
          add(KTDynamicWelcomeFetchQuestionsEvent(oneTimeBloc: oneTimeBloc));
        }
      }else
      {
// show toast
      }
    }
  }else if ( pref.testType?.equalsIgnoreCase(SwitchTest.DYNAMICTEST.name)==true)
    {
      if(hasConnection)
        {
          // callDynamicTest
          if(state.data.isQuestionChanged)
            {
            // omr test question
            }else
              {

              }
        }else
          {
            // show toast

          }
    }
    AppLogger.debug(tag: "lee.lar.state.onlineAssignmentId", message: onlineAssignmentId);

    List<QuestionModel> sectionList =
        await repository.loadQuestionSectionFromDb(onlineAssignmentId: onlineAssignmentId);

    AppLogger.debug(tag: "lee.lar.db.sectionList", message: sectionList.length);
    AppLogger.debug(tag: "lee.lar.state.question.change", message: state.data.isQuestionChanged);

    if (sectionList.isNotEmpty) {
      if (state.data.isQuestionChanged) {
        if (hasConnection) {
          // show will update
          oneTimeBloc.add(DynamicWelcomeOneTimeWillUpdateEvent(shouldShow: true));

        } else {
          // not available
          oneTimeBloc.add(DynamicWelcomeOneTimeNotAvailableEvent(shouldShow: true));
        }
      } else {

        oneTimeBloc.add(DynamicWelcomeOneTimePassQuestionsEvent(
            model: KTDynamicQuestionsModel.wrap(
                data: state.data,
                color: state.color,
                questionCode: state.questionCode,
                totalMarks: state.totalMark,
                isAvSolution: state.avSolution,
                isTestSolution: state.textSolution,
                attempt: state.attemptCount,
                testStartedPaperId:'',
              deviceUniqueId: ''
            ),
            onlineAssignmentId:state.data.onlineStudentAssignmentId
        ));

         try {
           var emailId = pref.userEmail;
           Map<String, dynamic> p2eventValue = {
             "af_customer_user_id": pref.userModel?.userCode,
             "user_email": "xxxx${emailId?.substring(4)}",
             "category_name": pref.selectedCourseCategory?.name,
             "course_selected": pref.selectedProduct?.courseDisplayName,
             "test_name": state?.data.testDisplayName,
             "action_performed": state.textSolution ?"test_solution_viewed":"test_started"
           };

          Utils.FALogEvent("test_taken", p2eventValue);
          Utils.AFLogEvent("test_taken", p2eventValue);

         }catch(e)
    {

    }
        oneTimeBloc.add(DynamicWelcomeOneTimeNavigateEvent(
            route: Routes.testQuestionsScreen, arguments: null));
      }
    } else {
      if (hasConnection) {
        // download
        // show loading
        add(KTDynamicWelcomeFetchQuestionsEvent(oneTimeBloc: oneTimeBloc));
      } else {
        // show snack bar
        oneTimeBloc.add(DynamicWelcomeOneTimeSnackBarEvent(
            message:
                " Questions of this test are not available. Please connect to the Internet and try again."));
      }
    }
  }

  Future<void> _onFetchQuestions(
      {required DynamicWelcomeOneTimeBloc oneTimeBloc}) async {
    oneTimeBloc.add(DynamicWelcomeOneTimeLoadingEvent(shouldShow: true));
    final isSuccess = await repository.fetchQuestions(
      date: '',
      testCode: state.data.testCode,
    );
    oneTimeBloc.add(DynamicWelcomeOneTimeLoadingEvent(shouldShow: false));
    if (isSuccess) {
      add(KTDynamicWelcomeLoadTestModelEvent());
      oneTimeBloc.add(DynamicWelcomeOneTimePassQuestionsEvent(
          model: KTDynamicQuestionsModel.wrap(
              data: state.data,
              color: state.color,
              questionCode: state.questionCode,
              totalMarks: state.totalMark,
              isAvSolution: state.avSolution,
              isTestSolution: state.textSolution,
              attempt: state.attemptCount,
           testStartedPaperId: '',
            deviceUniqueId: ''
          ),
        onlineAssignmentId:state.data.onlineStudentAssignmentId,


      ));

      try {
        var emailId = pref.userEmail;
        Map<String, dynamic> p2eventValue = {
          "af_customer_user_id": pref.userModel?.userCode,
          "user_email": "xxxx${emailId?.substring(4)}",
          "category_name": pref.selectedCourseCategory?.name,
          "course_selected": pref.selectedProduct?.courseDisplayName,
          "test_name": state?.data.testDisplayName,
          "action_performed": state.textSolution ?"test_solution_viewed":"test_started"
        };

        Utils.FALogEvent("test_taken", p2eventValue);
        Utils.AFLogEvent("test_taken", p2eventValue);

      }catch(e)
      {

      }

      oneTimeBloc.add(DynamicWelcomeOneTimeNavigateEvent(
          route: Routes.dynamicTestQuestionsScreen, arguments: null));
    } else {
      oneTimeBloc.add(DynamicWelcomeOneTimeSnackBarEvent(message: 'Unknown Error'));
    }
  }
}

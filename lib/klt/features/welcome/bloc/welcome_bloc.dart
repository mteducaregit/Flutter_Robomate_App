import 'package:connectivity_plus/connectivity_plus.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:package_info_plus/package_info_plus.dart';
import 'package:robomate/klt/features/questions/model/questions_model.dart';
import 'package:mtcomman/models/question_model.dart';
import 'package:mtcomman/models/test_model.dart';

import 'package:mtcomman/helpers/app_logger.dart';
import '../../../../routes/routes.dart';
import 'package:mtcomman/storage/app_shared_pref.dart';
import 'package:mtcomman/utils/utils.dart';
import '../../../repository/test_module_repo.dart';
import '../event/welcome_one_time_bloc.dart';
import 'package:mtcomman/models/welcome_model.dart';

part 'welcome_event.dart';
part 'welcome_state.dart';

class KTWelcomeBloc extends Bloc<KTWelcomeEvent, KTWelcomeState> {
  TestModuleRepository repository;
  AppSharedPref pref = AppSharedPref.instance;

  KTWelcomeBloc({required this.repository}) : super(KTWelcomeState.initial()) {
    on<KTWelcomeEvent>((event, emit) async {
      switch (event) {
        case KTWelcomePassDataEvent():
          await _setupData(emitter: emit, data: event.data, color: event.color);
          break;
        case KTWelcomeLoadAttemptEvent():
          await _loadForAttempt(emitter: emit);
          break;
        case KTWelcomeClickStartEvent():
          await _onClickStart(oneTimeBloc: event.oneTimeBloc);
          break;
        case KTWelcomeLoadTestModelEvent():
          await _loadTestModel(emitter: emit);
          break;
        case KTWelcomeFetchQuestionsEvent():
          await _onFetchQuestions(oneTimeBloc: event.oneTimeBloc);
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

  Future<void> _loadTestModel(
      {required Emitter<KTWelcomeState> emitter}) async {
    String testCode = state.data.testCode;
    TestModel? testModel =
        await repository.loadTestModelFromDb(testCode: testCode);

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
      {required Emitter<KTWelcomeState> emitter}) async {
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

  Future<void> _onClickStart({required WelcomeOneTimeBloc oneTimeBloc}) async {

    AppLogger.debug(tag: "lee.lar.click.start", message: "$oneTimeBloc");

    final connection = await (Connectivity().checkConnectivity());
    bool hasConnection = connection != ConnectivityResult.none;

    final code = state.questionCode;


    AppLogger.debug(tag: "lee.lar.state.code", message: code);

    List<QuestionModel> questions =
        await repository.loadQuestionsFromDb(questionCode: code);

    AppLogger.debug(tag: "lee.lar.db.questions", message: questions.length);
    AppLogger.debug(tag: "lee.lar.state.question.change", message: state.data.isQuestionChanged);

    if (questions.isNotEmpty) {
      if (state.data.isQuestionChanged) {
        if (hasConnection) {
          // show will update
          oneTimeBloc.add(WelcomeOneTimeWillUpdateEvent(shouldShow: true));

        } else {
          // not available
          oneTimeBloc.add(WelcomeOneTimeNotAvailableEvent(shouldShow: true));
        }
      } else {
        // navigate
        oneTimeBloc.add(WelcomeOneTimePassQuestionsEvent(
            model: KTQuestionsModel.wrap(
                data: state.data,
                color: state.color,
                questionCode: state.questionCode,
                totalMarks: state.totalMark,
                isAvSolution: state.avSolution,
                isTestSolution: state.textSolution,
                attempt: state.attemptCount)));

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
        oneTimeBloc.add(WelcomeOneTimeNavigateEvent(
            route: Routes.testQuestionsScreen, arguments: null));
      }
    } else {
      if (hasConnection) {
        // download
        // show loading
        add(KTWelcomeFetchQuestionsEvent(oneTimeBloc: oneTimeBloc));
      } else {
        // show snack bar
        oneTimeBloc.add(WelcomeOneTimeSnackBarEvent(
            message:
                " Questions of this test are not available. Please connect to the Internet and try again."));
      }
    }
  }

  Future<void> _onFetchQuestions(
      {required WelcomeOneTimeBloc oneTimeBloc}) async {
    oneTimeBloc.add(WelcomeOneTimeLoadingEvent(shouldShow: true));
    final isSuccess = await repository.fetchQuestions(
      date: '',
      testCode: state.data.testCode,
    );
    oneTimeBloc.add(WelcomeOneTimeLoadingEvent(shouldShow: false));
    if (isSuccess) {
      add(KTWelcomeLoadTestModelEvent());
      oneTimeBloc.add(WelcomeOneTimePassQuestionsEvent(
          model: KTQuestionsModel.wrap(
              data: state.data,
              color: state.color,
              questionCode: state.questionCode,
              totalMarks: state.totalMark,
              isAvSolution: state.avSolution,
              isTestSolution: state.textSolution,
              attempt: state.attemptCount)));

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

      oneTimeBloc.add(WelcomeOneTimeNavigateEvent(
          route: Routes.testQuestionsScreen, arguments: null));
    } else {
      oneTimeBloc.add(WelcomeOneTimeSnackBarEvent(message: 'Unknown Error'));
    }
  }
}

import 'package:connectivity_plus/connectivity_plus.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:package_info_plus/package_info_plus.dart';
import 'package:robomate/klt/features/questions/model/questions_model.dart';
import 'package:robomate/models/question_model.dart';
import 'package:robomate/models/test_model.dart';

import '../../../../helpers/app_logger.dart';
import '../../../../routes/routes.dart';
import '../../../../storage/app_shared_pref.dart';
import '../../../repository/test_module_repo.dart';
import '../event/welcome_one_time_bloc.dart';
import '../model/welcome_model.dart';

part 'welcome_event.dart';
part 'welcome_state.dart';

class KTWelcomeBloc extends Bloc<KTWelcomeEvent, KTWelcomeState> {
  TestModuleRepository repository;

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

    AppLogs.debug(
        tag: "k.product.code.w", message: state.data.productContentCode);
    List<dynamic> completedTest = await repository.getTestSummaryDetails(
        userCode: userCode, productContentCode: productContentCode);

    if (completedTest.isNotEmpty) {
      // best, first, last, total , id1, id2
      // strData[0] = row['TestBestScoreObtained']?.toString() ?? '';
      // strData[1] = row['first']?.toString() ?? '';
      // strData[2] = row['last']?.toString() ?? '';
      // strData[3] = row['TestAttemptedCount']?.toString() ?? '';
      // strData[4] = row['id1']?.toString() ?? '';
      // strData[5] = row['id2']?.toString() ?? '';

      double? best = double.tryParse(completedTest[0]);
      double? first = double.tryParse(completedTest[1]);
      double? last = double.tryParse(completedTest[2]);
      double? total = double.tryParse(completedTest[3]);

      String bestAttempt = best == null ? "NA" : best.toString();
      String firstAttempt = first == null ? "NA" : first.toString();
      String lastAttempt = last == null ? "NA" : last.toString();

      emitter(state.setCompletedData(
          best: bestAttempt,
          first: firstAttempt,
          last: lastAttempt,
          attemptCount: total?.toInt() ?? 0));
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
    final connection = await (Connectivity().checkConnectivity());
    bool hasConnection = connection != ConnectivityResult.none;
    final code = state.questionCode;

    List<QuestionModel> questions =
        await repository.loadQuestionsFromDb(questionCode: code);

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
    final sharedPref = AppSharedPref.instance;

/*    oneTimeBloc.add(WelcomeOneTimePassQuestionsEvent(
        model: KTQuestionsModel.wrap(
            data: state.data,
            color: state.color,
            questionCode: state.questionCode,
            totalMarks: state.totalMark,
            isAvSolution: state.avSolution,
            isTestSolution: state.textSolution,
            attempt: state.attemptCount)));
    oneTimeBloc.add(WelcomeOneTimeNavigateEvent(
        route: Routes.testQuestionsScreen, arguments: null));*/

    // todo : do step by step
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
      oneTimeBloc.add(WelcomeOneTimeNavigateEvent(
          route: Routes.testQuestionsScreen, arguments: null));
    } else {
      oneTimeBloc.add(WelcomeOneTimeSnackBarEvent(message: 'Unknown Error'));
    }
    // request questions from repo - server
    // if success
    //  - String message = response.getMessage();
    //  - String testCode = response.getResponseMessageTypeOne();
    //  - int onlineStudentAssignmentId = Integer.parseInt(TextUtils.isEmpty(response.geResponseMessageTypeTwo()) ? "0" : response.geResponseMessageTypeTwo());
    //  save response question list to DB
    //  save ludt to pref  MTPreferenceUtils.putString(MTConstants.KEY_DYNAMIC_USER_COURSE_UPDATE_TIME, obj.getString("ludt"), context); // this data is not defined in pref ( todo later )
    // add(KTWelcomeLoadTestModelEvent());
    // oneTimeBloc.add(WelcomeOneTimePassQuestionsEvent(
    //     model: KTQuestionsModel.wrap(
    //         data: state.data,
    //         color: state.color,
    //         questionCode: state.questionCode,
    //         totalMarks: state.totalMark,
    //         isAvSolution: state.avSolution,
    //         isTestSolution: state.textSolution,
    //         attempt: state.attemptCount)));
    // oneTimeBloc.add(WelcomeOneTimeLoadingEvent(shouldShow: false));
    // oneTimeBloc.add(WelcomeOneTimeNavigateEvent(route: Routes.testQuestionsScreen, arguments: null));
    //
    // // if failed ( message = response.errorMessage() ?? 'Unknown Error' )
    // oneTimeBloc.add(WelcomeOneTimeLoadingEvent(shouldShow: false));
    // oneTimeBloc.add(WelcomeOneTimeSnackBarEvent(message: 'Unknown Error'));
  }
}

/*

 // this is the response of questions API

{
   "qadd":[
      {
         "QuestionCode":"QS0184763",
         "QuestionID":0,
         "PaperQuestionID":0,
         "Direction":"",
         "QuestionText":"If y = $#\\frac{1}{\\sqrt{x}}$#, what will be $#\\frac{dy}{dx}$#",
         "QuestionTypeCode":"QTY001",
         "Options":{
            "OptionItems":[
               {
                  "Id":"1",
                  "Value":"$#\\sqrt{x}$#"
               },
               {
                  "Id":"2",
                  "Value":"$#{{x}^{\\frac{\\mathbf{3}}{\\mathbf{2}}}}$#"
               },
               {
                  "Id":"3",
                  "Value":"$#{{x}^{\\frac{-\\mathbf{3}}{\\mathbf{2}}}}$#"
               },
               {
                  "Id":"4",
                  "Value":"$#\\frac{-1}{2}{x^{\\frac{-\\mathbf{3}}{\\mathbf{2}}}}$#"
               }
            ]
         },
         "ColumnA":"",
         "ColumnB":"",
         "ColumnC":"",
         "Answer":"4",
         "Explanation":"<span style=\"line-height:20.8px\">&nbsp;y =&nbsp;<\/span>$#\\frac{1}{\\sqrt{x}}$#&nbsp;;&nbsp;$#\\frac{dy}{dx}$#=&nbsp;$#\\frac{-1}{2}{x^{\\frac{-\\mathbf{3}}{\\mathbf{2}}}}$#",
         "CorrectMark":1,
         "IncorrectMark":0,
         "IsTextSolution":false,
         "IsAVSolution":false,
         "IsPPTSolution":false,
         "PaperSectionID":0,
         "SectionSequence":0,
         "QuestionNo":0,
         "PaperID":0,
         "IsIntegerType":false
      },
      {
         "QuestionCode":"QS0220125",
         "QuestionID":0,
         "PaperQuestionID":0,
         "Direction":"",
         "QuestionText":"If y = x<sup><strong>3<\/strong><\/sup>, what will be $#\\frac{dy}{dx}$#",
         "QuestionTypeCode":"QTY001",
         "Options":{
            "OptionItems":[
               {
                  "Id":"1",
                  "Value":"x<sup><strong>2<\/strong><\/sup>"
               },
               {
                  "Id":"2",
                  "Value":"3x<sup><strong>2<\/strong><\/sup>"
               },
               {
                  "Id":"3",
                  "Value":"4x<sup><strong>2<\/strong><\/sup>"
               },
               {
                  "Id":"4",
                  "Value":"x<sup><strong>3<\/strong><\/sup>"
               }
            ]
         },
         "ColumnA":"",
         "ColumnB":"",
         "ColumnC":"",
         "Answer":"2",
         "Explanation":"y = $#x^{n}$# ; $#\\frac{dy}{dx}$# = $#nx^{n-1}$#",
         "CorrectMark":1,
         "IncorrectMark":0,
         "IsTextSolution":false,
         "IsAVSolution":false,
         "IsPPTSolution":false,
         "PaperSectionID":0,
         "SectionSequence":0,
         "QuestionNo":0,
         "PaperID":0,
         "IsIntegerType":false
      },
      {
         "QuestionCode":"QS0220126",
         "QuestionID":0,
         "PaperQuestionID":0,
         "Direction":"",
         "QuestionText":"If $#y = x^{-3}$#, what will be $#\\frac{dy}{dx}$#?",
         "QuestionTypeCode":"QTY001",
         "Options":{
            "OptionItems":[
               {
                  "Id":"1",
                  "Value":"$#x^{-2}$#"
               },
               {
                  "Id":"2",
                  "Value":"$#-3x^{-2}$#"
               },
               {
                  "Id":"3",
                  "Value":"$#3x^{-2}$#"
               },
               {
                  "Id":"4",
                  "Value":"none of these"
               }
            ]
         },
         "ColumnA":"",
         "ColumnB":"",
         "ColumnC":"",
         "Answer":"4",
         "Explanation":"$#\\frac{dy}{dx}=-3x^{-4}$#",
         "CorrectMark":1,
         "IncorrectMark":0,
         "IsTextSolution":false,
         "IsAVSolution":false,
         "IsPPTSolution":false,
         "PaperSectionID":0,
         "SectionSequence":0,
         "QuestionNo":0,
         "PaperID":0,
         "IsIntegerType":false
      },
      {
         "QuestionCode":"QS0220127",
         "QuestionID":0,
         "PaperQuestionID":0,
         "Direction":"",
         "QuestionText":"If $#y = x^{1\/2}$#, What&nbsp;will be $#\\frac{dy}{dx}$#?",
         "QuestionTypeCode":"QTY001",
         "Options":{
            "OptionItems":[
               {
                  "Id":"1",
                  "Value":"$#\\frac{1}{2}\\sqrt{x}$#"
               },
               {
                  "Id":"2",
                  "Value":"$#\\frac{1}{2\\sqrt{x}}$#"
               },
               {
                  "Id":"3",
                  "Value":"$#{{x}^{\\frac{\\mathbf{3}}{\\mathbf{2}}}}$#"
               },
               {
                  "Id":"4",
                  "Value":"none of these"
               }
            ]
         },
         "ColumnA":"",
         "ColumnB":"",
         "ColumnC":"",
         "Answer":"2",
         "Explanation":"$#\\frac{dy}{dx}=\\frac{1}{2}x^{-\\frac{1}{2}}$#",
         "CorrectMark":1,
         "IncorrectMark":0,
         "IsTextSolution":false,
         "IsAVSolution":false,
         "IsPPTSolution":false,
         "PaperSectionID":0,
         "SectionSequence":0,
         "QuestionNo":0,
         "PaperID":0,
         "IsIntegerType":false
      },
      {
         "QuestionCode":"QS0220128",
         "QuestionID":0,
         "PaperQuestionID":0,
         "Direction":"",
         "QuestionText":"$#\\text {If} \\; y = x, \\text {what will be}\\; \\frac{dy}{dx}?$#",
         "QuestionTypeCode":"QTY001",
         "Options":{
            "OptionItems":[
               {
                  "Id":"1",
                  "Value":"$#x^2$#"
               },
               {
                  "Id":"2",
                  "Value":"0"
               },
               {
                  "Id":"3",
                  "Value":"1"
               },
               {
                  "Id":"4",
                  "Value":"2"
               }
            ]
         },
         "ColumnA":"",
         "ColumnB":"",
         "ColumnC":"",
         "Answer":"3",
         "Explanation":"$#y = x ; \\frac{dy}{dx} = 1$#",
         "CorrectMark":1,
         "IncorrectMark":0,
         "IsTextSolution":false,
         "IsAVSolution":false,
         "IsPPTSolution":false,
         "PaperSectionID":0,
         "SectionSequence":0,
         "QuestionNo":0,
         "PaperID":0,
         "IsIntegerType":false
      }
   ],
   "qimgadd":[

   ],
   "ludt":"2024-05-16 20:42:33"
}

*/

import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:phone_state/phone_state.dart';
import 'package:mtcomman/helpers/app_common.dart';
import 'package:robomate/klt/features/questions/timer/timer_cubit.dart';
import 'package:robomate/klt/features/questions/widgets/questions_body.dart';
import 'package:robomate/klt/features/questions/widgets/questions_top_bar.dart';
import 'package:robomate/klt/features/summary/bloc/summary_bloc.dart';
import 'package:robomate/klt/features/summary/model/summary_model.dart';
import 'package:robomate/klt/features/welcome/bloc/welcome_bloc.dart';

import 'package:mtcomman/helpers/app_message.dart';
import 'package:mtcomman/models/question_model.dart';
import 'package:mtcomman/klt/types/question_type.dart';
import '../../util/confirm_dialog.dart';
import '../../util/fib_dialog.dart';
import '../../util/loading_dialog.dart';
import '../../util/match_column_dialog.dart';
import '../../util/order_dialog.dart';
import 'bloc/questions_bloc.dart';
import 'event/questions_one_time_bloc.dart';

class KTQuestionsInputScreen extends StatefulWidget {
  const KTQuestionsInputScreen({super.key});

  @override
  State<StatefulWidget> createState() => KTQuestionsInputScreenState();
}

class KTQuestionsInputScreenState extends State<KTQuestionsInputScreen>  with WidgetsBindingObserver {
List<String?> selectedOption=[];

int prevIndex=0;
int appIsPause=0;

  @override
  void initState() {
    WidgetsBinding.instance.addObserver(this); // Add observer

    final questionBloc = BlocProvider.of<KTQuestionsBloc>(context);
    // todo : if duration is 0 ,application will navigate to Summary.
    int stateTotalSecond = questionBloc.state.data.duration * 60;

    BlocProvider.of<TimerCubit>(context).start(
      totalSecond: stateTotalSecond,
      onTimeUp: () {
        BlocProvider.of<KTQuestionsBloc>(context).add(
            KTQuestionsSaveResultsEvent(
                questionOneTime: BlocProvider.of<QuestionsOneTimeBloc>(context),
                welcomeBloc: BlocProvider.of<KTWelcomeBloc>(context),
                spentTimeSecond: stateTotalSecond));
      },
    );

    BlocProvider.of<KTQuestionsBloc>(context).add(
      KTQuestionsGetSubjectEvent(),
    );
    _initializePhoneStateStream();
    super.initState();
  }
@override
void didChangeAppLifecycleState(AppLifecycleState state) {
  super.didChangeAppLifecycleState(state);
  if (state == AppLifecycleState.paused) {
    setState(() {
      appIsPause++;
    });
  }
}
void _autoSubmit(){

  int spentTime = BlocProvider.of<TimerCubit>(context).end();

  BlocProvider.of<KTQuestionsBloc>(context).add(
    KTQuestionsSaveResultsEvent(
      questionOneTime:
      BlocProvider.of<QuestionsOneTimeBloc>(context),
      welcomeBloc: BlocProvider.of<KTWelcomeBloc>(context),
      spentTimeSecond: spentTime,
    ),
  );

}
void _initializePhoneStateStream() async {
  try {
    PhoneState.stream.listen((status) {
      if (status == PhoneStateStatus.CALL_INCOMING ||
          status == PhoneStateStatus.CALL_STARTED) {
        // Show toast message when call is incoming or started
        BlocProvider.of<QuestionsOneTimeBloc>(
            context).add(  QuestionsOneTimeSnackEvent(
          message: "Don't attend the call during test",
        ));
      }
    });
  } catch (e) {

  }
}
  void _navigate(
      {required String route, required Map<String, String>? arguments}) {
    Navigator.of(context).pushReplacementNamed(route, arguments: arguments);
  }

  void _showEndDialog(
      {required int totalSkippedCount, required bool shouldShow}) {
    String title = 'Do you really want to End Test?';
    String subTitle = totalSkippedCount != 0
        ? "You haven't answer $totalSkippedCount questions"
        : '';
    shouldShow
        ? showDialog(
            context: context,
            barrierDismissible: false,
            builder: (context) => KTConfirmDialog(
                  title: title,
                  description: subTitle,
                  onCancel: () {
                    Navigator.of(context).pop();
                  },
                  onConfirm: () {
                    Navigator.of(context).pop();

                    int spentTime = BlocProvider.of<TimerCubit>(context).end();

                    BlocProvider.of<KTQuestionsBloc>(context).add(
                      KTQuestionsSaveResultsEvent(
                        questionOneTime:
                            BlocProvider.of<QuestionsOneTimeBloc>(context),
                        welcomeBloc: BlocProvider.of<KTWelcomeBloc>(context),
                        spentTimeSecond: spentTime,
                      ),
                    );
                  },
                  cancelText: "No",
                  confirmText: "Yes",
                ))
        : Navigator.of(context).pop();
  }

  void _showLoading({required bool shouldShow}) {
    shouldShow
        ? showDialog(
            context: context,
            barrierDismissible: false,
            builder: (context) => const PopScope(
                  canPop: false,
                  child: KTLoadingDialog(title: "Saving results..."),
                ))
        : Navigator.of(context).pop();
  }

  void _showSnackBar({required String message}) {
    final scaffoldMessenger = ScaffoldMessenger.of(context);
    scaffoldMessenger.showSnackBar(
      SnackBar(
        content: Text(message),
        duration: const Duration(seconds: 2),
      ),
    );
  }

  void _passSummary({required SummaryModel data}) {
    BlocProvider.of<KTSummaryBloc>(context).add(
      KTSummarySetDataEvent(data: data),
      // data.duration),
    );
  }

   void _showFIBDialog({required bool shouldShow, required int index})
   {
     shouldShow
         ? showDialog(
         context: context,
         barrierDismissible: false,
         builder: (context) => KTFIBDialog(
           title: 'Your Answer',
           onCancel: () {
             Navigator.of(context).pop();
           },
           onSubmit: (value) {
             AppLogger.log("submit value : ${value}");
             BlocProvider.of<KTQuestionsBloc>(context).add(
                 KTQuestionsSetUserSelectedAnswerEvent(
                     index: index,
                     userSelectedAnswer: value));
             BlocProvider.of<KTQuestionsBloc>(context).add(
                 KTQuestionsLoadRefreshEvent());

             Navigator.of(context).pop();
           },
           cancelText: "Cancel",
           submitText: "Submit",
         ))


         : Navigator.of(context).pop();
   }

  void _showMatchColumnDialog({required bool shouldShow, required int index , required String initAnswer})
  {
    shouldShow
        ? showDialog(
        context: context,
        barrierDismissible: false,
        builder: (context) => KTMatchColumnDialog(
          initAnswer:initAnswer ,
          title: 'Your Answer',
          onCancel: () {
            Navigator.of(context).pop();
          },
          onSubmit: (value) {
            BlocProvider.of<KTQuestionsBloc>(context).add(
                KTQuestionsSetUserSelectedAnswerEvent(
                    index: index,
                    userSelectedAnswer: value));
            BlocProvider.of<KTQuestionsBloc>(context).add(
                KTQuestionsLoadRefreshEvent());
            Navigator.of(context).pop();

          },
          cancelText: "Cancel",
          submitText: "Submit",
        ))


        : Navigator.of(context).pop();
  }
  void _showOrderDialog({required bool shouldShow, required int index, required QuestionModel question})
  {
    shouldShow
        ? showDialog(
        context: context,
        barrierDismissible: false,
        builder: (context) => KTOrderDialog(
          title: 'Your Answer',
          question: question,
          onCancel: () {
            Navigator.of(context).pop();
          },
          onSubmit: (value) {
            AppLogger.log("submit value before : ${value}");
           String strlnt=value.join(",");
            AppLogger.log("submit value after : ${strlnt}");

            BlocProvider.of<KTQuestionsBloc>(context).add(
                KTQuestionsSetUserSelectedAnswerEvent(
                    index: index,
                    userSelectedAnswer: strlnt));
            BlocProvider.of<KTQuestionsBloc>(context).add(
                KTQuestionsLoadRefreshEvent());
            Navigator.of(context).pop();
          },
          cancelText: "Cancel",
          submitText: "Submit",
        ))


        : Navigator.of(context).pop();
  }
void _showAlertDialog({ required String title,required String message }){
  AppMessage.showAlertDialog(context, title: title, content: message, positiveButtonText: "Ok");
}
@override
  Widget build(BuildContext context) {
  if(appIsPause>=1 && appIsPause<3){
    BlocProvider.of<QuestionsOneTimeBloc>(
        context).add(QuestionsOneTimeAlertDialogEvent(title:"warning", message: "Please do not switch the tab or the test will be submitted after 2 tries."));
  }else if(appIsPause>=3){
    BlocProvider.of<QuestionsOneTimeBloc>(
        context).add(QuestionsOneTimeAutoSubmitEvent());
  }

    return BlocListener<QuestionsOneTimeBloc, QuestionsOneTimeState>(
      listener: (context, state) {
        switch (state) {
          case QuestionsOneTimeInitial():
            break;
          case QuestionsOneTimeNavigate():
            _navigate(route: state.route, arguments: state.arguments);
            break;
          case QuestionsOneTimeEndDialog():
            _showEndDialog(
                totalSkippedCount: state.totalSkippedCount,
                shouldShow: state.shouldShow);
            break;
          case QuestionsOneTimeLoadingDialog():
            _showLoading(shouldShow: state.shouldShow);
            break;
          case QuestionsOneTimeSnack():
            _showSnackBar(message: state.message);
            break;
          case QuestionsOneTimePassSummary():
            _passSummary(data: state.model);
            break;
          case QuestionsOneTimeFIBDialog():
            _showFIBDialog(shouldShow: state.shouldShow,index: state.index);
            break;
          case QuestionsOneTimeMatchColumnDialog():
            _showMatchColumnDialog(shouldShow: state.shouldShow,index: state.index,initAnswer: state.initAnswer);
            break;
          case QuestionsOneTimeOrderDialog():
            _showOrderDialog(shouldShow: state.shouldShow,index: state.index,question: state.model);
            break;
          case QuestionsOneTimeAutoSubmit():
           _autoSubmit();
           break;
          case QuestionsOneTimeAlertDialog():
            _showAlertDialog(title: state.title,message: state.message);
            break;
        }
      },
      child: BlocBuilder<KTQuestionsBloc, KTQuestionsState>(
        builder: (context, state) {
          return PopScope(
              canPop: false,
              //When false, blocks the current route from being popped.
              onPopInvoked: (didPop) {},
              child: Scaffold(
                  appBar: QuestionsTopBar(
                    testName: state.data.testDisplayName,
                    subjectName: state.subjectDisplayName,
                    color: state.subjectColor,
                    onHelpClick: () {},
                    onTimeUp: () {
                      BlocProvider.of<KTQuestionsBloc>(context).add(
                        KTQuestionsNavigateEvent(
                            oneTimeBloc:
                                BlocProvider.of<QuestionsOneTimeBloc>(context)),
                      );
                    },
                  ),
                  body: switch (state.uiState) {
                    QuestionsUiLoading() =>
                      const Center(child: CircularProgressIndicator()),
                    QuestionsUiError() => const SizedBox(
                      width: double.maxFinite,
                      height: double.maxFinite,
                      child: Center(
                        child: Text("There is no test"),
                      ),
                    ),
                    QuestionsUiHasData() => QuestionsHasDataScreen(
                      isRefresh:state.isRefresh ,
                        onSkip: (int index) {
                          BlocProvider.of<KTQuestionsBloc>(context)
                              .add(KTQuestionsSetSkipAnswerEvent());
                        },
                        onNext: (int index) {
                          BlocProvider.of<KTQuestionsBloc>(context)
                              .add(KTQuestionsClickNextEvent());
                        },
                        onEnd: () {
                          BlocProvider.of<KTQuestionsBloc>(context).add(
                              KTQuestionsClickEndEvent(
                                  oneTimeBloc:
                                      BlocProvider.of<QuestionsOneTimeBloc>(
                                          context)));
                        },
                        questions:
                            (state.uiState as QuestionsUiHasData).questions,
                        currentIndex: state.currentIndex,
                        onTabItem: (int tabbedIndex) {
                          BlocProvider.of<KTQuestionsBloc>(context).add(
                              KTQuestionsTabIndexEvent(index: tabbedIndex));
                        },
                        onSelectedAnswer: (String selectedAnswer, int index) {
                          QuestionType type = QuestionType.fromValue((state.uiState as QuestionsUiHasData).questions[state.currentIndex].questionType ?? '');
                          switch (type) {
                            case QuestionType.singleChoice:
                            case QuestionType.matchColumn:
                            case QuestionType.booleanChoice:
                            case QuestionType.fib:
                            case QuestionType.order:
                            BlocProvider.of<KTQuestionsBloc>(context).add(
                                KTQuestionsSetUserSelectedAnswerEvent(
                                    index: index,
                                    userSelectedAnswer: selectedAnswer));
                            break;
                            case QuestionType.multipleChoice:

                              if(index!=prevIndex) {
                                if (selectedOption.contains(selectedAnswer) ==
                                    true) {
                                  selectedOption.remove(selectedAnswer);
                                } else {
                                  selectedOption.add(selectedAnswer);
                                }
                                selectedOption.sort();
                              }else
                                {
                                  prevIndex=index;
                                  selectedOption.clear();
                                  selectedOption.addAll( (state.uiState as QuestionsUiHasData).questions[state.currentIndex].userSelectedOption!.split(","));

                                  if (selectedOption.contains(selectedAnswer) ==
                                      true) {
                                    selectedOption.remove(selectedAnswer);
                                  } else {
                                    selectedOption.add(selectedAnswer);
                                  }
                                  selectedOption.sort();

                                }
                              var strOption = selectedOption.join(",");
                              BlocProvider.of<KTQuestionsBloc>(context).add(
                                  KTQuestionsSetUserSelectedAnswerEvent(
                                      index: index,
                                      userSelectedAnswer: strOption));
                              break;
                            default:
                              BlocProvider.of<KTQuestionsBloc>(context).add(
                                  KTQuestionsSetUserSelectedAnswerEvent(
                                      index: index,
                                      userSelectedAnswer: selectedAnswer));
                              break;
                          }


                        }, onSelectedAnswerDialog: (answer, indexValue) {
                      QuestionType type = QuestionType.fromValue((state.uiState as QuestionsUiHasData).questions[state.currentIndex].questionType ?? '');
                      switch (type) {
                        case QuestionType.singleChoice:
                          break;
                        case QuestionType.multipleChoice:
                          break;
                        case QuestionType.matchColumn:
                          BlocProvider.of<KTQuestionsBloc>(context)
                              .add(KTQuestionsSelectMatchColumnDialogEvent( oneTimeBloc:
                          BlocProvider.of<QuestionsOneTimeBloc>(
                              context),index: indexValue,
                            initAnswer: answer
                          ));
                          break;
                        case QuestionType.booleanChoice:
                          break;
                        case QuestionType.fib:
                          BlocProvider.of<KTQuestionsBloc>(context)
                              .add(KTQuestionsSelectFIBDialogEvent( oneTimeBloc:
                          BlocProvider.of<QuestionsOneTimeBloc>(
                              context),index: indexValue
                          ));
                          break;
                        case QuestionType.order:
                          BlocProvider.of<KTQuestionsBloc>(context)
                              .add(KTQuestionsSelectOrderDialogEvent( oneTimeBloc:
                          BlocProvider.of<QuestionsOneTimeBloc>(
                              context),index: indexValue,question: (state.uiState as QuestionsUiHasData).questions[state.currentIndex]
                          ));
                          break;
                      }


                    },
                      )
                  }));
        },
      ),
    );
  }
}

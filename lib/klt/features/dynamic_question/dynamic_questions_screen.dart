import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:robomate/helpers/app_common.dart';
import 'package:robomate/klt/features/questions/timer/timer_cubit.dart';
import 'package:robomate/klt/features/summary/bloc/summary_bloc.dart';
import 'package:robomate/klt/features/summary/model/summary_model.dart';
import 'package:robomate/klt/features/welcome/bloc/welcome_bloc.dart';
import '../../../models/question_model.dart';
import '../../core/types/question_type.dart';
import '../../util/confirm_dialog.dart';
import '../../util/fib_dialog.dart';
import '../../util/loading_dialog.dart';
import '../../util/match_column_dialog.dart';
import '../../util/order_dialog.dart';
import '../dynamic_summary/bloc/dynamic_summary_bloc.dart';
import 'bloc/dynamic_questions_bloc.dart';
import 'dynamic_widget/dynamic_questions_body.dart';
import 'dynamic_widget/dynamic_questions_top_bar.dart';
import 'event/dynamic_questions_one_time_bloc.dart';

class KTDynamicQuestionsInputScreen extends StatefulWidget {
  const KTDynamicQuestionsInputScreen({super.key});

  @override
  State<StatefulWidget> createState() => KTDynamicQuestionsInputScreenState();
}

class KTDynamicQuestionsInputScreenState
    extends State<KTDynamicQuestionsInputScreen> {
  List<String?> selectedOption = [];

  int prevIndex = 0;
  @override
  void initState() {
    final questionBloc = BlocProvider.of<KTDynamicQuestionsBloc>(context);
    // todo : if duration is 0 ,application will navigate to Summary.
    int stateTotalSecond = questionBloc.state.data.duration * 60;

    BlocProvider.of<TimerCubit>(context).start(
      totalSecond: stateTotalSecond,
      onTimeUp: () {
        BlocProvider.of<KTDynamicQuestionsBloc>(context).add(
            KTDynamicQuestionsSaveResultsEvent(
                questionOneTime:
                    BlocProvider.of<DynamicQuestionsOneTimeBloc>(context),
                welcomeBloc: BlocProvider.of<KTWelcomeBloc>(context),
                spentTimeSecond: stateTotalSecond));
      },
    );

    BlocProvider.of<KTDynamicQuestionsBloc>(context).add(
      KTDynamicQuestionsGetSectionEvent(
          oneTimeBloc: BlocProvider.of<DynamicQuestionsOneTimeBloc>(context)),
    );
    BlocProvider.of<KTDynamicQuestionsBloc>(context).add(
      KTDynamicQuestionsGetSubjectEvent(),
    );
    BlocProvider.of<KTDynamicQuestionsBloc>(context).add(
      KTUpdateDynamicQuestionStatusEvent(status: "started"),
    );
    super.initState();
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

                    BlocProvider.of<KTDynamicQuestionsBloc>(context).add(
                      KTDynamicQuestionsSaveResultsEvent(
                        questionOneTime:
                            BlocProvider.of<DynamicQuestionsOneTimeBloc>(
                                context),
                        welcomeBloc: BlocProvider.of<KTWelcomeBloc>(context),
                        spentTimeSecond: spentTime,
                      ),
                    );
                  },
                  cancelText: "No",
                  confirmText: "Yes",
                ))
        : {
            BlocProvider.of<KTDynamicQuestionsBloc>(context).add(
              KTDynamicQuestionsSaveResultsEvent(
                questionOneTime:
                    BlocProvider.of<DynamicQuestionsOneTimeBloc>(context),
                welcomeBloc: BlocProvider.of<KTWelcomeBloc>(context),
                spentTimeSecond: BlocProvider.of<TimerCubit>(context).end(),
              ),
            )
          };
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
    BlocProvider.of<KTDynamicSummaryBloc>(context).add(
      KTDynamicSummarySetDataEvent(data: data),
      // data.duration),
    );
  }

  void _showFIBDialog({required bool shouldShow, required int index}) {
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
                    AppLogger.log("submit value : $value");
                    BlocProvider.of<KTDynamicQuestionsBloc>(context).add(
                      KTDynamicQuestionsSetUserSelectedAnswerEvent(
                        index: index,
                        userSelectedAnswer: value,
                      ),
                    );
                    BlocProvider.of<KTDynamicQuestionsBloc>(context)
                        .add(KTDynamicQuestionsLoadRefreshEvent());

                    Navigator.of(context).pop();
                  },
                  cancelText: "Cancel",
                  submitText: "Submit",
                ))
        : Navigator.of(context).pop();
  }

  void _showMatchColumnDialog(
      {required bool shouldShow,
      required int index,
      required String initAnswer}) {
    shouldShow
        ? showDialog(
            context: context,
            barrierDismissible: false,
            builder: (context) => KTMatchColumnDialog(
                  initAnswer: initAnswer,
                  title: 'Your Answer',
                  onCancel: () {
                    Navigator.of(context).pop();
                  },
                  onSubmit: (value) {
                    BlocProvider.of<KTDynamicQuestionsBloc>(context).add(
                        KTDynamicQuestionsSetUserSelectedAnswerEvent(
                            index: index, userSelectedAnswer: value));
                    BlocProvider.of<KTDynamicQuestionsBloc>(context)
                        .add(KTDynamicQuestionsLoadRefreshEvent());
                    Navigator.of(context).pop();
                  },
                  cancelText: "Cancel",
                  submitText: "Submit",
                ))
        : Navigator.of(context).pop();
  }

  void _showOrderDialog(
      {required bool shouldShow,
      required int index,
      required QuestionModel question}) {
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
                    AppLogger.log("submit value before : $value");
                    String strlnt = value.join(",");
                    AppLogger.log("submit value after : $strlnt");

                    BlocProvider.of<KTDynamicQuestionsBloc>(context).add(
                        KTDynamicQuestionsSetUserSelectedAnswerEvent(
                            index: index, userSelectedAnswer: strlnt));
                    BlocProvider.of<KTDynamicQuestionsBloc>(context)
                        .add(KTDynamicQuestionsLoadRefreshEvent());
                    Navigator.of(context).pop();
                  },
                  cancelText: "Cancel",
                  submitText: "Submit",
                ))
        : Navigator.of(context).pop();
  }

  void _setTimer(int totalSecond) {
    BlocProvider.of<TimerCubit>(context).start(
      totalSecond: totalSecond,
      onTimeUp: () {
        BlocProvider.of<KTDynamicQuestionsBloc>(context).add(
            KTDynamicQuestionsSaveResultsEvent(
                questionOneTime:
                    BlocProvider.of<DynamicQuestionsOneTimeBloc>(context),
                welcomeBloc: BlocProvider.of<KTWelcomeBloc>(context),
                spentTimeSecond: totalSecond));
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    return BlocListener<DynamicQuestionsOneTimeBloc,
        DynamicQuestionsOneTimeState>(
      listener: (context, state) {
        switch (state) {
          case DynamicQuestionsOneTimeInitial():
            break;
          case DynamicQuestionsOneTimeNavigate():
            _navigate(route: state.route, arguments: state.arguments);
            break;
          case DynamicQuestionsOneTimeEndDialog():
            _showEndDialog(
                totalSkippedCount: state.totalSkippedCount,
                shouldShow: state.shouldShow);
            break;
          case DynamicQuestionsOneTimeLoadingDialog():
            _showLoading(shouldShow: state.shouldShow);
            break;
          case DynamicQuestionsOneTimeSnack():
            _showSnackBar(message: state.message);
            break;
          case DynamicQuestionsOneTimePassSummary():
            _passSummary(data: state.model);
            break;
          case DynamicQuestionsOneTimeFIBDialog():
            _showFIBDialog(shouldShow: state.shouldShow, index: state.index);
            break;
          case DynamicQuestionsOneTimeMatchColumnDialog():
            _showMatchColumnDialog(
                shouldShow: state.shouldShow,
                index: state.index,
                initAnswer: state.initAnswer);
            break;
          case DynamicQuestionsOneTimeOrderDialog():
            _showOrderDialog(
                shouldShow: state.shouldShow,
                index: state.index,
                question: state.model);
            break;
          case DynamicQuestionsTimerSet():
            _setTimer(state.totalSecond);
            break;
        }
      },
      child: BlocBuilder<KTDynamicQuestionsBloc, KTDynamicQuestionsState>(
        builder: (context, state) {
          return PopScope(
              canPop: false,
              //When false, blocks the current route from being popped.
              onPopInvoked: (didPop) {},
              child: Scaffold(
                  appBar: DynamicQuestionsTopBar(
                    testName: state.data.testDisplayName,
                    subjectName: state.subjectDisplayName,
                    color: "#20b688",
                    onHelpClick: () {},
                    onTimeUp: () {
                      BlocProvider.of<KTDynamicQuestionsBloc>(context).add(
                        KTDynamicQuestionsNavigateEvent(
                            oneTimeBloc:
                                BlocProvider.of<DynamicQuestionsOneTimeBloc>(
                                    context)),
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
                    QuestionsUiHasQuestionData() =>
                      DynamicQuestionsHasDataScreen(
                        isRefresh: state.isRefresh,
                        onSkip: (int index) {
                          BlocProvider.of<KTDynamicQuestionsBloc>(context)
                              .add(KTDynamicQuestionsSetSkipAnswerEvent());
                        },
                        onNext: (int index) {
                          BlocProvider.of<KTDynamicQuestionsBloc>(context)
                              .add(KTDynamicQuestionsClickNextEvent());
                        },
                        onEnd: () {
                          BlocProvider.of<KTDynamicQuestionsBloc>(context).add(
                              KTDynamicQuestionsClickEndEvent(
                                  oneTimeBloc: BlocProvider.of<
                                      DynamicQuestionsOneTimeBloc>(context)));
                        },
                        onSelectedSection: (index) {
                          BlocProvider.of<KTDynamicQuestionsBloc>(context).add(
                              KTDynamicQuestionsSectionSelectEvent(
                                  oneTimeBloc: BlocProvider.of<
                                      DynamicQuestionsOneTimeBloc>(context),
                                  index: index));
                        },
                        section: (state.uiState as QuestionsUiHasQuestionData)
                                .section ??
                            [],
                        questions: (state.uiState as QuestionsUiHasQuestionData)
                            .questions,
                        questionCurrentIndex: state.questionCurrentIndex,
                        sectionCurrentIndex: state.sectionCurrentIndex,
                        onTabItem: (int tabbedIndex) {
                          BlocProvider.of<KTDynamicQuestionsBloc>(context).add(
                              KTDynamicQuestionsTabIndexEvent(
                                  index: tabbedIndex));
                        },
                        onTabSectionItem: (int tabbedIndex) {
                          BlocProvider.of<KTDynamicQuestionsBloc>(context).add(
                              KTDynamicSectionTabIndexEvent(
                                  index: tabbedIndex));
                        },
                        onSelectedAnswer: (String selectedAnswer, int index) {
                          QuestionType type = QuestionType.fromValue(
                              (state.uiState as QuestionsUiHasQuestionData)
                                      .questions[state.questionCurrentIndex]
                                      .questionType ??
                                  '');
                          switch (type) {
                            case QuestionType.singleChoice:
                            case QuestionType.matchColumn:
                            case QuestionType.booleanChoice:
                            case QuestionType.fib:
                            case QuestionType.order:
                              BlocProvider.of<KTDynamicQuestionsBloc>(context).add(
                                  KTDynamicQuestionsSetUserSelectedAnswerEvent(
                                      index: index,
                                      userSelectedAnswer: selectedAnswer));
                              break;
                            case QuestionType.multipleChoice:
                              if (index != prevIndex) {
                                if (selectedOption.contains(selectedAnswer) ==
                                    true) {
                                  selectedOption.remove(selectedAnswer);
                                } else {
                                  selectedOption.add(selectedAnswer);
                                }
                                selectedOption.sort();
                              } else {
                                prevIndex = index;
                                selectedOption.clear();
                                selectedOption.addAll((state.uiState
                                        as QuestionsUiHasQuestionData)
                                    .questions[state.questionCurrentIndex]
                                    .userSelectedOption!
                                    .split(","));

                                if (selectedOption.contains(selectedAnswer) ==
                                    true) {
                                  selectedOption.remove(selectedAnswer);
                                } else {
                                  selectedOption.add(selectedAnswer);
                                }
                                selectedOption.sort();
                              }
                              var strOption = selectedOption.join(",");
                              BlocProvider.of<KTDynamicQuestionsBloc>(context).add(
                                  KTDynamicQuestionsSetUserSelectedAnswerEvent(
                                      index: index,
                                      userSelectedAnswer: strOption));
                              break;
                            default:
                              BlocProvider.of<KTDynamicQuestionsBloc>(context).add(
                                  KTDynamicQuestionsSetUserSelectedAnswerEvent(
                                      index: index,
                                      userSelectedAnswer: selectedAnswer));
                              break;
                          }
                        },
                        onSelectedAnswerDialog: (answer, indexValue) {
                          QuestionType type = QuestionType.fromValue(
                              (state.uiState as QuestionsUiHasQuestionData)
                                      .questions[state.questionCurrentIndex]
                                      .questionType ??
                                  '');
                          switch (type) {
                            case QuestionType.singleChoice:
                              break;
                            case QuestionType.multipleChoice:
                              break;
                            case QuestionType.matchColumn:
                              BlocProvider.of<KTDynamicQuestionsBloc>(context).add(
                                  KTDynamicQuestionsSelectMatchColumnDialogEvent(
                                      oneTimeBloc: BlocProvider.of<
                                          DynamicQuestionsOneTimeBloc>(context),
                                      index: indexValue,
                                      initAnswer: answer));
                              break;
                            case QuestionType.booleanChoice:
                              break;
                            case QuestionType.fib:
                              BlocProvider.of<KTDynamicQuestionsBloc>(context)
                                  .add(KTDynamicQuestionsSelectFIBDialogEvent(
                                      oneTimeBloc: BlocProvider.of<
                                          DynamicQuestionsOneTimeBloc>(context),
                                      index: indexValue));
                              break;
                            case QuestionType.order:
                              BlocProvider.of<KTDynamicQuestionsBloc>(context)
                                  .add(KTDynamicQuestionsSelectOrderDialogEvent(
                                      oneTimeBloc: BlocProvider.of<
                                          DynamicQuestionsOneTimeBloc>(context),
                                      index: indexValue,
                                      question: (state.uiState
                                                  as QuestionsUiHasQuestionData)
                                              .questions[
                                          state.questionCurrentIndex]));
                              break;
                          }
                        },
                        onMark: (index) {
                          BlocProvider.of<KTDynamicQuestionsBloc>(context).add(
                              KTDynamicQuestionsClickOnMarkEvent(index: index));
                        },
                      )
                  }));
        },
      ),
    );
  }
}

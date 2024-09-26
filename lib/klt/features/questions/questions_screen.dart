import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:robomate/helpers/app_common.dart';
import 'package:robomate/klt/features/questions/timer/timer_cubit.dart';
import 'package:robomate/klt/features/questions/widgets/questions_body.dart';
import 'package:robomate/klt/features/questions/widgets/questions_top_bar.dart';
import 'package:robomate/klt/features/summary/bloc/summary_bloc.dart';
import 'package:robomate/klt/features/summary/model/summary_model.dart';
import 'package:robomate/klt/features/welcome/bloc/welcome_bloc.dart';

import '../../util/confirm_dialog.dart';
import '../../util/loading_dialog.dart';
import 'bloc/questions_bloc.dart';
import 'event/questions_one_time_bloc.dart';

class KTQuestionsInputScreen extends StatefulWidget {
  const KTQuestionsInputScreen({super.key});

  @override
  State<StatefulWidget> createState() => KTQuestionsInputScreenState();
}

class KTQuestionsInputScreenState extends State<KTQuestionsInputScreen> {
  @override
  void initState() {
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

  @override
  Widget build(BuildContext context) {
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
                          BlocProvider.of<KTQuestionsBloc>(context).add(
                              KTQuestionsSetUserSelectedAnswerEvent(
                                  index: index,
                                  userSelectedAnswer: selectedAnswer));
                        },
                      )
                  }));
        },
      ),
    );
  }
}

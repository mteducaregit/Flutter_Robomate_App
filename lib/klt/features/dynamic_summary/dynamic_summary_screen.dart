import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:mtcomman/helpers/app_common.dart';
import 'package:robomate/klt/features/answers/bloc/answer_bloc.dart';
import 'package:robomate/klt/features/answers/model/answer_model.dart';
import 'package:robomate/klt/features/summary/event/summary_one_time_bloc.dart';
import 'package:robomate/klt/features/summary/widgets/radical_progress.dart';
import 'package:robomate/klt/features/summary/widgets/summary_button.dart';
import 'package:robomate/klt/features/summary/widgets/summary_header.dart';
import 'package:robomate/klt/features/summary/widgets/summary_result.dart';

import '../../util/prompt_dialog.dart';
import '../dynamic_answer/model/dynamic_answer_model.dart';
import '../chapters/bloc/chapters_test_bloc.dart';
import '../dynamic_answer/bloc/dynamic_answer_bloc.dart';
import 'bloc/dynamic_summary_bloc.dart';
import 'event/dynamic_summary_one_time_bloc.dart';

class KTDynamicSummaryScreen extends StatefulWidget {
  const KTDynamicSummaryScreen({super.key});

  @override
  State<StatefulWidget> createState() => KTSummaryScreenState();
}

class KTSummaryScreenState extends State<KTDynamicSummaryScreen> {
  @override
  void initState() {
    BlocProvider.of<KTDynamicSummaryBloc>(context).add(
      KTDynamicSummarySyncDataEvent(
          oneTimeBloc: BlocProvider.of<DynamicSummaryOneTimeBloc>(context)),
    );
    super.initState();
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

  void _showOkDialog({required bool shouldShow, required String title}) {
    shouldShow
        ? showDialog(
            context: context,
            barrierDismissible: false,
            builder: (context) => PopScope(
                  canPop: false,
                  child: KTPromptDialog(
                    title: title,
                    onClick: () {
                      Navigator.of(context).pop();
                    },
                    btnText: 'OK',
                  ),
                ))
        : Navigator.of(context).pop();
  }

  void _navigate(
      {required String route, required Map<String, String>? arguments}) {
    Navigator.of(context).pushReplacementNamed(route, arguments: arguments);
  }

  void _passAnswers({required KTDynamicAnswerModel data}) {
    BlocProvider.of<KTDynamicAnswerBloc>(context).add(
      KTDynamicAnswerSetDataEvent(model: data),
    );
  }

  @override
  Widget build(BuildContext context) {
    return BlocListener<DynamicSummaryOneTimeBloc, DynamicSummaryOneTimeState>(
      listener: (context, state) {
        switch (state) {
          case DynamicSummaryOneTimeInitial():
            break;
          case DynamicSummaryOneTimeSnack():
            _showSnackBar(message: state.message);
            break;
          case DynamicSummaryOneTimeOkDialog():
            _showOkDialog(
              shouldShow: state.shouldShow,
              title: state.message,
            );
            break;
          case DynamicSummaryOneTimePassAnswers():
            _passAnswers(data: state.model);
            break;
          case DynamicSummaryOneTimeNavigate():
            _navigate(route: state.route, arguments: state.arguments);
            break;
        }
      },
      child: BlocBuilder<KTDynamicSummaryBloc, KTDynamicSummaryState>(
        builder: (context, state) {
          const Color color = Colors.green;
          int questions = state.data.numberOfQuestions;
          int rightAns = state.data.rightAnswerCounts;
          int attempts = state.data.numberOfAttempts;
          int wrongAns = state.data.wrongAnswerCounts;
          int skippedCount = state.data.skippedCount;

          int realQuestionCount = questions == 0 ? rightAns+wrongAns : questions;

          AppLogger.debug(tag: "linn.summary", message: "$rightAns : $questions");
          return PopScope(
              canPop: false,
              onPopInvoked: (didPop) {},
              child: Padding(
                padding: const EdgeInsets.all(8.0),
                child:
                Column(children: [
                  SummaryHeader(username: state.username),
                  Expanded(
                    flex: 1,
                    child: RadicalProgress(
                      answers: rightAns,
                      questions: realQuestionCount,
                      color: color,
                    ),
                  ),
                  SummaryResultSection(
                    questions: questions,
                    attempts: attempts,
                    rightAns: rightAns,
                    wrongAns: wrongAns,
                    skippedCount: skippedCount,
                    spentTime: state.data.timeSpent,
                  ),
                  SummaryButtonSection(
                    onCancel: () {
                      BlocProvider.of<KTChaptersBloc>(context).add(
                        KTChaptersRefreshDataEvent(),
                      );
                      Navigator.of(context).pop();
                    },
                    onView: () {
                      BlocProvider.of<KTDynamicSummaryBloc>(context).add(
                        KTDynamicSummaryClickViewEvent(
                            oneTimeBloc:
                                BlocProvider.of<DynamicSummaryOneTimeBloc>(context)),
                      );
                    },
                    color: color,
                    enabled: state.enabledViewSolution,
                  )
                ]),
              ));
        },
      ),
    );
  }
}

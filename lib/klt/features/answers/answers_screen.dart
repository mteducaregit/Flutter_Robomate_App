import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:robomate/klt/features/answers/event/answer_one_time_bloc.dart';
import 'package:robomate/klt/features/answers/widgets/answer_body.dart';
import 'package:robomate/klt/features/answers/widgets/answer_top_bar.dart';

import 'package:mtcomman/utils/utils.dart';
import '../../util/dynamic_prompt_dialog.dart';
import '../../util/prompt_dialog.dart';
import '../chapters/bloc/chapters_test_bloc.dart';
import 'bloc/answer_bloc.dart';

class KTAnswersOutputScreen extends StatefulWidget {
  const KTAnswersOutputScreen({super.key});

  @override
  State<StatefulWidget> createState() => KTAnswersOutputScreenState();
}

class KTAnswersOutputScreenState extends State<KTAnswersOutputScreen> {
  @override
  void initState() {
    super.initState();
  }

  void _showAnswerDialog({required bool shouldShow, required String content}) {
    shouldShow
        ? showDialog(
            context: context,
            barrierDismissible: false,
            builder: (context) => PopScope(
                  canPop: false,
                  child: KTDynamicPromptDialog(
                    content: content,
                    onClick: () {
                      Navigator.of(context).pop();
                    },
                    btnText: 'Close',
                  ),
                ))
        : Navigator.of(context).pop();
  }

  @override
  Widget build(BuildContext context) {
    return BlocListener<AnswerOneTimeBloc, AnswerOneTimeState>(
      listener: (context, state) {
        switch (state) {
          case AnswerOneTimeInitial():
            break;
          case AnswerOneTimeShowAnswerDialog():
            _showAnswerDialog(
                shouldShow: state.shouldShow, content: state.content);
            break;
        }
      },
      child: BlocBuilder<KTAnswerBloc, KTAnswerState>(
        builder: (context, state) {
          return Scaffold(
              appBar: AnswerTopBar(
                testName: state.data.testDisplayName,
                subjectName: state.subjectDisplayName,
                spentTimeSecond: 0,
                // todo : time spent in each question
                color: state.subjectColor,
                onBack: () {
                  BlocProvider.of<KTChaptersBloc>(context).add(
                    KTChaptersRefreshDataEvent(),
                  );
                  Navigator.of(context).pop();
                },
              ),
              body: state.lastAttemptQuestions.isNotEmpty
                  ? AnswerBody(
                      onClickPdf: (String explanation) {
                        Map<String,dynamic> eventValue = {
                          "Action_performed" :"Action_performed",
                          "test_name":state.data.testDisplayName,
                          "Av_solution_clicked":"Yes"
                        };
                        Utils.AFLogEvent("Test_Assessment", eventValue);
                        Utils.FALogEvent("Test_Assessment", eventValue);
                        Utils.FLlogEvent("Test_Assessment", eventValue);

                        BlocProvider.of<KTAnswerBloc>(context).add(
                            KTAnswerClickPdfEvent(
                                oneTimeBloc:
                                    BlocProvider.of<AnswerOneTimeBloc>(context),
                                content: explanation));
                      },
                      onClickVideo: (String videoUrl) {
                        Map<String,dynamic> eventValue = {
                          "Action_performed" :"Action_performed",
                          "test_name":state.data.testDisplayName,
                          "Av_solution_clicked":"Yes"
                        };

                        Utils.AFLogEvent("Test_Assessment", eventValue);
                        Utils.FALogEvent("Test_Assessment", eventValue);
                        Utils.FLlogEvent("Test_Assessment", eventValue);


                      },
                      showAnswer: state.showAnswer,
                      firstAttempts: state.firstAttemptQuestions,
                      currentIndex: state.currentIndex,
                      onTabItem: (int tabbedIndex) {
                        BlocProvider.of<KTAnswerBloc>(context).add(
                            KTAnswerUpdateIndexEvent(newIndex: tabbedIndex));
                      },
                    )
                  : Container());
        },
      ),
    );
  }
}

import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:mtcomman/helpers/app_common.dart';
import 'package:robomate/klt/features/answers/event/answer_one_time_bloc.dart';
import 'package:robomate/klt/features/answers/widgets/answer_body.dart';
import 'package:robomate/klt/features/answers/widgets/answer_top_bar.dart';
import 'package:robomate/klt/features/dynamic_answer/widgets/dynamic_answer_body.dart';
import 'package:webview_flutter/webview_flutter.dart';

import 'package:mtcomman/utils/utils.dart';
import '../../util/dynamic_prompt_dialog.dart';
import '../../util/prompt_dialog.dart';
import '../answers/bloc/answer_bloc.dart';
import '../chapters/bloc/chapters_test_bloc.dart';
import 'bloc/dynamic_answer_bloc.dart';
import 'bloc/dynamic_answer_state.dart';

class KTDynamicAnswersOutputScreen extends StatefulWidget {
  const KTDynamicAnswersOutputScreen({super.key});

  @override
  State<StatefulWidget> createState() => KTDynamicAnswersOutputScreenState();
}

class KTDynamicAnswersOutputScreenState extends State<KTDynamicAnswersOutputScreen> {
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
            _showAnswerDialog(shouldShow: state.shouldShow, content: state.content);
            break;
        }
      },
      child: BlocBuilder<KTDynamicAnswerBloc, KTDynamicAnswerState>(
        builder: (context, state) {
          return Scaffold(
              appBar: AnswerTopBar(
                testName: state.data.testDisplayName,
                subjectName: state.subjectDisplayName,
                spentTimeSecond:(state.currentIndex!= null  && state.showAnswer.isNotEmpty )?  (state.showAnswer[state.currentIndex].questionDuration??0 ):0,
                // todo : time spent in each question
                color: state.subjectColor,
                onBack: () {
                  BlocProvider.of<KTChaptersBloc>(context).add(
                    KTChaptersRefreshDataEvent(),
                  );
                  Navigator.of(context).pop();
                },
              ),
              body: state.showAnswer.isNotEmpty
                  ? DynamicAnswerBody(
                      onClickPdf: (String explanation) {
                        Map<String,dynamic> eventValue = {
                          "Action_performed" :"Action_performed",
                          "test_name":state.data.testDisplayName,
                          "Av_solution_clicked":"Yes"
                        };
                        Utils.AFLogEvent("Test_Assessment", eventValue);
                        Utils.FALogEvent("Test_Assessment", eventValue);
                        Utils.FLlogEvent("Test_Assessment", eventValue);

                        BlocProvider.of<KTDynamicAnswerBloc>(context).add(
                            KTDynamicAnswerClickPdfEvent(
                                oneTimeBloc:
                                    BlocProvider.of<AnswerOneTimeBloc>(context),
                                isTablet: context.deviceType==ScreenType.tablet,
                                content: explanation));
                      },
                      showAnswer: state.showAnswer,
                      firstAttempts: state.showAnswer,
                      currentIndex: state.currentIndex,
                         section: state.section,
                   sectionCurrentIndex: state.sectionCurrentIndex,
                      onTabItem: (int tabbedIndex) {
                        BlocProvider.of<KTDynamicAnswerBloc>(context).add(
                            KTDynamicAnswerUpdateIndexEvent(newIndex: tabbedIndex));
                      },
                onSectionTabItem: (int tabbedIndex) {
                  BlocProvider.of<KTDynamicAnswerBloc>(context).add(
                      KTDynamicAnswerSectionTabIndexEvent(index: tabbedIndex));
                }, isDrawerOpen: state.drawerIsOpen, onDrawerItem: (value ) {

                BlocProvider.of<KTDynamicAnswerBloc>(context).add(
                    KTDynamicAnswerDrawerOpenEvent(isOpen: value));

              },
                )
                  : Container());
        },
      ),
    );
  }
}

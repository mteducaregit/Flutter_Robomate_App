import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:robomate/klt/features/answers/event/answer_one_time_bloc.dart';
import 'package:robomate/klt/features/answers/widgets/answer_body.dart';
import 'package:robomate/klt/features/answers/widgets/answer_top_bar.dart';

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

  @override
  Widget build(BuildContext context) {
    return BlocListener<AnswerOneTimeBloc, AnswerOneTimeState>(
      listener: (context, state) {
        switch (state) {
          case AnswerOneTimeInitial():
            break;
          case AnswerOneTimeShowAnswerDialog():
            break;
        }
      },
      child: BlocBuilder<KTAnswerBloc, KTAnswerState>(
        builder: (context, state) {
          // String currentStartTime =
          //     state.questions[state.currentIndex].startTime ?? '';
          // String currentEndTime =
          //     state.questions[state.currentIndex].startTime ?? '';

          return Scaffold(
            appBar: AnswerTopBar(
              testName: state.data.testDisplayName,
              subjectName: state.subjectDisplayName,
              spentTimeSecond: 0, // todo
              color: state.subjectColor,
            ),
            body: state.lastAttemptQuestions.isNotEmpty?

            AnswerBody(
              onClickPdf: () {},
              onClickVideo: () {},
              enabledPdf: false,
              enabledVideo: false,
              lastAttempts: state.lastAttemptQuestions,
              firstAttempts: state.lastAttemptQuestions,
              currentIndex: state.currentIndex,
              onTabItem: (int tabbedIndex) {
                BlocProvider.of<KTAnswerBloc>(context)
                    .add(KTAnswerUpdateIndexEvent(newIndex: tabbedIndex));
              },
            ): Container()
          );
        },
      ),
    );
  }
}

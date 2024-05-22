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
          case AnswerOneTimeShowAnswer():
            break;
        }
      },
      child: BlocBuilder<KTAnswerBloc, KTAnswerState>(
        builder: (context, state) {
          return Scaffold(
            appBar: AnswerTopBar(
              testName: state.data.testDisplayName,
              subjectName: state.subjectDisplayName,
              duration: state.data.duration,
              color: state.subjectColor,
            ),
            body: AnswerBody(
              correctAnswer: '',
              firstAttempt: '',
              onClickPdf: () {},
              onClickVideo: () {},
              enabledPdf: false,
              enabledVideo: false,
            ),
          );
        },
      ),
    );
  }
}

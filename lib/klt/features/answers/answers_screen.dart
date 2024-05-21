import 'package:flutter/cupertino.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:robomate/klt/features/answers/event/answer_one_time_bloc.dart';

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
          return Container(
            alignment: Alignment.center,
            child: Text(state.subjectDisplayName),
          );
        },
      ),
    );
  }
}

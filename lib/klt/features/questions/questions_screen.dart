import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:robomate/helpers/app_common.dart';
import 'package:robomate/klt/features/questions/widgets/questions_body.dart';
import 'package:robomate/klt/features/questions/widgets/questions_top_bar.dart';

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
    BlocProvider.of<KTQuestionsBloc>(context).add(
      KTQuestionsGetSubjectEvent(),
    );
    super.initState();
  }

  void _navigate(
      {required String route, required Map<String, String>? arguments}) {
    Navigator.of(context).pushReplacementNamed(route, arguments: arguments);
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
                    duration:
                        state.data.duration == 0 ? 1 : state.data.duration,
                    onTimeUp: () {
                      BlocProvider.of<KTQuestionsBloc>(context).add(
                        KTQuestionsNavigateEvent(
                            oneTimeBloc:
                                BlocProvider.of<QuestionsOneTimeBloc>(context)),
                      );
                    },
                  ),
                  body: QuestionsBody(
                    onSkip: () {},
                    onNext: () {},
                    onEnd: () {},
                    questions: state.questions,
                    enabledSkip: state.enabledSkip,
                    enabledNext: state.enabledNext,
                    currentIndex: state.currentIndex,
                  )));
        },
      ),
    );
  }
}

import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:robomate/klt/features/questions/widgets/questions_top_bar.dart';

import 'bloc/questions_bloc.dart';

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

  @override
  Widget build(BuildContext context) {
    return BlocBuilder<KTQuestionsBloc, KTQuestionsState>(
      builder: (context, state) {
        return Scaffold(
          appBar: QuestionsTopBar(
            testName: state.data.testDisplayName,
            subjectName: state.subjectDisplayName,
            color: state.subjectColor,
            onHelpClick: () {},
          ),
          body: SizedBox(
            width: double.maxFinite,
            height: double.maxFinite,
            child: Center(
              child: Text(
                  state.data.testDisplayName),
            ),
          ),
        );
      },
    );
  }
}

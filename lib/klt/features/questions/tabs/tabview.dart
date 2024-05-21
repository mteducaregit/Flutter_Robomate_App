import 'package:flutter/cupertino.dart';
import 'package:robomate/klt/features/questions/model/question_tab_type.dart';
import 'package:robomate/klt/features/questions/tabs/questions_tab.dart';

import '../../../../models/question_model.dart';

class QuestionTabView extends StatelessWidget {
  final List<QuestionModel> questions;
  final int currentIndex;

  const QuestionTabView(
      {super.key, required this.questions, required this.currentIndex});

  @override
  Widget build(BuildContext context) {
    return ListView.builder(
      itemBuilder: (BuildContext context, int index) {
        return QuestionsTab(
            text: '${index + 1}',
            type: QuestionTabType.normal,
            onItemTab: () {});
      },
      scrollDirection: Axis.horizontal,
    );
  }
}

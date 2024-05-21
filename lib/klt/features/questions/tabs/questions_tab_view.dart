import 'package:flutter/material.dart';
import 'package:robomate/klt/features/questions/tabs/questions_input_section.dart';
import 'package:robomate/klt/features/questions/tabs/tabview.dart';

import '../../../../models/question_model.dart';
import '../../../../utils/extensions.dart';

class QuestionsTabAndPagerView extends StatelessWidget {
  final List<QuestionModel> questions;
  final int currentIndex;
  final Function(int) onTabItem;
  final Function(String, int) onSelectedAnswer;

  const QuestionsTabAndPagerView(
      {super.key,
      required this.questions,
      required this.currentIndex,
      required this.onTabItem,
      required this.onSelectedAnswer});

  @override
  Widget build(BuildContext context) {
    Color background = HexColor.fromHex("#ddf3ff");
    return Column(
      children: [
        QuestionTabView(
            questions: questions,
            currentIndex: currentIndex,
            color: background,
            onTabItem: onTabItem),
        Expanded(
            child: QuestionsInputSection(
          model: questions[currentIndex],
          onSelectedAnswer: (String answer) {
            onSelectedAnswer(answer, currentIndex);
          },
        ))
      ],
    );
  }
}

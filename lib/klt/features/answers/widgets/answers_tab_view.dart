import 'package:flutter/material.dart';
import 'package:robomate/klt/features/answers/widgets/answers_input_section.dart';
import 'package:robomate/klt/features/answers/widgets/tabview.dart';
import 'package:robomate/klt/features/questions/tabs/questions_input_section.dart';
import 'package:robomate/klt/features/questions/tabs/tabview.dart';

import '../../../../models/question_model.dart';
import '../../../../utils/extensions.dart';

class AnswersTabAndPagerView extends StatelessWidget {
  final List<QuestionModel> firstAttemptQuestion;
  final List<QuestionModel> answerQuestion;
  final int currentIndex;
  final Function(int) onTabItem;

  const AnswersTabAndPagerView(
      {super.key,
      required this.firstAttemptQuestion,
      required this.answerQuestion,
      required this.currentIndex,
      required this.onTabItem});

  @override
  Widget build(BuildContext context) {
    Color background = HexColor.fromHex("#ddf3ff");
    return Column(
      children: [
        // tab indicator
        AnswerTabView(
            questions: answerQuestion,
            currentIndex: currentIndex,
            color: background,
            onTabItem: onTabItem),
        Expanded(
            child: AnswersInputSection(
          model: answerQuestion[currentIndex]
        ))
      ],
    );
  }
}

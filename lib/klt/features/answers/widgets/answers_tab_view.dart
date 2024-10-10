import 'package:flutter/material.dart';
import 'package:robomate/klt/features/answers/widgets/testType/answers_boolean_input_section.dart';
import 'package:robomate/klt/features/answers/widgets/testType/answers_fib_input_section.dart';
import 'package:robomate/klt/features/answers/widgets/testType/answers_order_input_section.dart';
import 'package:robomate/klt/features/answers/widgets/testType/answers_single_input_section.dart';
import 'package:robomate/klt/features/answers/widgets/tabview.dart';
import 'package:robomate/klt/features/questions/tabs/testType/questions_single_input_section.dart';
import 'package:robomate/klt/features/questions/tabs/tabview.dart';

import '../../../../models/question_model.dart';
import '../../../../utils/extensions.dart';
import '../../../core/types/question_type.dart';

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
    QuestionType type = QuestionType.fromValue(answerQuestion[currentIndex].questionType ?? '');
    return Column(
      children: [
        // tab indicator
        AnswerTabView(
            questions: answerQuestion,
            currentIndex: currentIndex,
            color: background,
            onTabItem: onTabItem),
        Expanded(
            child: _buildAnswerSection(type))
      ],
    );
  }

  Widget _buildAnswerSection(QuestionType type)
  {
    switch (type) {
      case QuestionType.singleChoice:
        return   AnswersSingleInputSection(
            model: answerQuestion[currentIndex]
        );

      case QuestionType.multipleChoice:
        return AnswersSingleInputSection(
            model: answerQuestion[currentIndex]
        );
      case QuestionType.matchColumn:
        return AnswersSingleInputSection(
            model: answerQuestion[currentIndex]
        );
      case QuestionType.booleanChoice:
        return AnswersBooleanInputSection(
            model: answerQuestion[currentIndex]
        );
      case QuestionType.fib:
        return AnswersFIBInputSection(
            model: answerQuestion[currentIndex]
        );
      case QuestionType.order:
        return AnswersOrderInputSection(
            model: answerQuestion[currentIndex]
        );
    }
  }
}

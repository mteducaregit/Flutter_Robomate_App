import 'package:flutter/material.dart';
import 'package:robomate/klt/features/questions/tabs/testType/questions_boolean_input_section.dart';
import 'package:robomate/klt/features/questions/tabs/testType/questions_fib_input_section.dart';
import 'package:robomate/klt/features/questions/tabs/testType/questions_match_column_input_section.dart';
import 'package:robomate/klt/features/questions/tabs/testType/questions_multiple_input_section.dart';
import 'package:robomate/klt/features/questions/tabs/testType/questions_order_input_section.dart';
import 'package:robomate/klt/features/questions/tabs/testType/questions_single_input_section.dart';
import 'package:robomate/klt/features/questions/tabs/tabview.dart';

import '../../../../models/question_model.dart';
import '../../../../utils/extensions.dart';
import '../../../core/types/question_type.dart';

class QuestionsTabAndPagerView extends StatelessWidget {
  final List<QuestionModel> questions;
  final int currentIndex;
  final Function(int) onTabItem;
  final Function(String, int) onSelectedAnswer;
  final Function(int) onSelectedAnswerDialog;

   QuestionsTabAndPagerView(
      {super.key,
      required this.questions,
      required this.currentIndex,
      required this.onTabItem,
      required this.onSelectedAnswer,
        required this.onSelectedAnswerDialog
      });

  @override
  Widget build(BuildContext context) {
    QuestionType type = QuestionType.fromValue(questions[currentIndex].questionType ?? '');
    Color background = HexColor.fromHex("#ddf3ff");
    return Column(
      children: [
        QuestionTabView(
            questions: questions,
            currentIndex: currentIndex,
            color: background,
            onTabItem: onTabItem),
        Expanded(child:_buildQuestion(type))
      ],
    );
  }

   Widget _buildQuestion(QuestionType type)
   {
             switch (type) {
      case QuestionType.singleChoice:
        return QuestionsMultipleInputSection(
          model: questions[currentIndex],
          onSelectedAnswer: (String answer) {
            onSelectedAnswer(answer, currentIndex);
          },
        ) ;

      case QuestionType.multipleChoice:
        return QuestionsMultipleInputSection(
          model: questions[currentIndex],
          onSelectedAnswer: (String answer) {
            onSelectedAnswer(answer, currentIndex);
          },
        ) ;
      case QuestionType.matchColumn:
        return QuestionsMatchColumnInputSection(
            model: questions[currentIndex],
            onSelectedAnswer: (String answer) {
              onSelectedAnswer(answer, currentIndex);
            }, onSelectedAnswerDialog:(){onSelectedAnswerDialog(currentIndex);} ,
            indexValue:currentIndex
        ) ;
      case QuestionType.booleanChoice:
        return QuestionsBooleanInputSection(
          model: questions[currentIndex],
          onSelectedAnswer: (String answer) {
            onSelectedAnswer(answer, currentIndex);
          },
        ) ;
      case QuestionType.fib:
        return QuestionsFIBInputSection(
          model: questions[currentIndex],
          onSelectedAnswer: (String answer) {
            onSelectedAnswer(answer, currentIndex);
          }, onSelectedAnswerDialog:(){onSelectedAnswerDialog(currentIndex);} ,
          indexValue:currentIndex
        ) ;
      case QuestionType.order:
        return QuestionsOrderInputSection(
            model: questions[currentIndex],
          onSelectedAnswerDialog:(){onSelectedAnswerDialog(currentIndex);} ,
            indexValue:currentIndex
        ) ;
      }
   }
}

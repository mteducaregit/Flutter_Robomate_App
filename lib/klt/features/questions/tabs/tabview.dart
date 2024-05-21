import 'package:flutter/cupertino.dart';
import 'package:robomate/klt/features/questions/model/question_tab_type.dart';
import 'package:robomate/klt/features/questions/tabs/questions_tab.dart';

import '../../../../models/question_model.dart';

class QuestionTabView extends StatelessWidget {
  final List<QuestionModel> questions;
  final int currentIndex;
  final Color color;
  final Function(int) onTabItem;

  const QuestionTabView(
      {super.key,
      required this.questions,
      required this.currentIndex,
      required this.color,
      required this.onTabItem});

  @override
  Widget build(BuildContext context) {
    return Container(
      height: 60,
      color: color,
      padding: const EdgeInsets.symmetric(horizontal: 16.0),
      child: ListView.builder(
        itemBuilder: (BuildContext context, int index) {
          QuestionModel currentModel = questions[index];
          bool isSkipped = currentModel.isSkip ?? false;
          bool isAnswered =
              currentModel.userSelectedOption?.isNotEmpty ?? false;
          bool isSelected = currentIndex == index;

          QuestionTabType currentType = check(
              isSelected: isSelected,
              isSkipped: isSkipped,
              isAnswered: isAnswered);
          return QuestionsTab(
              text: '${index + 1}',
              type: currentType,
              onItemTab: () {
                onTabItem(index);
              });
        },
        scrollDirection: Axis.horizontal,
        itemCount: questions.length,
      ),
    );
  }
}

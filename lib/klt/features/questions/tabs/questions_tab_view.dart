import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:robomate/klt/features/questions/tabs/questions_input_section.dart';
import 'package:robomate/klt/features/questions/tabs/tabview.dart';

import '../../../../models/question_model.dart';
import '../../../../utils/extensions.dart';

class QuestionsTabAndPagerView extends StatelessWidget {
  final  List<QuestionModel> questions;
  final int currentIndex;

  const QuestionsTabAndPagerView({super.key, required this.questions, required this.currentIndex});

  @override
  Widget build(BuildContext context) {
    Color background = HexColor.fromHex("#ddf3ff");
    return Column(
      children: [
        QuestionTabView(questions: questions, currentIndex: currentIndex),
        Expanded(
          child: DefaultTabController(
              initialIndex: currentIndex,
              length: questions.length,
              child: _tabView(questions: questions)),
        ),
      ],
    );
  }

  Widget _tabView({
    required List<QuestionModel> questions,
  }) {
    List<Widget> tabs =
        questions.map((e) => QuestionsInputSection(model: e)).toList();
    return TabBarView(
      physics: const NeverScrollableScrollPhysics(),
      children: tabs,
    );
  }
}

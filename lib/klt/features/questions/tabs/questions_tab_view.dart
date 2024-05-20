import 'package:flutter/material.dart';
import 'package:robomate/klt/features/questions/tabs/questions_pager_item_view.dart';

import '../../../../utils/extensions.dart';

class QuestionsTabAndPagerView extends StatelessWidget {
  // final  List<QuestionModel> questions;
  final List<String> dummy;

  const QuestionsTabAndPagerView({super.key, required this.dummy});

  @override
  Widget build(BuildContext context) {
    Color background = HexColor.fromHex("#ddf3ff");
    return DefaultTabController(
        initialIndex: 0,
        length: dummy.length,
        child: _tabView(questions: dummy));
  }

  Widget _tabView({
    // required List<QuestionModel> questions,
    required List<String> questions,
  }) {
    List<Widget> tabs =
        questions.map((e) => QuestionsPagerItemView(name: e)).toList();
    return TabBarView(
      physics: const NeverScrollableScrollPhysics(),
      children: tabs,
    );
  }
}

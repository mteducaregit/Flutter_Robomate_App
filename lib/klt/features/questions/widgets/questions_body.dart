import 'package:flutter/cupertino.dart';
import 'package:robomate/helpers/app_common.dart';
import 'package:robomate/klt/features/questions/tabs/questions_tab_view.dart';
import 'package:robomate/klt/features/questions/widgets/questions_bottom.dart';

import '../../../../models/question_model.dart';

class QuestionsBody extends StatelessWidget {
  final List<QuestionModel> questions;
  final VoidCallback onSkip, onNext, onEnd;
  final bool enabledSkip, enabledNext;
  final int currentIndex;
  final Function(int) onTabItem;
  final Function(String,int) onSelectedAnswer;

  const QuestionsBody({
    super.key,
    required this.onSkip,
    required this.onNext,
    required this.onEnd,
    required this.questions,
    required this.enabledSkip,
    required this.enabledNext,
    required this.currentIndex,
    required this.onTabItem,
    required this.onSelectedAnswer,
  });

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        Expanded(
            child: QuestionsTabAndPagerView(
          questions: questions,
          currentIndex: currentIndex,
          onTabItem: onTabItem,
          onSelectedAnswer: onSelectedAnswer,
        )),
        QuestionsBottomSection(
          onSkip: onSkip,
          onNext: onNext,
          onEnd: onEnd,
          enabledSkip: enabledSkip,
          enabledNext: enabledNext,
        )
      ],
    );
  }
}

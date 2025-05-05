import 'package:flutter/cupertino.dart';
import 'package:robomate/helpers/app_common.dart';
import 'package:robomate/klt/features/questions/tabs/questions_tab_view.dart';
import 'package:robomate/klt/features/questions/widgets/questions_bottom.dart';

import 'package:mtcomman/models/question_model.dart';

class QuestionsHasDataScreen extends StatelessWidget {
  final List<QuestionModel> questions;
  final VoidCallback onEnd;
  final int currentIndex;
  final Function(int) onTabItem;
  final Function(int) onSkip;
  final Function(int) onNext;
  final Function(String, int) onSelectedAnswer;
  final Function(String,int) onSelectedAnswerDialog;
  final bool? isRefresh;
  const QuestionsHasDataScreen({
    super.key,
    required this.isRefresh,
    required this.onSkip,
    required this.onNext,
    required this.onEnd,
    required this.questions,
    required this.currentIndex,
    required this.onTabItem,
    required this.onSelectedAnswer,
    required this.onSelectedAnswerDialog
  });

  @override
  Widget build(BuildContext context) {
    // last item - NEXT, SKIP = disable
    // first item - NEXT : if(hasSelected) true else false

    bool hasAnswered = questions[currentIndex].userSelectedOption?.isNotEmpty ?? false;
    bool hasSkipped = questions[currentIndex].isSkip ?? false;
    bool hasDone = hasSkipped || hasAnswered;
    bool canNext = currentIndex == questions.length - 1 ? false : hasDone;
    bool canSkip = currentIndex != questions.length - 1;

    return Column(
      children: [
        Expanded(
            child: QuestionsTabAndPagerView(
              isRefresh:isRefresh ,
          questions: questions,
          currentIndex: currentIndex,
          onTabItem: onTabItem,
          onSelectedAnswer: onSelectedAnswer,
                onSelectedAnswerDialog:onSelectedAnswerDialog
        )),
        QuestionsBottomSection(
          onSkip: () {
            onSkip(currentIndex);
          },
          onNext: () {
            onNext(currentIndex);
          },
          onEnd: onEnd,
          enabledSkip: canSkip,
          enabledNext: canNext,
        )
      ],
    );
  }
}

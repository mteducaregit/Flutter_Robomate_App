import 'package:flutter/cupertino.dart';
import 'package:mtcomman/helpers/app_common.dart';
import 'package:robomate/klt/features/questions/dynamic_widget/questions_bottom.dart';
import 'package:robomate/klt/features/questions/tabs/questions_tab_view.dart';

import 'package:mtcomman/models/question_model.dart';

class DynamicQuestionsHasDataScreen extends StatelessWidget {
  final List<QuestionModel> questions;
  final VoidCallback onEnd;
  final int currentIndex;
  final Function(int) onTabItem;
  final Function(int) onSkip;
  final Function(int) onNext;
  final Function(int) onMark;

  final Function(String, int) onSelectedAnswer;
  final Function(String,int) onSelectedAnswerDialog;
  final bool? isRefresh;
  const DynamicQuestionsHasDataScreen({
    super.key,
    required this.isRefresh,
    required this.onSkip,
    required this.onNext,
    required this.onEnd,
    required this.onMark,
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

    bool isMarkReview = questions[currentIndex].isMarkForReview==true?true:false;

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
        DynamicQuestionsBottomSection(
          onSkip: () {
            onSkip(currentIndex);
          },
          onNext: () {
            onNext(currentIndex);
          },
          onEnd: onEnd,
          enabledSkip: canSkip,
          enabledNext: canNext, onMark:(){
          onMark(currentIndex);
        }, isMarkReview: isMarkReview,
        )
      ],
    );
  }
}

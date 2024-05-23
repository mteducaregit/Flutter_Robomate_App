import 'package:flutter/cupertino.dart';

import '../../../../models/question_model.dart';
import 'answer_bottom.dart';
import 'answers_tab_view.dart';

class AnswerBody extends StatelessWidget {
  final VoidCallback onClickPdf, onClickVideo;
  final bool enabledPdf, enabledVideo;
  final List<QuestionModel> questions;
  final int currentIndex;
  final Function(int) onTabItem;

  const AnswerBody({
    super.key,
    required this.onClickPdf,
    required this.onClickVideo,
    required this.enabledPdf,
    required this.enabledVideo,
    required this.questions,
    required this.currentIndex,
    required this.onTabItem,
  });

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        Expanded(
            child: AnswersTabAndPagerView(
          questions: questions,
          currentIndex: currentIndex,
          onTabItem: onTabItem,
        )),
        AnswerBottomSection(
          correctAnswer: questions[currentIndex].answerText ?? "",
          firstAttempt: questions[currentIndex].attemptedAns ?? "",
          onClickPdf: onClickPdf,
          onClickVideo: onClickVideo,
          enabledPdf: enabledPdf,
          enabledVideo: enabledVideo,
        )
      ],
    );
  }
}

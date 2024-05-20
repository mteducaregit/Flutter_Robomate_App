import 'package:flutter/cupertino.dart';
import 'package:robomate/helpers/app_common.dart';
import 'package:robomate/klt/features/questions/widgets/questions_bottom.dart';

import '../../../../models/question_model.dart';

class QuestionsBody extends StatelessWidget {
  final List<QuestionModel> questions;
  final VoidCallback onSkip, onNext, onEnd;
  final bool enabledSkip,enabledNext;

  const QuestionsBody({
    super.key,
    required this.onSkip,
    required this.onNext,
    required this.onEnd,
    required this.questions,
    required this.enabledSkip,
    required this.enabledNext,
  });

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        // const Expanded(child: QuestionsTabAndPagerView(dummy: ["A", 'B', 'C', 'D'])),
        Expanded(child: Text('${questions.length}')),
        QuestionsBottomSection(
            onSkip: onSkip, onNext: onNext, onEnd: onEnd, enabledSkip: enabledSkip, enabledNext: enabledNext,)
      ],
    );
  }
}

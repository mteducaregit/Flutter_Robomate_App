import 'package:flutter/cupertino.dart';
import 'package:robomate/helpers/app_common.dart';
import 'package:robomate/klt/features/questions/custom/custom_body.dart';
import 'package:robomate/klt/features/questions/custom/custom_view_pager.dart';
import 'package:robomate/klt/features/questions/widgets/questions_bottom.dart';

import '../tabs/questions_tab_view.dart';

class QuestionsBody extends StatelessWidget {
  final VoidCallback onSkip, onNext, onEnd;
  final bool enabled;

  const QuestionsBody({
    super.key,
    required this.onSkip,
    required this.onNext,
    required this.onEnd,
    required this.enabled,
  });

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        // const Expanded(child: QuestionsTabAndPagerView(dummy: ["A", 'B', 'C', 'D'])),
        const Expanded(child: CustomBody()),
        QuestionsBottomSection(
            onSkip: onSkip, onNext: onNext, onEnd: onEnd, enabled: enabled)
      ],
    );
  }
}

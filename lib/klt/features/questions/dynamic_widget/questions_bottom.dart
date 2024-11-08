import 'package:flutter/material.dart';

import '../../../../theme/themes.dart';

class DynamicQuestionsBottomSection extends StatelessWidget {
  final VoidCallback onSkip, onNext, onEnd,onMark;
  final bool enabledSkip, enabledNext, isMarkReview;

  const DynamicQuestionsBottomSection({
    super.key,
    required this.onSkip,
    required this.onNext,
    required this.onEnd,
    required this.onMark,
    required this.enabledSkip,
    required this.enabledNext,
    required this.isMarkReview,

  });

  @override
  Widget build(BuildContext context) {
    final Color color = Colors.green;
    return Padding(
      padding: const EdgeInsets.all(16.0),
      child: _top(color: color),
    );
  }

  Widget _top({required Color color}) {
    return Row(children: [
      Expanded(
        child: OutlinedButton(
          onPressed:  onMark ,
          style: OutlinedButton.styleFrom(
            backgroundColor:isMarkReview? Colors.orange : Colors.transparent,
            foregroundColor:isMarkReview?Colors.white : color,
            disabledForegroundColor: color.withOpacity(0.5),
            shape: const RoundedRectangleBorder(),
          ),
          child: Text(
            isMarkReview ?'Mark for Review':'Unmark Review',
            style: const PoppinsTextStyle.light().size12(),
          ),
        ),
      )
     ,
      const SizedBox(
        width: 16,
      ),
      Expanded(
        child: OutlinedButton(
          onPressed: enabledSkip ? onSkip : null,
          style: OutlinedButton.styleFrom(
            backgroundColor: Colors.transparent,
            foregroundColor: color,
            disabledForegroundColor: color.withOpacity(0.5),
            shape: const RoundedRectangleBorder(),
          ),
          child: Text(
            'Skip/Clear',
            style: const PoppinsTextStyle.light().size12(),
          ),
        ),
      ),
      const SizedBox(
        width: 16,
      ),
      _end(color)
    ]);
  }

  Widget _end(Color color) {
    return Expanded(
      child: ElevatedButton(
            style: ElevatedButton.styleFrom(
                backgroundColor: color,
                disabledBackgroundColor: color.withOpacity(0.5),
                shape: const RoundedRectangleBorder()),
            onPressed: onEnd,
            child: Text('End Test',
                style: const PoppinsTextStyle.light().size14().colorWhite())
      ),
    );
  }
}

import 'package:flutter/material.dart';

import '../../../../theme/themes.dart';

class QuestionsBottomSection extends StatelessWidget {
  final VoidCallback onSkip, onNext, onEnd;
  final bool enabledSkip, enabledNext;

  const QuestionsBottomSection({
    super.key,
    required this.onSkip,
    required this.onNext,
    required this.onEnd,
    required this.enabledSkip,
    required this.enabledNext,
  });

  @override
  Widget build(BuildContext context) {
    final Color color = Colors.green;
    return Padding(
      padding: const EdgeInsets.all(16.0),
      child: Column(
        children: [_top(color: color), _end()],
      ),
    );
  }

  Widget _top({required Color color}) {
    return Row(children: [
      Expanded(
          child: OutlinedButton(
        style: ButtonStyle(
            shape: MaterialStateProperty.all<RoundedRectangleBorder>(
                const RoundedRectangleBorder(
          borderRadius: BorderRadius.zero,
        ))),
        onPressed: enabledSkip ? onSkip : null,
        child: Text(
          'Skip',
          style: const PoppinsTextStyle.light().size14().copyWith(color: color),
        ),
      )),
      const SizedBox(
        width: 16,
      ),
      Expanded(
        child: ElevatedButton(
            style: ButtonStyle(
                backgroundColor: MaterialStateProperty.resolveWith((states) {
                  if (states.contains(MaterialState.pressed)) {
                    return color.withOpacity(0.5);
                  }
                  return color;
                }),
                shape: MaterialStateProperty.all<RoundedRectangleBorder>(
                    const RoundedRectangleBorder(
                  borderRadius: BorderRadius.zero,
                ))),
            onPressed: enabledNext ? onNext : null,
            child: Text('Next',
                style: const PoppinsTextStyle.light().size14().colorWhite())),
      ),
    ]);
  }

  Widget _end() {
    final Color color = Colors.grey;
    return SizedBox(
      width: double.maxFinite,
      child: ElevatedButton(
          style: ButtonStyle(
              backgroundColor: MaterialStateProperty.resolveWith((states) {
                if (states.contains(MaterialState.pressed)) {
                  return color.withOpacity(0.5);
                }
                return color;
              }),
              shape: MaterialStateProperty.all<RoundedRectangleBorder>(
                  const RoundedRectangleBorder(
                borderRadius: BorderRadius.zero,
              ))),
          onPressed: onEnd,
          child: Text('END TEST',
              style: const PoppinsTextStyle.light().size14().colorWhite())),
    );
  }
}

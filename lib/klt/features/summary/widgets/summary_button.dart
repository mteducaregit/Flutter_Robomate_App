import 'package:flutter/material.dart';

import 'package:mtcomman/theme/themes.dart';

class SummaryButtonSection extends StatelessWidget {
  final VoidCallback onCancel, onView;
  final Color color;
  final bool enabled;

  const SummaryButtonSection({
    super.key,
    required this.onCancel,
    required this.onView,
    required this.color,
    required this.enabled,
  });

  @override
  Widget build(BuildContext context) {
    return Padding(
        padding: const EdgeInsets.all(24.0),
        child: Row(children: [
          Expanded(
              child: TextButton(
            style: ButtonStyle(
                shape: MaterialStateProperty.all<RoundedRectangleBorder>(
                    const RoundedRectangleBorder(
              borderRadius: BorderRadius.zero,
            ))),
            onPressed: onCancel,
            child: Text(
              'Close',
              style: const PoppinsTextStyle.light()
                  .size14()
                  .copyWith(color: color),
            ),
          )),
          const SizedBox(
            width: 4,
          ),
          Expanded(
            child: ElevatedButton(
                style: ElevatedButton.styleFrom(
                  shape: const RoundedRectangleBorder(),
                  backgroundColor: color,
                  foregroundColor: Colors.white,
                  disabledBackgroundColor: color.withOpacity(0.5),
                ),
                onPressed: enabled ? onView : null,
                child: Text('View Solution',
                    style: const PoppinsTextStyle.regular().size14())),
          ),
        ]));
  }
}

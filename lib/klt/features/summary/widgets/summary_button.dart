import 'package:flutter/material.dart';

import '../../../../theme/themes.dart';

class SummaryButtonSection extends StatelessWidget {
  final VoidCallback onCancel, onView;
  final Color color;

  const SummaryButtonSection({
    super.key,
    required this.onCancel,
    required this.onView,
    required this.color,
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
                style: ButtonStyle(
                    backgroundColor:
                        MaterialStateProperty.resolveWith((states) {
                      if (states.contains(MaterialState.pressed)) {
                        return color.withOpacity(0.5);
                      }
                      return color;
                    }),
                    shape: MaterialStateProperty.all<RoundedRectangleBorder>(
                        const RoundedRectangleBorder(
                      borderRadius: BorderRadius.zero,
                    ))),
                onPressed: onView,
                child: Text('View Solution',
                    style: const PoppinsTextStyle.regular()
                        .size14()
                        .colorWhite())),
          ),
        ])
    );
  }
}

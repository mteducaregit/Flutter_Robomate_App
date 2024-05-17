import 'package:flutter/material.dart';

import '../../../../theme/themes.dart';

class SummaryButtonSection extends StatelessWidget {
  final VoidCallback onCancel, onView;

  const SummaryButtonSection(
      {super.key, required this.onCancel, required this.onView});

  @override
  Widget build(BuildContext context) {
    return Padding(
        padding: const EdgeInsets.all(24.0),
        child: Row(children: [
          Expanded(
              child: TextButton(
            onPressed: onCancel,
            child: const Text('Close'),
          )),
          Expanded(
            child: ElevatedButton(
                style: ButtonStyle(
                    backgroundColor:
                        MaterialStateProperty.resolveWith((states) {
                      if (states.contains(MaterialState.pressed)) {
                        return Colors.greenAccent;
                      }
                      return Colors.green;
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
        ]));
  }
}

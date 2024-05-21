import 'package:flutter/material.dart';

import '../../../../theme/themes.dart';

class QuestionItemRow extends StatelessWidget {
  final String question;
  final bool isChecked;
  final Function(bool) onCheckedChanged;

  const QuestionItemRow(
      {super.key,
      required this.isChecked,
      required this.onCheckedChanged,
      required this.question});

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(left: 24.0, right: 24.0),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.start,
        crossAxisAlignment: CrossAxisAlignment.center,
        children: [
          Checkbox(
            value: isChecked, // Your boolean value for checked state
            shape: const CircleBorder(),
            onChanged: (bool? value) {
              onCheckedChanged(value ?? false);
            },
            checkColor: Colors.white,
            activeColor: Colors.green,
          ),
          RichText(
            text: TextSpan(
              children: [
                TextSpan(
                    text: question,
                    style:
                        const PoppinsTextStyle.regular().size14().colorBlack()),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

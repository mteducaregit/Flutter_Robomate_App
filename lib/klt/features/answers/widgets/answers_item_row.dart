import 'package:flutter/material.dart';

import '../../../../theme/themes.dart';

class AnswersItemRow extends StatelessWidget {
  final String question;
  final bool isCorrected;
  final bool hasAnswered;

  const AnswersItemRow(
      {super.key,
      required this.isCorrected,
      required this.hasAnswered,
      required this.question});

  @override
  Widget build(BuildContext context) {
    Color checkedColor = isCorrected
        ? Colors.green
        : hasAnswered
            ? Colors.teal
            : Colors.transparent;
    bool shouldChecked = isCorrected ? hasAnswered : false;

    return Padding(
      padding: const EdgeInsets.only(left: 24.0, right: 24.0),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.start,
        crossAxisAlignment: CrossAxisAlignment.center,
        children: [
          if(hasAnswered)
            Container(
            color: Colors.yellow,
            child: Text(
              'You',
              style: const PoppinsTextStyle.regular().size14().colorWhite(),
            ),
          ),
          Checkbox(
            value: shouldChecked,
            // Your boolean value for checked state
            shape: const CircleBorder(),
            onChanged: (bool? value) {},
            checkColor: Colors.white,
            activeColor: checkedColor,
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

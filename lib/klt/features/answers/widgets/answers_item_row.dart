import 'package:flutter/material.dart';
import 'package:flutter_widget_from_html/flutter_widget_from_html.dart';

import '../../../../theme/themes.dart';

class AnswersItemRow extends StatelessWidget {
  final String question;
  final String title;
  final bool isUserSelected, isCorrectedAnswer;

  const AnswersItemRow(
      {super.key,
      required this.isUserSelected,
      required this.isCorrectedAnswer,
      required this.title,
      required this.question});

  @override
  Widget build(BuildContext context) {
    Color color = Colors.transparent;
    if (isCorrectedAnswer) {
      color = Colors.green;
    } else if (isUserSelected) {
      color = Colors.teal;
    }

    return Padding(
      padding: const EdgeInsets.only(left: 24.0, right: 24.0),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.start,
        crossAxisAlignment: CrossAxisAlignment.center,
        children: [
          if (isUserSelected)
            Container(
              color: Colors.yellow,
              child: Text(
                'You',
                style: const PoppinsTextStyle.regular().size14().colorWhite(),
              ),
            ),
          Text(title),
          Checkbox(
            value: isCorrectedAnswer || isUserSelected,
            // Your boolean value for checked state
            shape: const CircleBorder(),
            onChanged: null,
            checkColor: Colors.white,
            activeColor: color,
          ),
          Expanded(
            child: HtmlWidget(
              question,
              textStyle: const PoppinsTextStyle.medium().size14().colorBlack(),
            ),
          ),
        ],
      ),
    );
  }
}

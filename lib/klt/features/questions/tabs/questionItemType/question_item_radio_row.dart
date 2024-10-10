import 'package:flutter/material.dart';
import 'package:flutter_widget_from_html/flutter_widget_from_html.dart';

import '../../../../../theme/themes.dart';

class QuestionItemRadioRow extends StatelessWidget {
  final String question;
  final bool isChecked;
  final Function(bool) onCheckedChanged;
  final String title;

  const QuestionItemRadioRow(
      {super.key,
      required this.isChecked,
      required this.title,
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
          Text(title),
          Checkbox(
            value: isChecked,
            // Your boolean value for checked state
            shape: const CircleBorder(),
            onChanged: (bool? value) {
              onCheckedChanged(value ?? false);
            },
            checkColor: Colors.white,
            activeColor: Colors.green,
          ),
          Expanded(
            child: HtmlWidget(
              question,
              textStyle: const PoppinsTextStyle.regular().size14().colorBlack(),
            ),
          ),
        ],
      ),
    );
  }
}

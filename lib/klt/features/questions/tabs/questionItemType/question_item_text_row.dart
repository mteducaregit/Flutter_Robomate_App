import 'package:flutter/material.dart';
import 'package:flutter_widget_from_html/flutter_widget_from_html.dart';

import 'package:mtcomman/theme/themes.dart';

class QuestionItemTextRow extends StatelessWidget {
  final String question;
  final Text title;

  const QuestionItemTextRow(
      {super.key,
      required this.title,
      required this.question});

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(left: 24.0, right: 24.0),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.start,
        crossAxisAlignment: CrossAxisAlignment.center,
        children: [
          title ,
          const SizedBox(width: 20),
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

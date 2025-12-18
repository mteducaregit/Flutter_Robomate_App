import 'package:flutter/material.dart';
import 'package:flutter_widget_from_html/flutter_widget_from_html.dart';

import 'package:mtcomman/theme/themes.dart';

class KTPromptDialog extends StatelessWidget {
  final String title;
  final String btnText;
  final VoidCallback onClick;

  const KTPromptDialog(
      {super.key,
      required this.title,
      required this.onClick,
      required this.btnText});

  @override
  Widget build(BuildContext context) {
    return AlertDialog(
        title: HtmlWidget(
          title,
          textStyle: const PoppinsTextStyle.medium().size14().colorBlack(),
        ),
        content: TextButton(
            onPressed: onClick,
            child: Text(btnText,
                style: const PoppinsTextStyle.medium().size16().copyWith(
                      color: Colors.black,
                    ))));
  }
}

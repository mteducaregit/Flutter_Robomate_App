import 'package:flutter/material.dart';

import '../../theme/themes.dart';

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
        title: Text(title,
            style: const PoppinsTextStyle.medium().size14().copyWith(
                  color: Colors.black,
                )),
        content: TextButton(
            onPressed: onClick,
            child: Text(btnText,
                style: const PoppinsTextStyle.medium().size16().copyWith(
                      color: Colors.black,
                    ))));
  }
}

import 'package:flutter/material.dart';

import '../../../../theme/themes.dart';
import '../../../../theme/themes.dart';
import '../../../../theme/themes.dart';
import '../../../../utils/extensions.dart';

class WelcomeButtonSection extends StatelessWidget {
  final VoidCallback onCancel;
  final VoidCallback onStart;
  final String color;

  const WelcomeButtonSection(
      {super.key,
      required this.onCancel,
      required this.onStart,
      required this.color});

  @override
  Widget build(BuildContext context) {
    Color background = color.isNotEmpty
        ? HexColor.fromHex(color)
        : HexColor.fromHex("#FCA808");
    Color textColor = color.isNotEmpty ? Colors.white : Colors.black;
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceEvenly,
      children: [
        OutlinedButton(
            onPressed: onCancel,
            child: Text(
              "Cancel",
              style: const PoppinsTextStyle.medium()
                  .size14()
                  .copyWith(color: background),
            )),
        ElevatedButton(
          onPressed: onStart,
          style: ElevatedButton.styleFrom(
              shape: const StadiumBorder(), backgroundColor: background),
          child: Text("START TEST",
              style: const TextStyle(fontFamily: "OpenSans")
                  .size14()
                  .copyWith(color: textColor)),
        )
      ],
    );
  }
}

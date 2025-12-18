import 'package:flutter/material.dart';

import 'package:mtcomman/theme/themes.dart';
import 'package:mtcomman/utils/extensions.dart';

class WelcomeHeader extends StatelessWidget {
  final String name;
  final String color;

  const WelcomeHeader({super.key, required this.name, required this.color});

  @override
  Widget build(BuildContext context) {
    Color textColor = color.isNotEmpty ? HexColor.fromHex(color) : Colors.black;
    return Container(
      padding: const EdgeInsets.all(16.0),
      color: HexColor.fromHex("#553DB67A"),
      width: MediaQuery.sizeOf(context).width,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            "Best of Luck!",
            style: const PoppinsTextStyle.bold().size18(),
          ),
          const SizedBox(
            height: 3,
          ),
          _info(name: name, textColor: textColor)
          // Text(
          //   "You are attempting "
          //   "${TextSpan(text: name, style: const TextStyle(fontWeight: FontWeight.bold))}\n"
          //       "Every test launch is considered as one attempt.\nFinish the assessment in given time.It is recommended to complete the test on the same device.",
          //   style: const PoppinsTextStyle.medium().size14(),
          // )
        ],
      ),
    );
  }

  Widget _info({required String name, required Color textColor}) {
    return RichText(
      text: TextSpan(
        children: [
          TextSpan(
              text: "You are attempting ",
              style: const TextStyle(
                fontFamily: "OpenSans",
              )
                  .size15()
                  .colorBlack()), //const PoppinsTextStyle.medium().size14().colorBlack()),
          TextSpan(
              text: name,
              style: const PoppinsTextStyle.bold()
                  .size14()
                  .copyWith(color: textColor)),
          TextSpan(
              text:
                  "\nEvery test launch is considered as one attempt.\nFinish the assessment in given time.It is recommended to complete the test on the same device.",
              style: const TextStyle(
                fontFamily: "OpenSans",
              )
                  .size15()
                  .colorBlack()) // const PoppinsTextStyle.medium().size14().colorBlack()),
        ],
      ),
    );
  }
}

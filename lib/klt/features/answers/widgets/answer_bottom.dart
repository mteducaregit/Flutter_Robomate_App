import 'package:flutter/material.dart';
import 'package:robomate/models/question_model.dart';

import '../../../../theme/themes.dart';
import '../../../../utils/extensions.dart';

class AnswerBottomSection extends StatelessWidget {
  final String correctAnswer, firstAttempt;
  final VoidCallback onClickPdf, onClickVideo;
  final bool enabledPdf, enabledVideo;

  const AnswerBottomSection(
      {super.key,
      required this.correctAnswer,
      required this.firstAttempt,
      required this.onClickPdf,
      required this.onClickVideo,
      required this.enabledPdf,
      required this.enabledVideo});

  @override
  Widget build(BuildContext context) {
    final Color offlineColor = HexColor.fromHex("#788f9b");
    return Column(
      mainAxisAlignment: MainAxisAlignment.start,
      crossAxisAlignment: CrossAxisAlignment.center,
      children: [
        _horizontalLine(),
        Row(
          mainAxisAlignment: MainAxisAlignment.start,
          children: [
            Expanded(
                child: Padding(
                  padding: const EdgeInsets.only(left: 16.0),
                  child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                  Text("Solution",
                      style:
                          const PoppinsTextStyle.medium().size16().colorBlack()),
                  Text(
                    "Correct Answer:$correctAnswer",
                    style: const PoppinsTextStyle.regular()
                        .size16()
                        .copyWith(color: offlineColor),
                  ),
                  Text(
                    "Your first attempt:$firstAttempt",
                    style: const PoppinsTextStyle.regular()
                        .size16()
                        .copyWith(color: offlineColor),
                  ),
                                ],
                              ),
                )),
            _buttonsSection()
          ],
        )
      ],
    );
  }

  Widget _horizontalLine() {
    return const Divider(
      color: Colors.green,
      thickness: 1,
    );
  }

  Widget _buttonsSection() {
    Color buttonColor = Colors.green;
    return Row(
      children: [
        _button(
            icon: "þ",
            color: buttonColor,
            onClick: onClickPdf,
            enabled: enabledPdf),
        _button(
            icon: "j",
            color: buttonColor,
            onClick: onClickVideo,
            enabled: enabledVideo),
      ],
    );
  }

  Widget _button(
      {required String icon,
      required Color color,
      required VoidCallback onClick,
      required bool enabled}) {
    return FilledButton(
      onPressed: onClick,
      style: FilledButton.styleFrom(
          shape: const CircleBorder(),
          backgroundColor: color,
          disabledBackgroundColor: color.withOpacity(0.5),
          foregroundColor: Colors.white),
      child:
          Text(icon, style: const TextStyle(fontFamily: 'Robo', fontSize: 25)),
    );
  }



}

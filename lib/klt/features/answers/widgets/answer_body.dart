import 'package:flutter/cupertino.dart';

import 'answer_bottom.dart';

class AnswerBody extends StatelessWidget {
  final String correctAnswer, firstAttempt;
  final VoidCallback onClickPdf, onClickVideo;
  final bool enabledPdf, enabledVideo;

  const AnswerBody(
      {super.key,
      required this.correctAnswer,
      required this.firstAttempt,
      required this.onClickPdf,
      required this.onClickVideo,
      required this.enabledPdf,
      required this.enabledVideo});

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        const Expanded(child: Text('Body')),
        AnswerBottomSection(
          correctAnswer: correctAnswer,
          firstAttempt: firstAttempt,
          onClickPdf: onClickPdf,
          onClickVideo: onClickVideo,
          enabledPdf: enabledPdf,
          enabledVideo: enabledVideo,
        )
      ],
    );
  }
}

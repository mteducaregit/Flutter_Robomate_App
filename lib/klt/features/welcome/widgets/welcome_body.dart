import 'package:flutter/cupertino.dart';
import 'package:mtcomman/helpers/app_helper.dart';
import 'package:robomate/klt/features/welcome/widgets/welcome_attempt_section.dart';
import 'package:robomate/klt/features/welcome/widgets/welcome_button_section.dart';
import 'package:robomate/klt/features/welcome/widgets/welcome_info_section.dart';
import 'package:robomate/klt/features/welcome/widgets/welcome_question_section.dart';

import 'package:mtcomman/theme/themes.dart';

class WelcomeBody extends StatelessWidget {
  final String category;
  final String noOfQuestion;
  final String duration;
  final String appName;
  final String color;
  final VoidCallback onCancel;
  final VoidCallback onStart;
  final String bestAttempt, firstAttempt, lastAttempt;

  const WelcomeBody(
      {super.key,
      required this.category,
      required this.noOfQuestion,
      required this.duration,
      required this.appName,
      required this.onCancel,
      required this.onStart,
      required this.color,
      required this.bestAttempt,
      required this.firstAttempt,
      required this.lastAttempt});

  @override
  Widget build(BuildContext context) {
    return Flexible(
      child: Padding(
        padding: const EdgeInsets.all(10.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            SizedBox(
              height: AppHelper.instance.isTablet(context) ? 0 : 12,
            ),
            Padding(
              padding: const EdgeInsets.only(left: 12, right: 12),
              child: RichText(
                text: TextSpan(
                  style: DefaultTextStyle.of(context).style,
                  children: [
                    TextSpan(
                        text: 'Type : ',
                        style: const TextStyle(
                          fontFamily: "OpenSans",
                        ).size18() //const PoppinsTextStyle.medium().size18(),
                        ),
                    TextSpan(
                      text: category,
                      style: const PoppinsTextStyle.bold().size18(),
                    ),
                  ],
                ),
              ),
            ),
            WelcomeQuestionSection(
                noOfQuestion: noOfQuestion, duration: duration),
            Padding(
              padding: const EdgeInsets.only(left: 12, right: 12),
              child: Text(
                "Attempts",
                style: const PoppinsTextStyle.bold().size18(),
              ),
            ),
            WelcomeAttemptSection(
                bestAttempt: bestAttempt,
                firstAttempt: firstAttempt,
                lastAttempt: lastAttempt),
            WelcomeInfoSection(appName: appName),
            SizedBox(
              height: AppHelper.instance.isTablet(context) ? 0 : 24,
            ),
            Flexible(
              child: WelcomeButtonSection(
                onCancel: onCancel,
                onStart: onStart,
                color: color,
              ),
            )
          ],
        ),
      ),
    );
  }
}

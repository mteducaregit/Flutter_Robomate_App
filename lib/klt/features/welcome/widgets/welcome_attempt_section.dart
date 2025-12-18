import 'package:flutter/material.dart';

import 'package:mtcomman/theme/themes.dart';

class WelcomeAttemptSection extends StatelessWidget {
  final String bestAttempt, firstAttempt, lastAttempt;

  const WelcomeAttemptSection(
      {super.key,
      required this.bestAttempt,
      required this.firstAttempt,
      required this.lastAttempt});

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceEvenly,
      children: [
        buildAttemptsContainerItems(title: "Best", value: bestAttempt),
        buildAttemptsContainerItems(title: "First", value: firstAttempt),
        buildAttemptsContainerItems(title: "Last", value: lastAttempt)
      ],
    );
  }

  Widget buildAttemptsContainerItems({required String title, String? value}) {
    return Container(
      margin: const EdgeInsets.all(15.0),
      padding: const EdgeInsets.all(20.0),
      decoration: BoxDecoration(
          border: Border.all(color: Colors.grey),
          borderRadius: BorderRadius.circular(15)),
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Text(title,
              style: const TextStyle(
                      fontFamily: "OpenSans", fontWeight: FontWeight.bold)
                  .size16()), // const PoppinsTextStyle.regular().size16()),
          Text(value ?? "N/A",
              style: const TextStyle(
                      fontFamily: "OpenSans", fontWeight: FontWeight.bold)
                  .size16()) //const PoppinsTextStyle.medium().size16())
        ],
      ),
    );
  }
}

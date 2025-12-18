import 'package:flutter/material.dart';

import 'package:mtcomman/theme/themes.dart';

class WelcomeInfoSection extends StatelessWidget {
  final String appName;
  const WelcomeInfoSection({super.key, required this.appName});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(20),
      child: RichText(
        text: TextSpan(
          style: DefaultTextStyle.of(context).style,
          children: [
            const TextSpan(
              text: 'ũ ',
              style: TextStyle(fontFamily: "Robo", color: Colors.blueAccent),
            ),
            TextSpan(
                text:
                    '*Before starting this test it is strongly recommended that you close all other apps running on this device except $appName app.',
                style: const TextStyle(
                        fontFamily: "OpenSans", fontWeight: FontWeight.bold)
                    .size13() //const PoppinsTextStyle.medium().size14(),
                ),
          ],
        ),
      ),
    );
  }
}

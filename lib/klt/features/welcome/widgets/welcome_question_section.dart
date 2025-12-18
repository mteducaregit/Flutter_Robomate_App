import 'package:flutter/cupertino.dart';

import 'package:mtcomman/helpers/app_common.dart';

class WelcomeQuestionSection extends StatelessWidget {
  final String? noOfQuestion;
  final String duration;
  const WelcomeQuestionSection(
      {super.key, required this.noOfQuestion, required this.duration});

  @override
  Widget build(BuildContext context) {
    return Container(
      margin: const EdgeInsets.all(15.0),
      padding: const EdgeInsets.all(10.0),
      decoration: BoxDecoration(
          border: Border.all(color: Colors.grey),
          borderRadius: BorderRadius.circular(16.0)),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceAround,
        children: [
          _item(title: "Question", value: noOfQuestion),
          _item(title: "Time", value: "$duration min"),
          _item(title: "Mark", value: "0"), // make this as Android
        ],
      ),
    );
  }

  Widget _item({required String title, required String? value}) {
    return Column(
      mainAxisAlignment: MainAxisAlignment.center,
      children: [
        Text(title,
            style: const TextStyle(
              fontFamily: "OpenSans",
            ).size16()), //const PoppinsTextStyle.medium().size16()),
        Text(value ?? "N/A", style: const PoppinsTextStyle.bold().size16())
      ],
    );
  }
}

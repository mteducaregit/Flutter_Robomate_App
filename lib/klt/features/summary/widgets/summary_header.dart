import 'package:flutter/cupertino.dart';

import 'package:mtcomman/theme/themes.dart';

class SummaryHeader extends StatelessWidget {
  final String username;

  const SummaryHeader({super.key, required this.username});

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(top: 46, bottom: 46),
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        crossAxisAlignment: CrossAxisAlignment.center,
        children: [
          Text("Hi $username,",
              style: const TextStyle(
                fontFamily: "OpenSans",
              )
                  .size20()
                  .colorBlack()), //const PoppinsTextStyle.medium().size20().colorBlack()),
          Text("Here is your result for this test",
              style: const PoppinsTextStyle.regular().size14().colorBlack()),
        ],
      ),
    );
  }
}

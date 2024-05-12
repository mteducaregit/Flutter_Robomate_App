import 'package:flutter/cupertino.dart';

import '../../../theme/themes.dart';
import '../../../utils/extensions.dart';

class WelcomeHeader extends StatelessWidget {
  final String name;

  const WelcomeHeader({super.key, required this.name});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(16.0),
      color: HexColor.fromHex("#553DB67A"),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            "Best of Luck!",
            style: const PoppinsTextStyle.bold().size18(),
          ),
          const SizedBox(
            height: 1,
          ),
          Text(
            "You are attempting$name.\n Every test launch is considered as one attempt.\nFinish the assessment in given time.It is recommended to complete the test on the same device.",
            style: const PoppinsTextStyle.medium().size14(),
          )
        ],
      ),
    );
  }
}

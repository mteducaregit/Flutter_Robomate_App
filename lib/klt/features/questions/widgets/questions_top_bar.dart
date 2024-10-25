import 'package:robomate/helpers/app_common.dart';

import '../timer/timer_screen.dart';

class QuestionsTopBar extends StatelessWidget implements PreferredSizeWidget {
  final String testName;
  final String subjectName;
  final String color;
  final VoidCallback onHelpClick;
  final VoidCallback onTimeUp;

  const QuestionsTopBar({
    super.key,
    required this.testName,
    required this.subjectName,
    required this.color,
    required this.onHelpClick,
    required this.onTimeUp,
  });

  @override
  Widget build(BuildContext context) {
    Color background = HexColor.fromHex(color);

    return AppBar(
      automaticallyImplyLeading: false,
      shadowColor: background,
      elevation: 0,
      flexibleSpace: Image.asset(
        "assets/images/subject_bg.png",
        fit: BoxFit.cover,
      ),
      backgroundColor: background,
      title: Column(
        mainAxisAlignment: MainAxisAlignment.start,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            subjectName,
            style: const PoppinsTextStyle.light(color: Colors.white).size15(),
          ),
          Text(testName,
              style: PoppinsTextStyle.light(color: Colors.white)
                  .size15() // const PoppinsTextStyle.medium(color: Colors.white).size14(),
              ),
        ],
      ),
      actions: [
        InkWell(
          customBorder: const CircleBorder(),
          onTap: onHelpClick,
          child: const Padding(
            padding: EdgeInsets.all(8.0),
            child: Text("ũ",
                style: TextStyle(
                    fontFamily: 'Robo', fontSize: 25, color: Colors.white)),
          ),
        ),
        TimerScreen(onEnd: onTimeUp),
        const SizedBox(
          width: 24,
        )
      ],
    );
  }

  @override
  Size get preferredSize => const Size.fromHeight(kToolbarHeight);
}

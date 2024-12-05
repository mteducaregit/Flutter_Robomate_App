import 'package:flutter_intro/flutter_intro.dart';
import 'package:robomate/helpers/app_common.dart';

import '../../../../bloc/subject_details/course_bloc.dart';
import '../../../../bloc/subject_details/test_bloc.dart';
import '../timer/timer_screen.dart';

class QuestionsTopBar extends StatelessWidget implements PreferredSizeWidget {
  final String testName;
  final String subjectName;
  final String color;
  final VoidCallback onHelpClick;
  final VoidCallback onTimeUp;

  QuestionsTopBar({
    super.key,
    required this.testName,
    required this.subjectName,
    required this.color,
    required this.onHelpClick,
    required this.onTimeUp,
  });

  TestBloc _bloc = TestBloc();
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
          IntroStepBuilder(
            order: 1,
            overlayBuilder: (params) {
              return buildHelperOverlay(params, _bloc.testName);
            },
            builder: (context, key) => Text(testName,
                key: key,
                style: PoppinsTextStyle.light(color: Colors.white)
                    .size15() // const PoppinsTextStyle.medium(color: Colors.white).size14(),
                ),
          ),
        ],
      ),
      actions: [
        InkWell(
          customBorder: const CircleBorder(),
          onTap: () => Intro.of(context).start(reset: true),
          //    onTap: onHelpClick,
          child: const Padding(
            padding: EdgeInsets.all(8.0),
            child: Text("ũ",
                style: TextStyle(
                    fontFamily: 'Robo', fontSize: 25, color: Colors.white)),
          ),
        ),
        IntroStepBuilder(
          order: 2,
          overlayBuilder: (params) {
            return buildHelperOverlay(params, _bloc.timer);
          },
          builder: (context, key) => TimerScreen(
            onEnd: onTimeUp,
            key: key,
          ),
        ),
        //   TimerScreen(onEnd: onTimeUp),
        const SizedBox(
          width: 24,
        )
      ],
    );
  }

  Widget buildHelperOverlay(StepWidgetParams params, String selectText) {
    return Container(
      padding: const EdgeInsets.all(16),
      color: Colors.transparent,
      child: Column(
        children: [
          Text(
            selectText,
            style: const PoppinsTextStyle.medium(color: Colors.white).size15(),
          ),
          Padding(
            padding: const EdgeInsets.only(
              top: 16,
            ),
            child: Row(
              children: [
                IntroButton(
                  onPressed: params.onNext,
                  text: 'Next',
                ),
                const SizedBox(width: 4),
                IntroButton(
                  onPressed: params.onFinish,
                  text: 'Finish',
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  @override
  Size get preferredSize => const Size.fromHeight(kToolbarHeight);
}

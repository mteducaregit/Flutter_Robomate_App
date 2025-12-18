import 'package:mtcomman/helpers/app_common.dart';

import '../../../util/time_display_converter.dart';

class AnswerTopBar extends StatelessWidget implements PreferredSizeWidget {
  final String testName;
  final String subjectName;
  final String color;
  final int spentTimeSecond;
  final VoidCallback onBack;

  const AnswerTopBar({
    super.key,
    required this.testName,
    required this.subjectName,
    required this.spentTimeSecond,
    required this.color,
    required this.onBack,
  });

  @override
  Widget build(BuildContext context) {
    Color background = HexColor.fromHex(color);
    final durationSecond = spentTimeSecond;
    final displayTime = formatTime(seconds: durationSecond);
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
            style: const PoppinsTextStyle.medium(color: Colors.white).size12(),
          ),
          Text(
            testName,
            style: const PoppinsTextStyle.medium(color: Colors.white).size14(),
          ),
        ],
      ),
      leading: IconButton(
        icon: const Icon(Icons.arrow_back_ios_new, color: Colors.white),
        onPressed: onBack
      ),
      actions: [_item(text: displayTime), const SizedBox(width: 24,)],
    );
  }

  Widget _item({required String text}) {
    return Center(
        child: Stack(
      alignment: Alignment.center,
      children: [
        SizedBox(
          width: 40,
          height: 40,
          child: CircularProgressIndicator(
            value: 1.0,
            strokeWidth: 4,
            color: Colors.green,
            backgroundColor: Colors.grey.withOpacity(0.7),
          ),
        ),
        Text(
          text,
          style: const PoppinsTextStyle.bold(color: Colors.white).size12(),
        )
      ],
    ));
  }

  @override
  Size get preferredSize => const Size.fromHeight(kToolbarHeight);
}

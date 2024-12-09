import 'package:robomate/helpers/app_common.dart';
import 'package:robomate/klt/core/types/question_tab_type.dart';

class AnswersTab extends StatelessWidget {
  final String text;
  final AnswerTabType type;
  final VoidCallback onItemTab;
  final bool isSelected;

  const AnswersTab(
      {super.key,
      required this.text,
      required this.type,
      required this.isSelected,
      required this.onItemTab});

  @override
  Widget build(BuildContext context) {
    return switch (type) {
      AnswerTabType.answered => _item(
          onTab: onItemTab,
          background: Colors.green,
          textColor: Colors.white,
          borderColor:
              isSelected ? Colors.black.withOpacity(0.5) : Colors.green),
      AnswerTabType.skipped => _item(
          onTab: onItemTab,
          background: Colors.grey,
          textColor: Colors.white,
          borderColor:
              isSelected ? Colors.black.withOpacity(0.5) : Colors.grey),
    };
  }

  Widget _item(
      {required VoidCallback onTab,
      required Color background,
      required Color textColor,
      required Color borderColor}) {
    return InkWell(
      onTap: onTab,
      customBorder: const CircleBorder(),
      child: Container(
        margin: const EdgeInsets.symmetric(horizontal: 4),
        decoration: BoxDecoration(
            shape: BoxShape.circle,
            color: background,
            border: Border.all(color: borderColor)),
        padding: const EdgeInsets.all(12.0),
        child: Center(
          child: Text(
            text,
            style: PoppinsTextStyle.medium(color: textColor).size16(),
          ),
        ),
      ),
    );
  }
}

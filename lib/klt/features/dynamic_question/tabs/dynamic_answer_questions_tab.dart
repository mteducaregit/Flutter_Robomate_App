import 'package:robomate/helpers/app_common.dart';
import 'package:robomate/klt/core/types/question_tab_type.dart';


class DynamicAnswerQuestionsTab extends StatelessWidget {
  final String text;
  final QuestionTabType type;
  final VoidCallback onItemTab;
final bool isReviewMark ;
  const DynamicAnswerQuestionsTab(
      {super.key,
      required this.text,
      required this.type,
         required this.isReviewMark,
      required this.onItemTab});

  @override
  Widget build(BuildContext context) {
    return switch (type) {
      QuestionTabType.answered => _item(
          onTab: onItemTab,
          background: Colors.green,
          textColor: Colors.white,
          borderColor: Colors.green),
      QuestionTabType.skipped => _item(
          onTab: onItemTab,
          background: Colors.grey,
          textColor: Colors.white,
          borderColor: Colors.grey),
      QuestionTabType.normal => _item(
          onTab: onItemTab,
          background: Colors.transparent,
          textColor: Colors.green,
          borderColor: Colors.transparent),
      QuestionTabType.normalSelected => _item(
          onTab: onItemTab,
          background: Colors.transparent,
          textColor: Colors.green,
          borderColor: Colors.green),
      QuestionTabType.answeredSelected => _item(
          onTab: onItemTab,
          background: Colors.green,
          textColor: Colors.white,
          borderColor: Colors.black.withOpacity(0.5)),
      QuestionTabType.skippedSelected => _item(
          onTab: onItemTab,
          background: Colors.grey,
          textColor: Colors.white,
          borderColor: Colors.black.withOpacity(0.5)),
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
            color:isReviewMark?Colors.orange : background,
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

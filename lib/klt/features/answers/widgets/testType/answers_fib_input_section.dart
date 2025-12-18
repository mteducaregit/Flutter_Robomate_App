import 'package:flutter_widget_from_html/flutter_widget_from_html.dart';
import 'package:mtcomman/helpers/app_common.dart';
import 'package:robomate/klt/features/answers/widgets/answers_item_text_row.dart';
import 'package:mtcomman/models/question_model.dart';

class AnswersFIBInputSection extends StatelessWidget {
  final QuestionModel model;

  const AnswersFIBInputSection({super.key, required this.model});

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: double.maxFinite,
      height: double.maxFinite,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 16.0,vertical: 24.0),
            child: HtmlWidget(
              "${model.questionText}",
              textStyle: const PoppinsTextStyle.medium().size14().colorBlack(),
            ),
          ),
          Padding(
            padding: const EdgeInsets.only(left: 24.0, right: 24.0),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.start,
              crossAxisAlignment: CrossAxisAlignment.center,
              children: [
                Container(
                  color:  Colors.yellow,
                  child: Text(
                    'You',
                    style: const PoppinsTextStyle.regular().size14().colorWhite(),
                  ),
                ),
                Text("${model.userSelectedOption}", style: const PoppinsTextStyle.regular().size14().colorBlack(),
                ),
              ],
            ),
          )
        ],
      ),
    );
  }
}

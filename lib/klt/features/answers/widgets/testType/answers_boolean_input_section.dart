import 'package:flutter_widget_from_html/flutter_widget_from_html.dart';
import 'package:robomate/helpers/app_common.dart';
import 'package:robomate/klt/features/answers/widgets/answers_item_text_row.dart';
import 'package:mtcomman/models/question_model.dart';

import '../answers_item_radio_row.dart';

class AnswersBooleanInputSection extends StatelessWidget {
  final QuestionModel model;

  const AnswersBooleanInputSection({super.key, required this.model});

  @override
  Widget build(BuildContext context) {
    bool isCheckedOption1 = model.userSelectedOption == "True";
    bool isCheckedOption2 = model.userSelectedOption == "False";


    bool isCorrectedAnswer1 = model.answerText == "True";
    bool isCorrectedAnswer2 = model.answerText == "False";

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
         // if (model.option1?.isNotEmpty ?? false)
          AnswersItemRadioRow(
              question: "True",
              title: 'A',
              isUserSelected: isCheckedOption1,
              isCorrectedAnswer: isCorrectedAnswer1,
            ),
          //if (model.option2?.isNotEmpty ?? false)
          AnswersItemRadioRow(
              question: "False",
              title: 'B',
              isUserSelected: isCheckedOption2,
              isCorrectedAnswer: isCorrectedAnswer2,
            ),
        ],
      ),
    );
  }
}

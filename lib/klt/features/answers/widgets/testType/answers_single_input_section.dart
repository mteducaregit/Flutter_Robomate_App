import 'package:flutter_widget_from_html/flutter_widget_from_html.dart';
import 'package:robomate/helpers/app_common.dart';
import 'package:robomate/klt/features/answers/widgets/answers_item_text_row.dart';
import 'package:robomate/models/question_model.dart';

import '../answers_item_radio_row.dart';

class AnswersSingleInputSection extends StatelessWidget {
  final QuestionModel model;

  const AnswersSingleInputSection({super.key, required this.model});

  @override
  Widget build(BuildContext context) {
    bool isCheckedOption1 = model.userSelectedOption == "1";
    bool isCheckedOption2 = model.userSelectedOption == "2";
    bool isCheckedOption3 = model.userSelectedOption == "3";
    bool isCheckedOption4 = model.userSelectedOption == "4";
    bool isCheckedOption5 = model.userSelectedOption == "5";
    bool isCheckedOption6 = model.userSelectedOption == "6";

    bool isCorrectedAnswer1 = model.answerText == "1";
    bool isCorrectedAnswer2 = model.answerText == "2";
    bool isCorrectedAnswer3 = model.answerText == "3";
    bool isCorrectedAnswer4 = model.answerText == "4";
    bool isCorrectedAnswer5 = model.answerText == "5";
    bool isCorrectedAnswer6 = model.answerText == "6";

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
          if (model.option1?.isNotEmpty ?? false)
            AnswersItemRadioRow(
              question: model.option1 ?? "option one",
              title: 'A',
              isUserSelected: isCheckedOption1,
              isCorrectedAnswer: isCorrectedAnswer1,
            ),
          if (model.option2?.isNotEmpty ?? false)
            AnswersItemRadioRow(
              question: model.option2 ?? "option two",
              title: 'B',
              isUserSelected: isCheckedOption2,
              isCorrectedAnswer: isCorrectedAnswer2,
            ),
          if (model.option3?.isNotEmpty ?? false)
            AnswersItemRadioRow(
              question: model.option3 ?? "option three",
              title: 'C',
              isUserSelected: isCheckedOption3,
              isCorrectedAnswer: isCorrectedAnswer3,
            ),
          if (model.option4?.isNotEmpty ?? false)
            AnswersItemRadioRow(
              question: model.option4 ?? "option four",
              title: 'D',
              isUserSelected: isCheckedOption4,
              isCorrectedAnswer: isCorrectedAnswer4,
            ),
          if (model.option5?.isNotEmpty ?? false)
            AnswersItemRadioRow(
              question: model.option5 ?? "option five",
              title: 'E',
              isUserSelected: isCheckedOption5,
              isCorrectedAnswer: isCorrectedAnswer5,
            ),
          if (model.option6?.isNotEmpty ?? false)
            AnswersItemRadioRow(
              question: model.option6 ?? "option six",
              title: 'F',
              isUserSelected: isCheckedOption6,
              isCorrectedAnswer: isCorrectedAnswer6,
            ),
        ],
      ),
    );
  }
}

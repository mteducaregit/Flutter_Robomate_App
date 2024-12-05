import 'package:flutter_widget_from_html/flutter_widget_from_html.dart';
import 'package:robomate/helpers/app_common.dart';
import 'package:robomate/klt/features/questions/tabs/questionItemType/question_item_radio_row.dart';
import 'package:robomate/models/question_model.dart';

class QuestionsSingleInputSection extends StatelessWidget {
  final QuestionModel model;
  final Function(String) onSelectedAnswer;

  const QuestionsSingleInputSection(
      {super.key, required this.model, required this.onSelectedAnswer});

  @override
  Widget build(BuildContext context) {
    bool isCheckedOption1 = model.userSelectedOption == "1";
    bool isCheckedOption2 = model.userSelectedOption == "2";
    bool isCheckedOption3 = model.userSelectedOption == "3";
    bool isCheckedOption4 = model.userSelectedOption == "4";
    bool isCheckedOption5 = model.userSelectedOption == "5";
    bool isCheckedOption6 = model.userSelectedOption == "6";

    return Container(
      padding: const EdgeInsets.only(top: 20),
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
            QuestionItemRadioRow(
                title: 'A',
                isChecked: isCheckedOption1,
                onCheckedChanged: (bool value) {
                  onSelectedAnswer("1");
                },
                question: model.option1 ?? "option one"),
          if (model.option2?.isNotEmpty ?? false)
            QuestionItemRadioRow(
                title: 'B',
                isChecked: isCheckedOption2,
                onCheckedChanged: (bool value) {
                  onSelectedAnswer("2");
                },
                question: model.option2 ?? "option two"),
          if (model.option3?.isNotEmpty ?? false)
            QuestionItemRadioRow(
                title: 'C',
                isChecked: isCheckedOption3,
                onCheckedChanged: (bool value) {
                  onSelectedAnswer("3");
                },
                question: model.option3 ?? "option three"),
          if (model.option4?.isNotEmpty ?? false)
            QuestionItemRadioRow(
                title: 'D',
                isChecked: isCheckedOption4,
                onCheckedChanged: (bool value) {
                  onSelectedAnswer("4");
                },
                question: model.option4 ?? "option four"),
          if (model.option5?.isNotEmpty ?? false)
            QuestionItemRadioRow(
                title: 'E',
                isChecked: isCheckedOption5,
                onCheckedChanged: (bool value) {
                  onSelectedAnswer("5");
                },
                question: model.option5 ?? "option five"),
          if (model.option6?.isNotEmpty ?? false)
            QuestionItemRadioRow(
                title: 'E',
                isChecked: isCheckedOption6,
                onCheckedChanged: (bool value) {
                  onSelectedAnswer("6");
                },
                question: model.option6 ?? "option six"),
        ],
      ),
    );
  }
}

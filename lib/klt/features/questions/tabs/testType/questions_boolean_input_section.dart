import 'package:flutter_widget_from_html/flutter_widget_from_html.dart';
import 'package:mtcomman/helpers/app_common.dart';
import 'package:robomate/klt/features/questions/tabs/questionItemType/question_item_radio_row.dart';
import 'package:mtcomman/models/question_model.dart';

class QuestionsBooleanInputSection extends StatelessWidget {
  final QuestionModel model;
  final Function(String) onSelectedAnswer;

  const QuestionsBooleanInputSection(
      {super.key, required this.model, required this.onSelectedAnswer});

  @override
  Widget build(BuildContext context) {
    bool isCheckedOption1 = model.userSelectedOption == "True";
    bool isCheckedOption2 = model.userSelectedOption == "False";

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
          QuestionItemRadioRow(
                title: 'A',
                isChecked: isCheckedOption1,
                onCheckedChanged: (bool value) {
                  onSelectedAnswer("True");
                },
                question:"True"),
          QuestionItemRadioRow(
                title: 'B',
                isChecked: isCheckedOption2,
                onCheckedChanged: (bool value) {
                  onSelectedAnswer("False");
                },
                question:"False"),
        ],
      ),
    );
  }
}

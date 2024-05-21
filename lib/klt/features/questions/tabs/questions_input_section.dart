import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:robomate/helpers/app_common.dart';
import 'package:robomate/klt/features/questions/tabs/question_item_row.dart';
import 'package:robomate/models/question_model.dart';

import '../../../../theme/themes.dart';

class QuestionsInputSection extends StatelessWidget {
  final QuestionModel model;
  final Function(String) onSelectedAnswer;

  const QuestionsInputSection(
      {super.key, required this.model, required this.onSelectedAnswer});

  @override
  Widget build(BuildContext context) {
    bool isCheckedOption1 = model.userSelectedOption == "1";
    bool isCheckedOption2 = model.userSelectedOption == "2";
    bool isCheckedOption3 = model.userSelectedOption == "3";
    bool isCheckedOption4 = model.userSelectedOption == "4";
    bool isCheckedOption5 = model.userSelectedOption == "5";
    bool isCheckedOption6 = model.userSelectedOption == "6";

   AppLogger.d(tag: "holloo1", data: isCheckedOption1);
   AppLogger.d(tag: "holloo2", data: isCheckedOption2);
   AppLogger.d(tag: "holloo3", data: isCheckedOption3);
   AppLogger.d(tag: "holloo4", data: isCheckedOption4);
   AppLogger.d(tag: "holloo5", data: isCheckedOption5);
   AppLogger.d(tag: "holloo6", data: isCheckedOption6);

    return SizedBox(
      width: double.maxFinite,
      height: double.maxFinite,
      child: Column(
        children: [
          Padding(
            padding: const EdgeInsets.only(top: 24.0),
            child: RichText(
              text: TextSpan(
                children: [
                  TextSpan(
                      text: "${model.questionText}\n",
                      style: const PoppinsTextStyle.medium()
                          .size14()
                          .colorBlack()),
                  TextSpan(
                      text: "${model.questionType}\n",
                      style: const PoppinsTextStyle.medium()
                          .size14()
                          .colorBlack()),
                ],
              ),
            ),
          ),
          if (model.option1?.isNotEmpty ?? false)
            QuestionItemRow(
                isChecked: isCheckedOption1,
                onCheckedChanged: (bool value) {
                  onSelectedAnswer("1");
                },
                question: model.option1 ?? "option one"),
          if (model.option2?.isNotEmpty ?? false)
            QuestionItemRow(
                isChecked: isCheckedOption2,
                onCheckedChanged: (bool value) {
                  onSelectedAnswer("2");
                },
                question: model.option2 ?? "option two"),
          if (model.option3?.isNotEmpty ?? false)
            QuestionItemRow(
                isChecked: isCheckedOption3,
                onCheckedChanged: (bool value) {
                  onSelectedAnswer("3");
                },
                question: model.option3 ?? "option three"),
          if (model.option4?.isNotEmpty ?? false)
            QuestionItemRow(
                isChecked: isCheckedOption4,
                onCheckedChanged: (bool value) {
                  onSelectedAnswer("4");
                },
                question: model.option4 ?? "option four"),
          if (model.option5?.isNotEmpty ?? false)
            QuestionItemRow(
                isChecked: isCheckedOption5,
                onCheckedChanged: (bool value) {
                  onSelectedAnswer("5");
                },
                question: model.option5 ?? "option five"),
          if (model.option6?.isNotEmpty ?? false)
            QuestionItemRow(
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

import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:robomate/klt/features/questions/tabs/question_item_row.dart';
import 'package:robomate/models/question_model.dart';

import '../../../../theme/themes.dart';

class QuestionsInputSection extends StatelessWidget {
  final QuestionModel model;

  const QuestionsInputSection({super.key, required this.model});

  @override
  Widget build(BuildContext context) {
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
          QuestionItemRow(
              isChecked: false,
              onCheckedChanged: (bool value) {},
              question: model.option1 ?? "option one"
          ),
          QuestionItemRow(
              isChecked: false,
              onCheckedChanged: (bool value) {},
              question: model.option2 ?? "option two"
          ),
          QuestionItemRow(
              isChecked: false,
              onCheckedChanged: (bool value) {},
              question: model.option3 ?? "option three"
          ),
          QuestionItemRow(
              isChecked: false,
              onCheckedChanged: (bool value) {},
              question: model.option4 ?? "option four"
          ),
        ],
      ),
    );
  }
}

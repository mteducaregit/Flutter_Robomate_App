import 'package:robomate/helpers/app_common.dart';
import 'package:robomate/klt/features/answers/widgets/answers_item_row.dart';
import 'package:robomate/models/question_model.dart';

class AnswersInputSection extends StatelessWidget {
  final QuestionModel model;

  const AnswersInputSection({super.key, required this.model});

  @override
  Widget build(BuildContext context) {
    bool isCheckedOption1 = model.userSelectedOption == "1";
    bool isCheckedOption2 = model.userSelectedOption == "2";
    bool isCheckedOption3 = model.userSelectedOption == "3";
    bool isCheckedOption4 = model.userSelectedOption == "4";
    bool isCheckedOption5 = model.userSelectedOption == "5";
    bool isCheckedOption6 = model.userSelectedOption == "6";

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
            AnswersItemRow(
              question: model.option1 ?? "option one",
              isCorrected: false,
              hasAnswered: isCheckedOption1,
            ),
          if (model.option2?.isNotEmpty ?? false)
            AnswersItemRow(
              question: model.option2 ?? "option two",
              isCorrected: false,
              hasAnswered: isCheckedOption2,
            ),
          if (model.option3?.isNotEmpty ?? false)
            AnswersItemRow(
              question: model.option3 ?? "option three",
              isCorrected: false,
              hasAnswered: isCheckedOption3,
            ),
          if (model.option4?.isNotEmpty ?? false)
            AnswersItemRow(
              question: model.option4 ?? "option four",
              isCorrected: false,
              hasAnswered: isCheckedOption4,
            ),
          if (model.option5?.isNotEmpty ?? false)
            AnswersItemRow(
              question: model.option5 ?? "option five",
              isCorrected: false,
              hasAnswered: isCheckedOption5,
            ),
          if (model.option6?.isNotEmpty ?? false)
            AnswersItemRow(
              question: model.option6 ?? "option six",
              isCorrected: false,
              hasAnswered: isCheckedOption6,
            ),
        ],
      ),
    );
  }
}

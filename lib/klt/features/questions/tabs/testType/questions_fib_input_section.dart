import 'package:flutter_widget_from_html/flutter_widget_from_html.dart';
import 'package:mtcomman/helpers/app_common.dart';
import 'package:mtcomman/models/question_model.dart';

class QuestionsFIBInputSection extends BasePage {
  final QuestionModel model;
  final Function(String) onSelectedAnswer;
  final Function() onSelectedAnswerDialog;
  final int indexValue;
  const QuestionsFIBInputSection(
      {super.key,
      required this.model,
      required this.onSelectedAnswer,
      required this.onSelectedAnswerDialog,
      required this.indexValue});

  @override
  State<QuestionsFIBInputSection> createState() =>
      _QuestionsFIBInputSectionState();
}

class _QuestionsFIBInputSectionState
    extends BaseState<QuestionsFIBInputSection> {
  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.only(top: 20),
      width: double.maxFinite,
      height: double.maxFinite,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Padding(
            padding:
                const EdgeInsets.symmetric(horizontal: 16.0, vertical: 24.0),
            child: HtmlWidget(
              "${widget.model.questionText}",
              textStyle: const PoppinsTextStyle.medium().size14().colorBlack(),
            ),
          ),
          if (!isEmpty(widget.model.userSelectedOption))
            Padding(
              padding:
                  const EdgeInsets.symmetric(horizontal: 16.0, vertical: 24.0),
              child: Text("Your Answer : ${widget.model.userSelectedOption}",
                  style: const PoppinsTextStyle.medium().size14().colorBlack()),
            ),
          Padding(
            padding:
                const EdgeInsets.symmetric(horizontal: 16.0, vertical: 24.0),
            child: OutlinedButton(
                onPressed: () {
                  widget.onSelectedAnswerDialog();
                },
                child: const Text(
                  "Your Answer",
                  style: PoppinsTextStyle.medium(color: Colors.blueGrey),
                )),
          )
        ],
      ),
    );
  }
}

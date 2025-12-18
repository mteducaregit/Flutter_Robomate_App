import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_widget_from_html/flutter_widget_from_html.dart';
import 'package:mtcomman/helpers/app_common.dart';
import 'package:robomate/klt/features/questions/tabs/questionItemType/question_item_radio_row.dart';
import 'package:mtcomman/models/question_model.dart';

import '../../../../util/fib_dialog.dart';
import '../../bloc/questions_bloc.dart';
import '../questionItemType/question_item_text_row.dart';

class QuestionsOrderInputSection extends StatelessWidget {
  final QuestionModel model;
  final Function() onSelectedAnswerDialog;
final int indexValue;
  const QuestionsOrderInputSection(
      {super.key, required this.model, required this.onSelectedAnswerDialog, required this.indexValue});

  @override
  Widget build(BuildContext context) {
    bool  isCheckedOption1 = model.userSelectedOption == "1";
    bool  isCheckedOption2 = model.userSelectedOption == "2";
    bool  isCheckedOption3 = model.userSelectedOption == "3";
    bool  isCheckedOption4 = model.userSelectedOption == "4";
    bool   isCheckedOption5 = model.userSelectedOption == "5";
    bool  isCheckedOption6 = model.userSelectedOption == "6";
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
            QuestionItemTextRow(
                title:Text( '1'),
                question: model.option1 ?? "option four"),
          if (model.option2?.isNotEmpty ?? false)
            QuestionItemTextRow(
                title:Text(  '2'),
                question: model.option2 ?? "option four"),

          if (model.option3?.isNotEmpty ?? false)
            QuestionItemTextRow(
                title:Text(  '3'),
                question: model.option3 ?? "option four"),
          if (model.option4?.isNotEmpty ?? false)
            QuestionItemTextRow(
                title: Text( '4'),
                question: model.option4 ?? "option four"),
          if (model.option5?.isNotEmpty ?? false)
            QuestionItemTextRow(
                title:Text(  '5'),
                question: model.option5 ?? "option four"),
          if (model.option6?.isNotEmpty ?? false)
            QuestionItemTextRow(
                title: Text( '6'),
                question: model.option6 ?? "option four"),
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 16.0,vertical: 24.0),
            child: OutlinedButton(onPressed:()
            {
              onSelectedAnswerDialog();
              }, child: Text("Arrange Options",style: PoppinsTextStyle.medium(color: Colors.blueGrey),)),
          )
        ],
      ),
    );
  }
}

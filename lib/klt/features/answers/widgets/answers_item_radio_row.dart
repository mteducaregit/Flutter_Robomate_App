import 'package:flutter_widget_from_html/flutter_widget_from_html.dart';
import 'package:mtcomman/helpers/app_common.dart';

class AnswersItemRadioRow extends StatelessWidget {
  final String question;
  final String title;
  final bool isUserSelected, isCorrectedAnswer;

  const AnswersItemRadioRow(
      {super.key,
      required this.isUserSelected,
      required this.isCorrectedAnswer,
      required this.title,
      required this.question});

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(left: 24.0, right: 24.0),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.start,
        crossAxisAlignment: CrossAxisAlignment.center,
        children: [
          Container(
            color: isUserSelected ? Colors.yellow : Colors.white,
            child: Text(
              'You',
              style: const PoppinsTextStyle.regular().size14().colorWhite(),
            ),
          ),
          Text(title),
          checkboxWidget(),
          Expanded(
            child: HtmlWidget(
              question,
              textStyle: const PoppinsTextStyle.medium().size14().colorBlack(),
            ),
          ),
        ],
      ),
    );
  }

  Widget _checkBoxWidget({
    required bool shouldChecked,
    required Color filledColor,
    required Color checkedColor,
  }) {
    return Checkbox(
      shape: const CircleBorder(),
      value: shouldChecked,
      onChanged: null,
      fillColor: MaterialStateProperty.resolveWith((states) {
        if (states.contains(MaterialState.selected)) {
          return filledColor; // Selected color
        } else {
          return Colors.transparent; // Unselected color
        }
      }),
      checkColor: checkedColor,
    );
  }

  Widget checkboxWidget() {
    if (isCorrectedAnswer) {
      return _checkBoxWidget(
          shouldChecked: true,
          filledColor: Colors.green,
          checkedColor: Colors.white);
    } else if (isUserSelected) {
      return _checkBoxWidget(
          shouldChecked: true,
          filledColor: Colors.teal,
          checkedColor: Colors.teal);
    } else {
      return _checkBoxWidget(
          shouldChecked: false,
          filledColor: Colors.grey,
          checkedColor: Colors.transparent);
    }
  }
}

import 'package:flutter/material.dart';
import 'package:flutter_widget_from_html/flutter_widget_from_html.dart';

import '../../theme/themes.dart';

class KTRateDialog extends StatelessWidget {
  final String title;
  final VoidCallback onRateLaterClick;
  final Function(RateIconSelection) onIconClick;
  final RateIconSelection checkedType;

  const KTRateDialog({
    super.key,
    required this.title,
    required this.onRateLaterClick,
    required this.onIconClick,
    required this.checkedType,
  });

  @override
  Widget build(BuildContext context) {
    return AlertDialog(
        title: HtmlWidget(
          title,
          textStyle: const PoppinsTextStyle.bold().size16().colorBlack(),
        ),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            _rowItem(
                icon: "ğ",
                text: "Didn't Help Me",
                type: RateIconSelection.didNotHelpMe,
                isChecked: checkedType == RateIconSelection.didNotHelpMe),
            _rowItem(
                icon: "ğ",
                text: "Can be Better",
                type: RateIconSelection.canBeBetter,
                isChecked: checkedType == RateIconSelection.canBeBetter),
            _rowItem(
                icon: "ħ",
                text: "Good",
                type: RateIconSelection.good,
                isChecked: checkedType == RateIconSelection.good),
            _rowItem(
                icon: "Ĭ",
                text: "Very Good",
                type: RateIconSelection.veryGood,
                isChecked: checkedType == RateIconSelection.veryGood),
            _rowItem(
                icon: "ĩ",
                text: "I am Loving It",
                type: RateIconSelection.lovingIt,
                isChecked: checkedType == RateIconSelection.lovingIt),
            SizedBox(
                width: double.maxFinite,
                child: OutlinedButton(
                  style: OutlinedButton.styleFrom(
                      shape: const RoundedRectangleBorder(),
                      foregroundColor: Colors.green,
                      side: const BorderSide(color: Colors.green)),
                  onPressed: onRateLaterClick,
                  child: Text(
                    "I'll rate later",
                    style: const PoppinsTextStyle.light().size14(),
                  ),
                )),
          ],
        ));
  }

  Widget _rowItem(
      {required String icon,
      required String text,
      required RateIconSelection type,
      required bool isChecked}) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 4),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.center,
        mainAxisAlignment: MainAxisAlignment.start,
        children: [
          InkWell(
            customBorder: const CircleBorder(),
            onTap: () {
              onIconClick(type);
            },
            child: Padding(
                padding: const EdgeInsets.all(8.0),
                child: Container(
                  decoration: BoxDecoration(
                      shape: BoxShape.circle,
                      color: isChecked ? Colors.green : Colors.transparent),
                  padding: const EdgeInsets.all(8.0),
                  // Adjust padding
                  child: Text(icon,
                      style: const TextStyle(
                          fontFamily: 'Robo',
                          fontSize: 25,
                          color: Colors.black)),
                )),
          ),
          Text(
            text,
            style: const PoppinsTextStyle.light()
                .size16()
                .copyWith(color: Colors.black),
          ),
        ],
      ),
    );
  }
}

enum RateIconSelection {
  notSelected,
  didNotHelpMe,
  canBeBetter,
  good,
  veryGood,
  lovingIt;
}

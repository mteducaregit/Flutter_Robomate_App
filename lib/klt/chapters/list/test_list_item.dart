import 'package:flutter/material.dart';

import '../../../models/product_content_details_model.dart';
import '../../../theme/themes.dart';
import '../../../utils/extensions.dart';

/*
* In Android, contentType 02 ( MODULE ) can only click, enabled
* */

class KTestListItem extends StatelessWidget {
  final ProductContentDetailModel data;
  final bool enabled;
  final bool hasUnlocked;
  final bool isValidCourse;
  final String limit;

  const KTestListItem(
      {super.key,
      required this.data,
      required this.enabled,
      required this.hasUnlocked,
      required this.isValidCourse,
      required this.limit});

  @override
  Widget build(BuildContext context) {
    Color color = enabled ? Colors.black : Colors.grey.withOpacity(0.6);
    String playIcon =
        data.testAttemptCount == null || data.testAttemptCount == '0'
            ? '>'
            : '8';

    bool isSubjective =
        data.testCategoryName.toString().equalsIgnoreCase("subjective");
    bool isSolutionR = data.solutionStatus.toString().equalsIgnoreCase("R");
    bool isSolutionL = data.solutionStatus.toString().equalsIgnoreCase("L");
    bool isContentType = data.contentTypeCode.toString().equalsIgnoreCase("02");

    return Container(
      margin: const EdgeInsets.all(15),
      padding: const EdgeInsets.all(5),
      decoration: BoxDecoration(
          border: Border.all(
            width: 1,
          ),
          borderRadius: BorderRadius.circular(15)),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          _titleSection(playIcon: playIcon, onPlayClick: () {}, color: color),
          _horizontalDivider(color: color),
          _mainSection(
              onMainSectionClick: () {}, onAttemptClick: () {}, color: color)
        ],
      ),
    );
  }

  Widget _titleSection(
      {required String playIcon,
      required VoidCallback onPlayClick,
      required Color color}) {
    String title =
        data.productContentDisplayName ?? data.productContentName ?? "";

    return Container(
        padding: const EdgeInsets.all(5),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Expanded(
              child: Text(
                title,
                maxLines: 2,
                overflow: TextOverflow.ellipsis,
                style: const PoppinsTextStyle.bold().size14().copyWith(
                      color: color,
                    ),
              ),
            ),
            InkWell(
              onTap: enabled ? onPlayClick : null,
              child: Padding(
                padding: const EdgeInsets.all(16.0),
                child: Text(
                  playIcon,
                  style:
                      const TextStyle(fontFamily: "Robo", color: Colors.black54)
                          .copyWith(
                    color: color,
                  ),
                ),
              ),
            )
          ],
        ));
  }

  Widget _horizontalDivider({required Color color}) {
    return Divider(
      height: 0.5,
      color: color,
    );
  }

  Widget _verticalDivider({required Color color}) {
    return VerticalDivider(
      width: 1,
      color: color,
    );
  }

  Widget _mainSection(
      {required VoidCallback onMainSectionClick,
      required VoidCallback onAttemptClick,
      required Color color}) {
    return InkWell(
      onTap: enabled ? onMainSectionClick : null,
      child: Column(
        children: [
          IntrinsicHeight(
            child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceAround,
                children: [
                  // duration
                  _specificTestSection(
                      title: data.dimension3 ?? "Duration",
                      value: "${data.dimension3Value} ${data.dimension3Unit}",
                      color: color),
                  _verticalDivider(color: color),
                  // type
                  _specificTestSection(
                      title: data.testCategoryCode ?? "Type",
                      value: "${data.testCategoryName}",
                      color: color),
                  _verticalDivider(color: color),
                  // question
                  _specificTestSection(
                      title: data.dimension2 ?? "Questions",
                      value: "${data.dimension2Value}",
                      color: color),
                  _attemptButton(onClick: onAttemptClick)
                ]),
          ),
          !hasUnlocked
              ? _solutionSection(color: color)
              : const SizedBox(
                  height: 0,
                )
        ],
      ),
    );
  }

  Widget _solutionSection({required Color color}) {
    String mark = formatNumberString(data.paperTotalMarks ?? '0');

    return Container(
      color: HexColor.fromHex("#DEF3FF"),
      child: Column(
        children: [
          _horizontalDivider(color: color),
          Padding(
            padding: const EdgeInsets.only(top: 2),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceAround,
              children: [
                Container(
                  margin: const EdgeInsets.all(10),
                  child: Text.rich(
                    TextSpan(
                        text: '# ',
                        style: const PoppinsTextStyle.semiBold(
                                color: Colors.blueAccent)
                            .size16(),
                        children: <InlineSpan>[
                          TextSpan(
                            text: 'View Solution',
                            style: PoppinsTextStyle.semiBold(color: color)
                                .size16(),
                          )
                        ]),
                  ),
                ),
                _specificTestSection(title: "Mark", value: mark, color: color),
                _specificTestSection(
                    title: "Attempt",
                    value: data.testAttemptCount ?? '0',
                    color: color),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _specificTestSection(
      {required String title, required String value, required Color color}) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.center,
      children: [
        Padding(
          padding: const EdgeInsets.all(8.0),
          child: Column(
            children: [
              Text(
                title,
                style: const PoppinsTextStyle.bold()
                    .size14()
                    .copyWith(color: color),
              ),
              Text(value,
                  style: const PoppinsTextStyle.medium()
                      .size14()
                      .copyWith(color: color)),
            ],
          ),
        ),
      ],
    );
  }

  Widget _attemptButton({required VoidCallback onClick}) {
    return MaterialButton(
      onPressed: enabled ? onClick : null,
      color: HexColor.fromHex("#4E9975"),
      disabledColor: HexColor.fromHex("#4E9975").withOpacity(0.4),
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Text.rich(
            overflow: TextOverflow.ellipsis,
            TextSpan(
                text: 'Attempt',
                style:
                    const PoppinsTextStyle.medium(color: Colors.white).size12(),
                children: const <InlineSpan>[
                  TextSpan(
                    text: 'u',
                    style: TextStyle(
                        fontFamily: "Robo",
                        color: Colors.white,
                        fontWeight: FontWeight.bold),
                  )
                ]),
          ),
          isValidCourse
              ? SizedBox(
                  width: 50,
                  child: Text(
                    limit,
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                    style: const PoppinsTextStyle.medium(color: Colors.red)
                        .size12(),
                  ),
                )
              : const SizedBox()
        ],
      ),
    );
  }

  String formatNumberString(String numberString) {
    try {
      double number = double.parse(numberString);
      return number.toStringAsFixed(2);
    } catch (e) {
      return numberString;
    }
  }
}

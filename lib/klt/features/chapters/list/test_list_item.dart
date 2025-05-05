import 'package:robomate/helpers/app_common.dart';

import 'package:mtcomman/models/product_content_details_model.dart';

// In Android, contentType 02 ( MODULE ) can only click, enabled

class KTestListItem extends StatelessWidget {
  final ProductContentDetailModel data;
  final bool enabled;
  final bool hasUnlocked;
  final bool isSubjectivePaperUploadEnabled;
  final bool isValidCourse;
  final String limit;
  final VoidCallback onClickAttempt;
  final VoidCallback onClickSolution;

  const KTestListItem({
    super.key,
    required this.data,
    required this.enabled,
    required this.hasUnlocked,
    required this.isSubjectivePaperUploadEnabled,
    required this.isValidCourse,
    required this.limit,
    required this.onClickAttempt,
    required this.onClickSolution,
  });

  @override
  Widget build(BuildContext context) {
    AppLogger.debug(
        tag: "chapters.items.attempt", message: data.testAttemptCount);

    Color enabledColor = enabled ? Colors.black : Colors.grey.withOpacity(0.5);
    String playIcon =
        (data.testAttemptCount == 0 || data.testAttemptCount == null)
            ? '>'
            : '8';

    bool isSubjective =
        data.testCategoryName.toString().equalsIgnoreCase("subjective");
    bool isSolutionR = data.solutionStatus.toString().equalsIgnoreCase("R");
    bool isSolutionL = data.solutionStatus.toString().equalsIgnoreCase("L");
    bool notYetAttempt = data.testAttemptCount == 0;
    // In Android, show Solution Container with this logic
    // if hasUnlocked -> show
    // if not ->
    // 1. if 'subjective' && '!isSubjectivePaperUploadEnabled' -> hide
    // 2. if 'R' -> true

    bool shouldShowSolution = hasUnlocked || isSolutionR
        ? true
        : !(isSubjective && !isSubjectivePaperUploadEnabled)
            ? true
            : false;

    // In Android, enabled Solution Container with this logic
    // if hasUnlocked -> enabled
    // if not ->
    // 1. if '!subjective' && 'attemptCount is empty' -> disabled
    // 2. if '!R' && 'attemptCount is empty' -> disabled
    // 3. if 'L'  -> enabled

    bool enabledSolution =
        data.testAttemptCount != 0 && data.testAttemptCount != null;
    // ? hasUnlocked || isSolutionL
    //     ? true
    //     : (!isSubjective && notYetAttempt) ||
    //             (!isSolutionR && notYetAttempt)
    //         ? false
    //         : true
    // : false;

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
          _titleSection(
              playIcon: playIcon, onPlayClick: () {}, color: enabledColor),
          _horizontalDivider(color: enabledColor),
          _mainSection(
              color: enabledColor,
              shouldShowSolution: shouldShowSolution,
              enabledSolution: enabledSolution,
              onAttemptClick: onClickAttempt,
              onSolutionClick: onClickSolution)
        ],
      ),
    );
  }

  Widget _titleSection(
      {required String playIcon,
      required VoidCallback onPlayClick,
      required Color color}) {
    String title =
        data.productContentDisplayName ?? data.productContentDisplayName ?? "";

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

  Widget _mainSection({
    required VoidCallback onAttemptClick,
    required VoidCallback onSolutionClick,
    required Color color,
    required bool shouldShowSolution,
    required bool enabledSolution,
  }) {
    return Column(
      children: [
        IntrinsicHeight(
          child:
              Row(mainAxisAlignment: MainAxisAlignment.spaceAround, children: [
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
        shouldShowSolution
            ? _solutionSection(
                color: color,
                enabledSolution: enabledSolution,
                onSolutionClick: onSolutionClick)
            : const SizedBox(
                height: 0,
              )
      ],
    );
  }

  Widget _solutionSection({
    required Color color,
    required bool enabledSolution,
    required VoidCallback onSolutionClick,
  }) {
    String mark = formatNumberString(data.paperTotalMarks ?? '0');

    // #DEF3FF
    // #F4F6F7

    Color containerColor = enabledSolution
        ? HexColor.fromHex("#F4F6F7")
        : Colors.grey.withOpacity(0.2);

    Color contentColor =
        !enabledSolution ? Colors.grey.withOpacity(0.6) : color;

    return InkWell(
      onTap: enabledSolution ? onSolutionClick : null,
      child: Container(
        color: containerColor,
        child: Column(
          children: [
            _horizontalDivider(color: contentColor),
            const SizedBox(
              height: 2,
            ),
            Row(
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
                            style:
                                PoppinsTextStyle.semiBold(color: contentColor)
                                    .size16(),
                          )
                        ]),
                  ),
                ),
                _specificTestSection(
                    title: "Mark", value: mark, color: contentColor),
                _specificTestSection(
                    title: "Attempt",
                    value: data.testAttemptCount == null
                        ? '0'
                        : data.testAttemptCount.toString(),
                    color: contentColor),
              ],
            ),
          ],
        ),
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
    return Flexible(
      child: MaterialButton(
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
                  style: const PoppinsTextStyle.medium(color: Colors.white)
                      .size12(),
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

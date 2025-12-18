import 'package:intl/intl.dart';
import 'package:mtcomman/models/day.dart';
import 'package:mtcomman/utils/session_manager.dart';
import 'package:mtcomman/utils/utils.dart';

import 'package:mtcomman/helpers/app_common.dart';
import 'package:mtcomman/models/lecture_model.dart';

class LessonLectureItem extends BasePage {
  LectureModel? lesson;
  String type;
  String? selectedDate;
  LessonLectureItem(
      {super.key, required this.lesson, required this.type, this.selectedDate});

  @override
  State<LessonLectureItem> createState() => _LessonLectureItemState();
}

class _LessonLectureItemState extends BaseState<LessonLectureItem> {
  final DateFormat formatterHMMA = DateFormat('h:mm a');
  final DateFormat formatterYYYYMMDD = DateFormat('yyyy-MM-dd');

  @override
  Widget build(BuildContext context) {
    return Container(
      color: lightYellow,
      padding: EdgeInsets.all(20),
      margin: EdgeInsets.all(10),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.center,
        children: [
          Text(
            widget.lesson?.lessonPlan?.lessonPlanDisplayName ?? "",
            style: PoppinsTextStyle.medium(
                    color: widget.type == "Home"
                        ? widget.lesson?.isCancelled == true
                            ? HexColor.fromHex("#501D1D1D")
                            : HexColor.fromHex("#1D1D1D")
                        : HexColor.fromHex("#1D1D1D"))
                .size16(),
          ),
          Text(
            " ${widget.lesson?.subjectName ?? ""}/${widget.lesson?.chapterName ?? ""}",
            style: PoppinsTextStyle.medium(
                    color: widget.type == "Home"
                        ? widget.lesson?.isCancelled == true
                            ? HexColor.fromHex("#50726E52")
                            : HexColor.fromHex("#726E52")
                        : HexColor.fromHex("#726E52"))
                .size12(),
          ),
          if (widget.type != "Home")
            Text(
              widget.lesson?.teacherName ?? "",
              style: PoppinsTextStyle.medium(
                      color: widget.type == "Home"
                          ? widget.lesson?.isCancelled == true
                              ? HexColor.fromHex("#50726E52")
                              : HexColor.fromHex("#726E52")
                          : HexColor.fromHex("#726E52"))
                  .size12(),
            ),
          buildLocationContainer(widget.lesson)
        ],
      ),
    );
  }

  Widget buildLocationContainer(LectureModel? lesson) {
    DateTime? startDate;
    DateTime? endDate;

    try {
      startDate = formatterYYYYMMDD.parse(lesson?.startTime ?? "");
      endDate = formatterYYYYMMDD.parse(lesson?.stopTime ?? "");
    } catch (e) {}

    return Column(
      children: [
        Text(
          SessionManager.instance.userModel.centerName ?? "",
          style: PoppinsTextStyle.medium(
                  color: widget.type == "Home"
                      ? widget.lesson?.isCancelled == true
                          ? HexColor.fromHex("#50726E52")
                          : HexColor.fromHex("#726E52")
                      : HexColor.fromHex("#726E52"))
              .size12(),
        ),
        Row(
          mainAxisSize: MainAxisSize.max,
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            if (startDate != null && endDate != null)
              Text(
                "${formatterHMMA.format(startDate)}-${formatterHMMA.format(endDate)}",
                style: PoppinsTextStyle.medium(
                        color: widget.type == "Home"
                            ? widget.lesson?.isCancelled == true
                                ? HexColor.fromHex("#50726E52")
                                : HexColor.fromHex("#726E52")
                            : HexColor.fromHex("#726E52"))
                    .size12(),
              ),
            SizedBox(
              width: 10,
            ),
            if (widget.type == "Home")
              widget.lesson?.isCancelled == true
                  ? Text(
                      "Cancel",
                      style:
                          const PoppinsTextStyle.medium(color: Colors.redAccent)
                              .size12(),
                    )
                  : setPlanIndicatorColor(widget.lesson?.stopTime ?? "")
          ],
        ),
      ],
    );
  }

  Widget setPlanIndicatorColor(String stopTime) {
    var selectedDate = widget.selectedDate;
    var dateDiff = Utils.compareDate(selectedDate ?? "");
    var isTimeOver = false;
    Utils.isTimeOver(stopTime).then((value) {
      isTimeOver = isTimeOver;
    });

    switch (dateDiff) {
      case 1:
        return Container(height: 7, width: 7, color: Colors.green);

      case 0:
        return Container(
          height: 7,
          width: 7,
          color: stopTime.isEmpty
              ? Colors.green
              : isTimeOver
                  ? Colors.redAccent
                  : Colors.green,
        );

      case -1:
        return Container(height: 7, width: 7, color: Colors.redAccent);

      default:
        return Container(height: 7, width: 7, color: Colors.redAccent);
    }
  }
}

import 'package:mtcomman/models/day.dart';

import 'package:mtcomman/helpers/app_common.dart';

class MonthListItem extends BasePage {
  Day? lessonDate;
  int? selectedIndex = 0;
  int index;
  MonthListItem(
      {super.key,
      required this.lessonDate,
      required this.selectedIndex,
      required this.index});

  @override
  State<MonthListItem> createState() => _MonthListItemState();
}

class _MonthListItemState extends BaseState<MonthListItem> {
  @override
  Widget build(BuildContext context) {
    return Container(
      color: Colors.grey.shade200,
      child: Column(
        children: [
          if (widget.lessonDate?.dayName != null)
            Text(
              "${widget.lessonDate?.dayName}",
              style: const PoppinsTextStyle.medium().size16(),
            ),
          if (widget.lessonDate?.day != null)
            Stack(
              alignment: Alignment.topCenter,
              children: [
                widget.selectedIndex == widget.index
                    ? buildSelectedDate(widget.lessonDate?.day)
                    : buildUnSelectedDate(widget.lessonDate?.day),
                if (widget.lessonDate?.lectureScheduled == false)
                  Positioned(top: 5, child: buildDot())
              ],
            ),
          if (widget.lessonDate?.monthName != null)
            Text(
              "${widget.lessonDate?.monthName}",
              style: PoppinsTextStyle.medium(color: HexColor.fromHex("#195370"))
                  .size16(),
            )
        ],
      ),
    );
  }

  Widget buildSelectedDate(int? date) {
    return Container(
      width: 50,
      height: 50,
      decoration: BoxDecoration(
        color: calendarBackground,
        shape: BoxShape.circle,
      ),
      child: Center(
        child: Text(
          date.toString(),
          style: PoppinsTextStyle.medium(color: Colors.white).size16(),
        ),
      ),
    );
  }

  Widget buildUnSelectedDate(int? date) {
    return Container(
      width: 50,
      height: 50,
      child: Center(
        child: Text(
          date.toString(),
          style: PoppinsTextStyle.medium(color: Colors.grey.shade700).size16(),
        ),
      ),
    );
  }

  Widget buildDot() {
    return Container(
      width: 8,
      height: 8,
      decoration: BoxDecoration(
        color: widget.lessonDate?.isCompleted == true
            ? Colors.redAccent
            : Colors.greenAccent,
        shape: BoxShape.circle,
      ),
    );
  }
}

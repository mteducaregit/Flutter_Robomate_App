import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:intl/intl.dart';
import 'package:mtcomman/models/attandance_summary_model.dart';
import 'package:mtcomman/utils/session_manager.dart';

import '../../bloc/performance_bloc.dart';
import 'package:mtcomman/helpers/app_common.dart';
import 'package:mtcomman/models/lecture_model.dart';
import 'package:mtcomman/utils/utils.dart';

class PerformanceAttendanceContainer extends BasePage {
  List<AttendanceSummaryModel> attendanceList;
  PerformanceAttendanceContainer({super.key, required this.attendanceList});

  @override
  State<PerformanceAttendanceContainer> createState() =>
      _PerformanceAttendanceContainer();
}

class _PerformanceAttendanceContainer
    extends BaseState<PerformanceAttendanceContainer> {
  late PerformanceBloc bloc;

  @override
  void initState() {
    bloc = context.read<PerformanceBloc>();
    super.initState();
  }

  @override
  Widget build(BuildContext context) {
    return BlocBuilder<PerformanceBloc, PerformanceState>(
        bloc: bloc,
        builder: (context, state) {
          return widget.attendanceList.isNotEmpty == true
              ? Container(
                  padding: EdgeInsets.symmetric(vertical: 10, horizontal: 5),
                  child: buildExpandedView(state),
                )
              : Center(
                  child: Text(
                    "No data available for the selected Subject Date range.\nTry again by changing the Subject and/or Date range.",
                    style: const PoppinsTextStyle.medium().size16(),
                  ),
                );
        });
  }

  Widget buildIntro(String text, String color) {
    return Row(
      children: [
        ClipOval(
          child: Material(
            color: HexColor.fromHex(color),
            child: SizedBox(width: 10, height: 10),
          ),
        ),
        hSpace(2.w),
        Text(
          text,
          style:
              PoppinsTextStyle.medium(color: HexColor.fromHex(color)).size16(),
        )
      ],
    );
  }

  Widget buildExpandedView(PerformanceState state) {
    final DateFormat formatYYYYMMDD = DateFormat("yyyy-MM-dd");
    final DateFormat formatDEEE = DateFormat("d EEE");
    final DateFormat formatMMMYYYY = DateFormat("MMM\nyyyy");

    return Expanded(
      child: ListView.builder(
          itemCount: widget.attendanceList.length,
          itemBuilder: (context, parentIndex) {
            return Container(
              color: HexColor.fromHex("#fbf5d6"),
              margin: EdgeInsets.all(10),
              child: Row(
                children: [
                  Expanded(
                    flex: 1,
                    child: Center(
                      child: Container(
                        width: 30,
                        height: 30,
                        child: CircleAvatar(
                          radius: 10,
                          backgroundColor: Colors.white,
                          backgroundImage:
                              const AssetImage("assets/images/circular.png"),
                          child: Center(
                            child: Text(
                              "C",
                              style: const PoppinsTextStyle.medium(
                                      color: Colors.black54)
                                  .size14(),
                            ),
                          ),
                        ),
                      ),
                    ),
                  ),
                  Expanded(
                    flex: 9,
                    child: ExpansionTile(
                      trailing: Text(
                        "+",
                        style: TextStyle(fontFamily: "Robo", fontSize: 15),
                      ),
                      title: Text(
                        formatDEEE.format(formatYYYYMMDD.parse(widget
                                .attendanceList
                                .elementAt(parentIndex)
                                .groupName ??
                            "")),
                        style: PoppinsTextStyle.medium().size14(),
                      ),
                      subtitle: Text(
                          formatMMMYYYY.format(formatYYYYMMDD.parse(widget
                                  .attendanceList
                                  .elementAt(parentIndex)
                                  .groupName ??
                              "")),
                          style: PoppinsTextStyle.medium().size14()),
                      onExpansionChanged: (bool expanded) {
                        if (expanded) {}
                      },
                      children: List.generate(
                          state.attendanceList
                                  ?.elementAt(parentIndex)
                                  .lectureList
                                  ?.length ??
                              0, (index) {
                        return buildExpandedTileChildren(state.attendanceList
                            ?.elementAt(parentIndex)
                            .lectureList
                            ?.elementAt(index));
                      }),
                    ),
                  ),
                ],
              ),
            );
          }),
    );
  }

  Widget buildExpandedTileChildren(LectureModel? lecture) {
    String timeText = '';
    String circleColor = "";
    if (lecture?.inTime?.isNotEmpty == true &&
        lecture?.outTime?.isNotEmpty == true) {
      if (lecture?.feedback?.isNotEmpty == true) {
        timeText = "Attendence : Absent(${lecture?.feedback})";
      } else {
        timeText = "Attendence : Absent";
      }
      circleColor = "#c92430";
    } else {
      if (lecture?.feedback?.isNotEmpty == true) {
        timeText = "Attendence : Absent(${lecture?.feedback})";

        circleColor = "#c92430";
      } else {
        timeText =
            "${Utils.getTimeInFormatKMMA(lecture?.inTime ?? "")} - ${Utils.getTimeInFormatKMMA(lecture?.outTime ?? "")}";
        circleColor = "#36b88b";
      }
    }

    return Container(
      color: HexColor.fromHex("#A6E0E0E0"),
      margin: const EdgeInsets.all(20),
      child: Column(
        children: [
          Text(
            lecture?.lessonPlan?.lessonPlanDisplayName ?? "",
            style: const PoppinsTextStyle.semiBold().size14(),
          ),
          vSpace(2.h),
          Text(
            lecture?.subjectName ?? "",
            style: const PoppinsTextStyle.semiBold().size12(),
          ),
          vSpace(2.h),
          Text(
            lecture?.teacherName ?? "",
            style: const PoppinsTextStyle.semiBold().size12(),
          ),
          vSpace(2.h),
          Text(
            SessionManager.instance.userModel.centerName ?? "",
            style: const PoppinsTextStyle.semiBold().size12(),
          ),
          vSpace(2.h),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceAround,
            children: [
              Text(
                timeText ?? "",
                style: const PoppinsTextStyle.semiBold().size12(),
              ),
              ClipOval(
                child: Material(
                  color: HexColor.fromHex(circleColor), // Button color
                  child: const SizedBox(width: 10, height: 10),
                ),
              )
            ],
          )
        ],
      ),
    );
  }
}

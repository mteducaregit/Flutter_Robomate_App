import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:intl/intl.dart';
import 'package:robomate/bloc/performance_bloc.dart';
import 'package:mtcomman/helpers/app_message.dart';
import 'package:mtcomman/models/day.dart';
import 'package:mtcomman/models/product_content_details_model.dart';
import 'package:mtcomman/utils/enums/sub_scription_type.dart';
import 'package:sprintf/sprintf.dart';

import 'package:mtcomman/bloc/filter_bloc.dart';
import 'package:mtcomman/helpers/app_common.dart';
import '../../klt/features/answers/bloc/answer_bloc.dart';
import '../../klt/features/answers/model/answer_model.dart';
import 'package:mtcomman/models/activity_child_model.dart';
import 'package:mtcomman/models/chapter_model.dart';
import 'package:mtcomman/models/subject_list_model.dart';
import 'package:mtcomman/models/test_model.dart';
import '../../routes/routes.dart';

class PerformanceActiveContainer extends BasePage {
  List<ChapterModel> chapterList;
  SubjectListModel subject;
  PerformanceActiveContainer(
      {super.key, required this.chapterList, required this.subject});

  @override
  State<PerformanceActiveContainer> createState() =>
      _PerformanceActiveContainerState();
}

class _PerformanceActiveContainerState
    extends BaseState<PerformanceActiveContainer> {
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
          return Container(
              padding: const EdgeInsets.symmetric(vertical: 10, horizontal: 5),
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  widget.chapterList.isNotEmpty == true
                      ? Expanded(
                          flex: 9,
                          child: Column(
                            children: [
                              buildSubjectProgress(),
                              hSpace(5.h),
                              Row(
                                children: [
                                  buildIntro("AV Watched", "#32b879"),
                                  hSpace(5.w),
                                  buildIntro("Test Completed", "#178fc8")
                                ],
                              ),
                              hSpace(5.h),
                              buildExpandedView(state)
                            ],
                          ),
                        )
                      : Expanded(
                          flex: 9,
                          child: Text(
                            "No data available for the selected Subject  Date range.\nTry again by changing the Subject and/or Date range.",
                            style: PoppinsTextStyle.medium().size16(),
                          ),
                        ),
                ],
              ));
        });
  }

  Widget buildSubjectProgress() {
    return Row(
      children: [
        Expanded(
          child: LinearProgressIndicator(
            value: ((widget.subject.percentage?.toInt() ?? 0) / 100),
            valueColor: AlwaysStoppedAnimation<Color>(
                HexColor.fromHex("${widget.subject.subjectColor}")),
            color: HexColor.fromHex("${widget.subject.subjectColor}"),
            backgroundColor: Colors.white24,
            semanticsLabel: 'Linear progress indicator',
          ),
        ),
        hSpace(2.w),
        Text("${widget.subject.percentage?.toStringAsFixed(2)} %")
      ],
    );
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
    return Expanded(
      child: ListView.builder(
          itemCount: widget.chapterList.length,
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
                      title: buildExpandedTileHeader(parentIndex),
                      onExpansionChanged: (bool expanded) {
                        if (expanded) {
                          bloc.handleActiveExpansionChanged(widget.chapterList
                              .elementAtOrNull(parentIndex)
                              ?.chapterCode);
                        }
                      },
                      children: List.generate(
                          state.activityChildList?.length ?? 0, (index) {
                        return buildExpandedTileChildren(parentIndex,
                            state.activityChildList?.elementAt(index), index);
                      }),
                    ),
                  ),
                ],
              ),
            );
          }),
    );
  }

  Widget buildExpandedTileHeader(int index) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(widget.chapterList.elementAt(index).chapterDisplayName ?? "A"),
        Row(
          children: [
            Expanded(
              child: LinearProgressIndicator(
                value: ((widget.chapterList
                            .elementAt(index)
                            .avPercentage
                            ?.toDouble() ??
                        0.0) /
                    100),
                valueColor:
                    AlwaysStoppedAnimation<Color>(HexColor.fromHex("#32b879")),
                color: HexColor.fromHex("#32b879"),
                backgroundColor: Colors.grey,
                semanticsLabel: 'Linear progress indicator',
              ),
            ),
            hSpace(2.w),
            Text(widget.chapterList
                    .elementAt(index)
                    .avPercentage
                    ?.toStringAsFixed(2) ??
                "0.0"),
          ],
        ),
        hSpace(2.h),
        Row(
          children: [
            Expanded(
              child: LinearProgressIndicator(
                value: ((widget.chapterList
                            .elementAt(index)
                            .testPercentage
                            ?.toDouble() ??
                        0.0) /
                    100),
                valueColor:
                    AlwaysStoppedAnimation<Color>(HexColor.fromHex("#178fc8")),
                color: HexColor.fromHex("#178fc8"),
                backgroundColor: Colors.grey,
                semanticsLabel: 'Linear progress indicator',
              ),
            ),
            hSpace(2.w),
            Text(
                "${widget.chapterList.elementAt(index).testPercentage?.toDouble() ?? 0.0}"),
          ],
        ),
      ],
    );
  }

  Widget buildExpandedTileChildren(
      int parentIndex, ActivityChildModel? activityChild, int index) {
    return Container(
      width: 100.w,
      color: Colors.white,
      child: Column(
        children: [
          if (index == 0) buildTileChildrenHeader(),
          if (index == 0)
            Divider(
              thickness: 1,
              color: Colors.black87,
            ),
          buildTileChildrenValues(activityChild)
        ],
      ),
    );
  }

  Widget buildTileChildrenHeader() {
    return IntrinsicHeight(
      child: Row(
        children: [
          Expanded(flex: 2, child: SizedBox()),
          VerticalDivider(
            color: HexColor.fromHex("#D27E4F"),
            thickness: 0.5,
          ),
          Expanded(
              flex: 1,
              child: Text(
                "Marks\nObtained",
                style: PoppinsTextStyle.bold(color: Colors.black87).size14(),
              )),
          VerticalDivider(
            color: HexColor.fromHex("#D27E4F"),
            thickness: 1,
          ),
          Expanded(
              flex: 1,
              child: Text(
                "%",
                style: PoppinsTextStyle.bold(color: Colors.black87).size14(),
              )),
        ],
      ),
    );
  }

  Widget buildTileChildrenValues(ActivityChildModel? activityChild) {
    final DateFormat formatDDMMYYYY = DateFormat('dd-MM-yyyy');
    final DateFormat formatYYYYMMDDHHMM = DateFormat('yyyy-MM-dd HH:mm');

    String indicatorText = "C";
    String moduleText = "C";
    String markText = "-";
    bool viewSoluction = false;
    bool testNameVisible = false;
    bool testDateVisible = false;
    bool avDateVisible = false;
    String? testNameText;
    String? testDateText;
    String? avCount, avDate;
    String? lectureViewText;
    String? percentText;

    String? oldModuleName;
    oldModuleName = activityChild?.moduleName;
    String? moduleName = oldModuleName;

    String? TotalMark, ObtainedMark, testResult;
    TotalMark = activityChild?.totalMarks;
    ObtainedMark = activityChild?.obtainedMarks;
    testResult = ObtainedMark ?? "0";

    if (testResult.isNotEmpty == true && ObtainedMark?.isNotEmpty == true) {
      int endIndex = TotalMark?.lastIndexOf(".") ?? -1;
      if (endIndex != -1) {
        TotalMark = TotalMark?.substring(0, endIndex);
      }

      markText = "$testResult/ $TotalMark";
      String testCategoryName = activityChild?.testCategoryName ?? "";
      if (testCategoryName.isNotEmpty &&
          testCategoryName.equalsIgnoreCase("subjective")) {
        viewSoluction = false;
      } else {
        if (pref.productSubscriptionType ==
                SubScriptionType.PRIMIUMPLUS.getValue ||
            pref.productSubscriptionType == SubScriptionType.PRIMIUM.getValue ||
            activityChild?.contentTypeCode.toString().equalsIgnoreCase("01") ==
                true ||
            activityChild?.contentTypeCode.toString().equalsIgnoreCase("02") ==
                true) {
          viewSoluction = true;
        } else {
          if (activityChild?.testSolutionStatus != null ||
              activityChild?.testSolutionStatus
                      .toString()
                      .equalsIgnoreCase("L") ==
                  true) {
            viewSoluction = true;
          } else {
            viewSoluction = false;
          }
        }
      }
    }

    if (activityChild?.avLectureCount?.isNotEmpty == true) {
      avCount = "AV Lecture Views : ${activityChild?.avLectureCount}";
      avDate = activityChild?.avDate;
    }

    String? oldTestName = activityChild?.testName;
    if (oldTestName?.isNotEmpty == true) {
      testNameText = oldTestName!.replaceAll("_", " ");
      testNameVisible = true;
      if (activityChild?.testDate?.isNotEmpty == true) {
        try {
          testDateVisible = true;
          testDateText = formatDDMMYYYY
              .format(formatYYYYMMDDHHMM.parse(activityChild!.testDate!));
        } catch (e) {
          testDateText = "Invalid Date";
        }
      }
    }
    /*  if (ObtainedMark?.isNotEmpty == true && TotalMark?.isNotEmpty == true) {
      String oldTestName = activityChild?.testName ?? "";
      if (oldTestName.isNotEmpty) {
        String testName = oldTestName;
        if (oldTestName.contains("_")) {
          testName = oldTestName.replaceAll("_", " ");
        }
        testNameText = testName;
        testNameVisible = true;
        if (activityChild?.testDate?.isNotEmpty == true) {
          testDateVisible = true;
          String? date = activityChild?.testDate;
          try {
            testDateText =
                formatDDMMYYYY.format(formatYYYYMMDDHHMM.parse(date ?? "0"));
          } catch (e) {}
        }
      } else {
        testNameVisible = false;
        testDateVisible = false;
      }
    }*/

    lectureViewText = avCount;
    if (avDate?.isNotEmpty == true) {
      try {
        avDateVisible = true;
        avDate = formatDDMMYYYY.format(formatYYYYMMDDHHMM.parse(avDate ?? ""));
      } catch (e) {}
    } else {
      avDateVisible = false;
    }

    String? percent = activityChild?.activityPercentage;
    if (percent?.isEmpty == true) {
      percentText = "-";
    } else {
      percentText = percent;
    }

    if (oldModuleName.toString().contains("_")) {
      moduleName = oldModuleName?.replaceAll("_", "");
    }

    if (activityChild?.contentTypeCode.toString().equalsIgnoreCase('01') ==
            true ||
        activityChild?.contentTypeCode.toString().equalsIgnoreCase('02') ==
            true) {
      indicatorText = "M";
      moduleText = sprintf("Module Test: %1\$s", [moduleName]);
    }
    if (activityChild?.contentTypeCode.toString().equalsIgnoreCase('04') ==
        true) {
      indicatorText = "L";
      moduleText = sprintf("Lecture Test: %1\$s", [moduleName]);
    }
    if (activityChild?.contentTypeCode.toString().equalsIgnoreCase('05') ==
            true ||
        activityChild?.contentTypeCode.toString().equalsIgnoreCase('06') ==
            true) {
      indicatorText = "C";
      moduleText = sprintf("Chapter Test: %1\$s", [moduleName]);
    }

    return InkWell(
      onTap: () {
        handleViewSoluction(
            activityChild, TotalMark, moduleName, viewSoluction);
      },
      child: IntrinsicHeight(
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Expanded(
                flex: 2,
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
                                indicatorText,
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
                      flex: 3,
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Container(
                            child: Text(
                              moduleText,
                              style: const PoppinsTextStyle.semiBold(
                                      color: Colors.black54)
                                  .size12(),
                            ),
                          ),
                          if (testNameVisible == true)
                            Text(
                              testNameText ?? "",
                              style: const PoppinsTextStyle.semiBold(
                                      color: Colors.blueAccent)
                                  .size12(),
                            ),
                          if (testDateVisible == true)
                            Text(
                              testDateText ?? "",
                              style: const PoppinsTextStyle.semiBold(
                                      color: Colors.grey)
                                  .size12(),
                            ),
                          Text(
                            lectureViewText ?? "",
                            style: const PoppinsTextStyle.semiBold(
                                    color: Colors.blueAccent)
                                .size12(),
                          ),
                          if (avDateVisible == true)
                            Text(
                              avDate ?? "",
                              style: const PoppinsTextStyle.semiBold(
                                      color: Colors.grey)
                                  .size12(),
                            ),
                        ],
                      ),
                    )
                  ],
                )),
            VerticalDivider(
              color: HexColor.fromHex("#D27E4F"),
              thickness: 0.5,
            ),
            Expanded(
                flex: 1,
                child: Column(
                  children: [
                    Text(
                      markText,
                      style:
                          PoppinsTextStyle.bold(color: Colors.black87).size14(),
                    ),
                    if (viewSoluction == true)
                      Row(
                        children: [
                          const Text(
                            "Š",
                            style: TextStyle(fontFamily: "Robo"),
                          ),
                          Expanded(
                            child: Text(
                              "Test Details",
                              style:
                                  PoppinsTextStyle.bold(color: Colors.black87)
                                      .size14(),
                            ),
                          ),
                        ],
                      )
                  ],
                )),
            VerticalDivider(
              color: HexColor.fromHex("#D27E4F"),
              thickness: 1,
            ),
            Expanded(
                flex: 1,
                child: Text(
                  percentText ?? "-",
                  style: const PoppinsTextStyle.bold(color: Colors.black87)
                      .size14(),
                )),
          ],
        ),
      ),
    );
  }

  Future<void> handleViewSoluction(ActivityChildModel? activityChild,
      String? totalMark, String? moduleName, bool viewSoluction) async {
    if (viewSoluction) {
      if (totalMark?.isNotEmpty == true) {
        if (activityChild?.testCode?.isNotEmpty == true) {
          await bloc
              .handleViewSoluction(activityChild, totalMark)
              .then((model) async {
            if (model != null) {
              TestModel? test = await bloc.getTestCodeWiseTestList(model);

              if (!isEmpty(test?.paperQuestionCode)) {
                if (model.testAttemptCount != null &&
                    model.testAttemptCount != 0) {
                  goToTestDisplayScreen(model, test);
                } else {
                  AppMessage.errorMessage(
                      "Hi, you have not attempted the Test. Please attempt the test and then view the solution.");
                }
              } else {
                AppMessage.errorMessage(
                    "Hi, you have not attempted the Test. Please attempt the test and then view the solution.");
              }
            }
          });
        } else {
          AppMessage.errorMessage("Test details not available.");
        }
      }
    }
  }

  void goToTestDisplayScreen(
      ProductContentDetailModel? model, TestModel? test) {
    KTAnswerModel answerModel = KTAnswerModel.wrapFromChapter(
        test: test ?? TestModel(),
        product: model ?? ProductContentDetailModel());

    BlocProvider.of<KTAnswerBloc>(context).add(
      KTAnswerSetDataEvent(model: answerModel),
    );

    Navigator.of(context).pushNamed(Routes.testAnswersScreen, arguments: null);
  }
}

import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:intl/intl.dart';
import 'package:robomate/bloc/solution_popup_bloc.dart';
import 'package:robomate/bloc/subject_details/dynamic_test_welcome_bloc.dart';
import 'package:robomate/helpers/app_common.dart';
import 'package:robomate/helpers/app_message.dart';
import 'package:robomate/klt/core/bloc/test_blocs.dart';
import 'package:robomate/ui/widgets/solution_popup_menu_container.dart';
import 'package:sprintf/sprintf.dart';
import '../../models/dynamic_test_tile_model.dart';

class DynamicTestListItemContainer extends BasePage {
  TestTileModel? testTile;
  List<TestTileModel> testList;
  DynamicTestListItemContainer(
      {Key? key, required this.testTile, required this.testList})
      : super(key: key);

  @override
  State<DynamicTestListItemContainer> createState() =>
      _DynamicTestListItemContainer();
}

class _DynamicTestListItemContainer
    extends BaseState<DynamicTestListItemContainer> {
  final DateTime now = DateTime.now();
  final DateFormat formateYYYYMMDDHHMMSS = DateFormat('yyyy-MM-ddTHH:mm:ss');

  bool visibleTextStatus = false;
  bool visibleSubmitNow = false;
  late SolutionPopUpBloc bloc;
  late DynamicTestWelcomeBloc dyWelcomeBloc;

  String testStatusText = "";
  String testStatusColor = "#327EB3";
  double containerAlpha = 1;

  initData() {
    if (widget.testTile?.testStatus?.isNotEmpty == true) {
      visibleTextStatus = true;
      if (widget.testTile?.isShowQuestionInSinglePage == true &&
          !(widget.testTile?.isShowEOMR == true)) {
        visibleTextStatus = false;
      } else {
        visibleTextStatus = true;
        if (widget.testTile?.testStatus?.equalsIgnoreCase("started") == true) {
          testStatusText = "Status: Test started";
          testStatusColor = "#CE7B17";
          visibleSubmitNow = false;
        } else if (widget.testTile?.testStatus?.equalsIgnoreCase("finished") ==
            true) {
          testStatusText = "Status: Test finished but not submitted";
          testStatusColor = "#E24F53";
          visibleSubmitNow = true;
        } else if (widget.testTile?.testStatus?.equalsIgnoreCase("submitted") ==
            true) {
          testStatusText = "Status: Test submitted";
          testStatusColor = "#4DAC4A";
          visibleSubmitNow = false;
        }
      }
    } else {
      visibleTextStatus = false;
    }

    try {
      if ((formateYYYYMMDDHHMMSS
          .parse(widget.testTile?.testAssignSEndDate ?? now.toString())
          .isBefore(now))) {
        containerAlpha = 0.5;
        if (widget.testTile?.testStatus?.equalsIgnoreCase("finished") == true) {
          testStatusText = "Status: Test finished but not submitted";
          testStatusColor = "#E24F53";
          visibleSubmitNow = true;
          visibleTextStatus = true;
        } else if (widget.testTile?.testStatus?.equalsIgnoreCase("started") ==
            true) {
          testStatusText = "Status: Test started";
          testStatusColor = "#CE7B17";
          visibleSubmitNow = true;
          visibleTextStatus = true;
        } else {
          testStatusText = "Test maximum attempt limit reached.";
          testStatusColor = "#E24F53";
          visibleSubmitNow = false;
          visibleTextStatus = true;
        }
      } else {
        if ((widget.testTile?.noOfAttempts ?? 0 > 0) == true &&
            (widget.testTile?.lastAttemptNumber ??
                    0 >= (widget.testTile?.noOfAttempts ?? 0)) ==
                true) {
          containerAlpha = 0.5;
          if (widget.testTile?.testStatus?.equalsIgnoreCase("finished") ==
              true) {
            testStatusText = "Status: Test finished but not submitted";
            testStatusColor = "#E24F53";
            visibleSubmitNow = true;
            visibleTextStatus = true;
          } else if (widget.testTile?.testStatus?.equalsIgnoreCase("started") ==
              true) {
            containerAlpha = 1;
            testStatusText = "Status: Test started";
            testStatusColor = "#CE7B17";
            visibleSubmitNow = false;
            visibleTextStatus = true;
          } else {
            testStatusText = "Test maximum attempt limit reached.";
            testStatusColor = "#E24F53";
            visibleSubmitNow = false;
            visibleTextStatus = true;
          }
        } else {
          containerAlpha = 1;
        }
      }
    } catch (e) {}
  }

  @override
  void initState() {
    bloc = context.read<SolutionPopUpBloc>();
    dyWelcomeBloc=context.read<DynamicTestWelcomeBloc>();
    bloc.context = context;
    bloc.refresh(widget.testList);
    initData();
    super.initState();
  }

  @override
  Widget build(BuildContext context) {
    return Container(
      margin: const EdgeInsets.all(15),
      padding: const EdgeInsets.all(5),
      decoration: BoxDecoration(
          border: Border.all(
            width: 1,
          ),
          borderRadius: BorderRadius.circular(15)),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          buildTestData(widget.testTile),
          buildPlayContainer(widget.testTile)
        ],
      ),
    );
  }

  Widget buildTestData(TestTileModel? testTile) {
    return Container(
      width: 75.w,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            testTile?.testName ?? "N/A",
            style: PoppinsTextStyle.medium().size14(),
            maxLines: 2,
          ),
          SizedBox(
            height: 10,
          ),
          Text(testTile?.categoryName ?? "N/A",
              style: PoppinsTextStyle.medium().size14()),
          SizedBox(
            height: 10,
          ),
          buildTestStatusContainer(testTile),
          buildStartDateToEndDate(testTile),
          buildQMAContainer(testTile)
        ],
      ),
    );
  }

  Widget buildPlayContainer(TestTileModel? testTile) {
    return Container(
        width: 5.w,
        height: 150,
        margin: EdgeInsets.only(right: 15),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          mainAxisSize: MainAxisSize.max,
          children: [
            InkWell(
                onTap: () {
                  handlePlayContainer(testTile);
                },
                child: Text(
                  "Đ",
                  style: TextStyle(fontFamily: "Robo", fontSize: 30),
                )),
            InkWell(
                onTap: () {
                  handleMenuContainer(testTile);
                },
                child: Text(
                  "į",
                  style: TextStyle(
                      fontFamily: "Robo", color: HexColor.fromHex("#668DAD")),
                )),
          ],
        ));
  }

  Widget buildTestStatusContainer(TestTileModel? testTile) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        if (visibleTextStatus)
          Text(
            "${testStatusText}",
            style: PoppinsTextStyle.medium(
                    color: HexColor.fromHex(testStatusColor))
                .size14(),
          ),
        if (visibleSubmitNow)
          InkWell(
            onTap: () {
              handleSubmitClick(testTile);
            },
            child: Text(
              "Submit Now",
              style: PoppinsTextStyle.medium(color: Colors.redAccent).size14(),
            ),
          )
      ],
    );
  }

  Widget buildStartDateToEndDate(TestTileModel? testTile) {
    return Row(
      children: [
        Text(
          "From : ${testTile?.startDate}\n${testTile?.startTime}",
          style: PoppinsTextStyle.medium(color: Colors.blueAccent).size14(),
        ),
        SizedBox(width: 10),
        Text(
          "To : ${testTile?.endDate}\n${testTile?.endTime}",
          style: PoppinsTextStyle.medium(color: Colors.blueAccent).size14(),
        ),
      ],
    );
  }

  Widget buildQMAContainer(TestTileModel? testTile) {
    int totalTestAttemptCount = testTile?.noOfAttempts ?? 0;
    int testAttemptedCount = testTile?.lastAttemptNumber ?? 0;
    if (totalTestAttemptCount > 0 &&
        testAttemptedCount > totalTestAttemptCount) {
      testAttemptedCount = totalTestAttemptCount;
    }

    String noOfAttempt = totalTestAttemptCount.toString();
    if (totalTestAttemptCount == 0) {
      noOfAttempt = "∞";
    }
    return IntrinsicHeight(
      child: Row(
        children: [
          Expanded(
              child: buildTestDetailColumn(
                  title: "Total\nQuestions",
                  value: testTile?.paperTotalQuestion ?? 0)),
          const VerticalDivider(
            width: 1,
          ),
          Expanded(
              child: buildTestDetailColumn(
                  title: "Max.Marks", value: testTile?.paperTotalMarks ?? 0)),
          const VerticalDivider(
            width: 1,
          ),
          Expanded(
              child: buildTestDetailColumn(
                  title: "ATT/Max.ATT",
                  value: "${testAttemptedCount}/${noOfAttempt}"))
        ],
      ),
    );
  }

  Widget buildTestDetailColumn({title, value}) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.center,
      children: [
        Padding(
          padding: const EdgeInsets.all(8.0),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.spaceAround,
            children: [
              Text(
                title,
                style: const PoppinsTextStyle.bold().size14(),
              ),
              Text(value, style: const PoppinsTextStyle.medium().size14()),
            ],
          ),
        ),
      ],
    );
  }

  void handleMenuContainer(TestTileModel? testTile) {
    showPopupMenu(context, testTile);
  }

  Future<void> showPopupMenu(
      BuildContext context, TestTileModel? testTile) async {
    final RenderBox button = context.findRenderObject() as RenderBox;
    final Offset buttonPosition = button.localToGlobal(Offset.zero);

    final RelativeRect position = RelativeRect.fromLTRB(
      buttonPosition.dx + button.size.width, // Right
      (buttonPosition.dy + button.size.height) - 30, // Bottom
      buttonPosition.dx + button.size.width,
      buttonPosition.dy + button.size.height,
    );
    SolutionPopupMenuContainer(
            testTile: testTile, context: context, position: position)
        .showMenuItem();
  }

  Future<void> handlePlayContainer(TestTileModel? testTile) async{
    try {
      var date = formateYYYYMMDDHHMMSS
          .parse(testTile?.testAssignSEndDate ?? DateTime.now().toString());

      if (date.isBefore(now)) {
        AppMessage.errorMessage(sprintf("This test has expired on %1\$s",
            ["${testTile?.endDate} ${testTile?.endTime}"]));
      } else {
        if ((testTile?.noOfAttempts ?? 0) > 0 &&
            ((testTile?.lastAttemptNumber ?? 0) >=
                (testTile?.noOfAttempts ?? 0))) {
          if (testTile?.testStatus == "started") {
            if (isConnectionAvailable == true) {
           await bloc.onTestClick(testTile);
            } else {
              AppMessage.errorMessage("Internet connection unavailable.");
            }
          } else {
            AppMessage.errorMessage("Test maximum attempt limit reached.");
          }
        } else {
          if (isConnectionAvailable == true) {
            await  bloc.onTestClick(testTile);
          } else {
            AppMessage.errorMessage("Internet connection unavailable.");
          }
        }
      }
    } catch (e) {}
  }

  void handleSubmitClick(TestTileModel? testTile) {
    if (isConnectionAvailable == true) {
      bloc.submitFinishedTest(testTile, false);
    } else {
      AppMessage.errorMessage("Internet connection unavailable.");
    }
  }
}

import 'package:intl/intl.dart';
import 'package:robomate/helpers/app_common.dart';
import 'package:robomate/utils/session_manager.dart';
import 'package:sprintf/sprintf.dart';

import '../../bloc/subject_details/video_play_bloc.dart';
import '../../helpers/app_message.dart';
import '../../models/product_content_details_model.dart';
import '../../models/product_model.dart';
import '../../routes/routes.dart';
import '../../storage/app_shared_pref.dart';
import '../../utils/enums/sub_scription_type.dart';
import '../../utils/listener/test_display_click_listener.dart';

/// This container screen used in VideoPlayScreen
class TestItemContainer extends BasePage {
  final ProductContentDetailModel? lectureTest;
  final TestDisplayClickListener listener;

  const TestItemContainer(
      {Key? key, required this.lectureTest, required this.listener})
      : super(key: key);

  @override
  State<TestItemContainer> createState() => _TestItemContainer();
}

class _TestItemContainer extends BaseState<TestItemContainer> {
  Color? subjectColor = HexColor.fromHex("#478fcc");
  final VideoPlayBloc _bloc = VideoPlayBloc();
  bool? isUnLock = AppSharedPref.instance.keyUnlockContentUserProduct;
  bool testSolutionIsLock = false;
  bool testLimit = false;
  String? testLimitText = "";
  String? totalMark = "0";
  String playIcon = "";

  initData() {
    // total mark
    totalMark = widget.lectureTest?.paperTotalMarks ?? "0";

    // test icon
    if (widget.lectureTest?.testAttemptCount == null ||
        widget.lectureTest?.testAttemptCount == "0") {
      playIcon = ">";
    } else {
      playIcon = "8";
    }

    // unlock
    if (isUnLock ??
        false ||
            pref.productSubscriptionType
                .toString()
                .equalsIgnoreCase(SubScriptionType.PRIMIUMPLUS.getStringName)) {
      if (isUnLock ?? false) {
        //

        testSolutionIsLock = true;
      } else {
        // unlocking solution only
        if (widget.lectureTest?.testCategoryName != null) {
          if (widget.lectureTest!.testCategoryName
              .toString()
              .equalsIgnoreCase("subjective")) {
            bool isSubjectivePaperUploadEnabled = false;
            if (pref.keyConfigSubjectivePaperUploadShow?.isNotEmpty ?? false) {
              isSubjectivePaperUploadEnabled = true;
            } else {
              isSubjectivePaperUploadEnabled = false;
            }
            if (!isSubjectivePaperUploadEnabled) {
              testSolutionIsLock = false;
            }
          } else if (widget.lectureTest!.solutionStatus
              .toString()
              .equalsIgnoreCase("R")) {
            //
            testSolutionIsLock = true;
          } else {
            if (widget.lectureTest?.testAttemptCount != 0) {
              testSolutionIsLock = true;
            } else if (widget.lectureTest!.solutionStatus
                .toString()
                .equalsIgnoreCase("L")) {
              testSolutionIsLock = false;
            } else if (widget.lectureTest!.testAttemptCount != null &&
                widget.lectureTest!.contentTypeCode
                    .toString()
                    .equalsIgnoreCase("02")) {
              testSolutionIsLock = true;
            }
          }
        } else {
          testSolutionIsLock = false;
        }

        if (SessionManager.instance.selectedProduct.isOnline ?? false) {
          var startValidityType = pref.courseValidityFilter;
          if (startValidityType.toString().equalsIgnoreCase("v")) {
            testLimit = true;
            var limit = pref.userTestCount;
            testLimitText = sprintf("Trial left: %1\$s", [limit]);
          } else {
            testLimit = false;
          }
        } else {
          testLimit = false;
        }
      }
    } else {}
    int selected = 0;
  }

  @override
  void initState() {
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
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          buildHeaderContainer(),
          const Divider(
            height: 0.5,
          ),
          buildMainContainer()
        ],
      ),
    );
  }

  Widget buildHeaderContainer() {
    return Container(
        padding: const EdgeInsets.all(5),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Expanded(
              child: Text(
                "${widget.lectureTest?.productContentDisplayName}",
                maxLines: 2,
                overflow: TextOverflow.ellipsis,
                style: const PoppinsTextStyle.bold().size14(),
              ),
            ),
            InkWell(
              onTap: () => handlePlayButton(),
              child: Padding(
                padding: const EdgeInsets.all(16.0),
                child: Text(
                  playIcon,
                  style: const TextStyle(
                      fontFamily: "Robo", color: Colors.black54),
                ),
              ),
            )
          ],
        ));
  }

  Widget buildMainContainer() {
    return  Column(
        children: [
          buildTestDetailsRow(),
          testSolutionIsLock
              ? buildSolutionContainer()
              : const SizedBox(
                  height: 0,
                )
        ],
      );
  }

  Widget buildTestDetailsRow() {
    return IntrinsicHeight(
      child: Row(mainAxisAlignment: MainAxisAlignment.spaceAround, children: [
        buildTestDetailColumn(
            title: "Duration",
            value:
                "${widget.lectureTest?.dimension3Value}  ${widget.lectureTest?.dimension3Unit}"),
        const VerticalDivider(
          width: 1,
        ),
        buildTestDetailColumn(
            title: "Type", value: widget.lectureTest?.testCategoryName),
        const VerticalDivider(
          width: 1,
        ),
        buildTestDetailColumn(
            title: widget.lectureTest?.dimension2,
            value: widget.lectureTest?.dimension2Value),
        const VerticalDivider(
          width: 1,
        ),
        buildAttemptButton()
      ]),
    );
  }

  Widget buildAttemptButton() {
    return Expanded(
      child: MaterialButton(
        onPressed: () {
          containerTapHandle();
        },
        color: HexColor.fromHex("#4E9975"),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Text.rich(
              overflow: TextOverflow.ellipsis,
              TextSpan(
                  text: 'Attempt',
                  style: const TextStyle(
                    fontFamily: "OpenSans",
                    color: Colors.white,
                  ) //const PoppinsTextStyle.medium(color: Colors.white)
                      .size14(),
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
            testLimit
                ? SizedBox(
                    width: 50,
                    child: Text(
                      testLimitText ?? "",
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

  Widget buildTestDetailColumn({title,value}) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.center,
      children: [
        Padding(
          padding: const EdgeInsets.all(8.0),
          child: Column(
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

  void popupSubscriptionExpired() {
    final DateTime now = DateTime.now();
    final DateFormat formatter = DateFormat('yyyy-MM-dd');
    final DateFormat formateDDMMMMYYYY = DateFormat("dd-MMMM-yyyy");
    String? title = "MySubscription";
    String? content1;
    String? content2 = "Please renew your subscription to access the course.";
    String? iconText = "x";
    String? content3;
    String? buttonText = "Renew";
    if (pref.courseValidityFilter != null &&
        pref.courseValidityFilter.toString().equalsIgnoreCase("D")) {
      if (pref.productStartDate != null && pref.productEndDate != null) {
        try {
          var startDate = formatter.parse(pref.productStartDate.toString());
          var endDate = formatter.parse(pref.productEndDate.toString());

          content1 =
              "Your current subscription has expired on ${formateDDMMMMYYYY.format(endDate)}";
          content3 = "Subscribed on: ${formateDDMMMMYYYY.format(startDate)}";
        } catch (e) {}
      } else {
        content1 = "Your current subscription has expired.";
      }
    } else {
      content1 = "Your trial videos and tests have expired.";
    }
    AppMessage.showMySubscriptionAlertDialog(
      context,
      title: title,
      content1: content1,
      content2: content2,
      content3: content3,
      buttonText: buttonText,
      iconText: iconText,
      onPositivePressed: handleRenewButton,
    );
  }

  void handleRenewButton() {
    checkAndOpenStorePage(SessionManager.instance.selectedProduct);
  }

  checkAndOpenStorePage(ProductModel? selectedProduct) {
    final appConfig = pref.appConfiguration;
    String? token = pref.token;
    String? url = '';
    if (appConfig?.config?.storeUrl?.isNotEmpty == true) {
      url = sprintf(appConfig!.config!.storeUrl.toString(),
          [token, selectedProduct?.courseCode]);
    } else {
      url = sprintf(
          "http://roboestore.robomateplus.com/default.aspx?Token=%1\$s&CI=%2\$s",
          [token, selectedProduct?.courseCode]);
    }
    goToStorePage(url);
  }

  void goToStorePage(String? url) {
    Navigator.of(context)
        .pushNamed(Routes.appStoreScreen, arguments: {'url': url});
  }

  Widget buildSolutionContainer() {
    return InkWell(
      onTap: ()
      {
        widget.listener.testClick(widget.lectureTest, false);
      },
      child: Container(
        color: HexColor.fromHex("#DEF3FF"),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.spaceAround,
          children: [
            Container(
              margin: const EdgeInsets.all(10),
              child: Text.rich(
                TextSpan(
                    text: '#',
                    style:
                        const PoppinsTextStyle.semiBold(color: Colors.blueAccent)
                            .size16(),
                    children: <InlineSpan>[
                      TextSpan(
                        text: 'View Solution',
                        style:
                            const PoppinsTextStyle.semiBold(color: Colors.black54)
                                .size16(),
                      )
                    ]),
              ),
            ),
            buildTestDetailColumn(title: "Mark", value: totalMark),
            buildTestDetailColumn(
                title: "Attempt",
                value: (int.tryParse(widget.lectureTest?.testAttemptCount.toString()??"0") ?? "0").toString()),
          ],
        ),
      ),
    );
  }

  void containerTapHandle() {
    if (SessionManager.instance.selectedProduct.isOnline ?? false) {
      var startValidityType = pref.courseValidityFilter;
      if (startValidityType.toString().equalsIgnoreCase("v")) {
        testLimit = true;
        var limit = pref.userTestCount;
        if (limit == 0) {
          testLimitText = sprintf("Trial left: %1\$s", [limit]);
          popupSubscriptionExpired();
        } else {
          testLimitText = sprintf("Trial left: %1\$s", [limit]);
          widget.listener.testClick(widget.lectureTest, true);
        }
      } else {
        testLimit = false;
        widget.listener.testClick(widget.lectureTest, true);
      }
    } else {
      testLimit = false;
      widget.listener.testClick(widget.lectureTest, true);
    }
  }

  void handlePlayButton() {
    setState(() {
      if (!testSolutionIsLock) {
        testSolutionIsLock = true;
      }
    });
  }
}

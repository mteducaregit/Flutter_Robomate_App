import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:robomate/bloc/subject_details/course_bloc.dart';
import 'package:robomate/helpers/app_common.dart';
import 'package:robomate/models/chapter_model.dart';
import 'package:robomate/models/chapter_module_model.dart';
import 'package:robomate/utils/session_manager.dart';

import '../../bloc/subject_details/video_play_bloc.dart';
import '../../helpers/app_message.dart';
import '../../models/product_content_details_model.dart';
import '../../routes/routes.dart';
import '../../storage/app_shared_pref.dart';
import '../../utils/enums/sub_scription_type.dart';

/// This container screen used in VideoPlayScreen
class TestItemContainer extends BasePage {
  final ProductContentDetailModel? lectureTest;

  const TestItemContainer({Key? key, required this.lectureTest})
      : super(key: key);

  @override
  State<TestItemContainer> createState() => _TestItemContainer();
}

class _TestItemContainer extends BaseState<TestItemContainer> {
  Color? subjectColor = HexColor.fromHex("#478fcc");
  final VideoPlayBloc _bloc = VideoPlayBloc();
  bool? isLock = AppSharedPref.instance.keyUnlockContentUserProduct;
  bool testSolutionIsLock = false;

  initData() {
    if (isLock ??
        false ||
            pref.productSubscriptionType
                .toString()
                .equalsIgnoreCase(SubScriptionType.PRIMIUMPLUS.getStringName)) {
      if (isLock ?? false) {
        //

        testSolutionIsLock = true;
      } else {
        //
        if (widget.lectureTest?.testCategoryName != null) {
          if (widget.lectureTest!.testCategoryName
              .toString()
              .equalsIgnoreCase("subjective")) {
            testSolutionIsLock = false;
          } else {
            //
          }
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
      margin: new EdgeInsets.all(15),
      padding: EdgeInsets.all(5),
      decoration: BoxDecoration(
        border: Border.all(
          width: 1,
        ),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
              padding: const EdgeInsets.all(15),
              child: Text(
                "${widget.lectureTest?.productContentDisplayName}",
                style: PoppinsTextStyle.medium().size14(),
              )),
          const Divider(
            height: 0.5,
          ),
          buildTestDetailsRow()
        ],
      ),
    );
  }

  Widget buildTestDetailsRow() {
    return Row(mainAxisAlignment: MainAxisAlignment.spaceAround, children: [
      buildTestDetailColumn(title: "Duration", value: ""),
      buildTestDetailColumn(
          title: "Type", value: widget.lectureTest?.contentTypeName),
      buildTestDetailColumn(title: "Question", value: ""),
      MaterialButton(
        onPressed: () {},
        color: HexColor.fromHex("#4E9975"),
        child: const Row(
          children: [
            Text("Attampt"),
          ],
        ),
      )
    ]);
  }

  Widget buildTestDetailColumn({title, value}) {
    return IntrinsicHeight(
      child: Row(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Padding(
            padding: const EdgeInsets.all(8.0),
            child: Column(
              children: [
                Text(
                  title,
                  style: PoppinsTextStyle.semiBold().size14(),
                ),
                Text(value, style: PoppinsTextStyle.medium().size14()),
              ],
            ),
          ),
          VerticalDivider(
            width: 1,
          ),
        ],
      ),
    );
  }
}

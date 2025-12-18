import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:intl/intl.dart';
import 'package:mtcomman/helpers/app_common.dart';
import 'package:mtcomman/utils/session_manager.dart';
import 'package:sprintf/sprintf.dart';

import '../../bloc/home_bloc.dart';
import 'package:mtcomman/helpers/app_message.dart';
import 'package:mtcomman/models/product_model.dart';
import 'package:mtcomman/models/subject_list_model.dart';
import '../../routes/routes.dart';
import 'package:mtcomman/utils/utils.dart';

class SubjectListItem extends BasePage {
  SubjectListModel? subject;
  VoidCallback subjectTap;

  SubjectListItem({Key? key, required this.subject, required this.subjectTap}) : super(key: key);

  @override
  State<SubjectListItem> createState() => _SubjectListItem();
}

class _SubjectListItem extends BaseState<SubjectListItem> {
  Color? subjectColor = HexColor.fromHex("#478fcc");


  @override
  Widget build(BuildContext context) {
    subjectColor = HexColor.fromHex(widget.subject?.subjectColor ?? "#478fcc");
    final percentage = widget.subject?.percentage ?? 0.0;
    final percentageText = percentage.toStringAsFixed(1);
    return Container(
      height: 20.h,
      width: context.deviceType==ScreenType.tablet ?20.w: 28.w,
      margin: const EdgeInsets.symmetric(horizontal: 10),
      child: GestureDetector(
        onTap: () =>{
      widget.subjectTap()
        },
        child: Stack(
          children: [
            Column(
              children: [
                Text(
                  widget.subject?.subjectIconText?.isNotEmpty == true
                      ? widget.subject!.subjectIconText.toString()
                      : "±",
                  style: TextStyle(
                    fontFamily: 'Robo',
                    fontSize: 50,
                    color: subjectColor,
                  ),
                ),
                Text(
                  "${widget.subject?.subjectName?.replaceAll("_", "")}",
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                  style: const TextStyle(
                          fontFamily: "OpenSans-Regular",
                          color: Colors
                              .black) //const PoppinsTextStyle.medium(color: Colors.black)
                      .size15(),
                ),
                SizedBox(
                  height: 3.h,
                  width: 22.w,
                  child: Row(
                    children: [
                      Expanded(
                        child: LinearProgressIndicator(
                          value: 0,
                          valueColor: const AlwaysStoppedAnimation<Color>(
                              Colors.lightBlueAccent),
                          color: Colors.grey,
                          backgroundColor: Colors.grey.shade100,
                          semanticsLabel: 'progress indicator',
                        ),
                      ),
                      hSpace(1.w),
                      Text(
                        "$percentageText %",
                        style: const PoppinsTextStyle.medium(color: Colors.grey)
                            .size14(),
                      )
                    ],
                  ),
                ),
              ],
            ),
            widget.subject?.isNew != null && widget.subject?.isNew == "1"
                ? Positioned.fill(
                    top: 0,
                    left: 0,
                    child: Text(widget.subject?.isNew ?? "±",
                        style: TextStyle(
                            fontFamily: 'Robo',
                            fontSize: 20,
                            color: HexColor.fromHex("#f42c44"))),
                  )
                : const SizedBox(),
          ],
        ),
      ),
    );
  }


}

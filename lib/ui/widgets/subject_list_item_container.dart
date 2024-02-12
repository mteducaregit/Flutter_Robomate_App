import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:robomate/helpers/app_common.dart';

import '../../bloc/home_bloc.dart';
import '../../models/subject_list_model.dart';
import '../../routes/routes.dart';

class SubjectListItem extends BasePage {
  SubjectListModel? subject;
  SubjectListItem({Key? key, required this.subject}) : super(key: key);

  @override
  State<SubjectListItem> createState() => _SubjectListItem();
}

class _SubjectListItem extends BaseState<SubjectListItem> {
  Color? subjectColor = HexColor.fromHex("#478fcc");
  @override
  void initState() {
    super.initState();
  }

  @override
  Widget build(BuildContext context) {
    subjectColor = HexColor.fromHex(widget.subject?.subjectColor ?? "#478fcc");
    return Container(
      height: 17.h,
      width: 20.w,
      margin: EdgeInsets.symmetric(horizontal: 10),
      child: InkWell(
        onTap: goToSubjectDetailsScreen,
        child: Stack(
          children: [
            Column(
              children: [
                widget.subject?.subjectIconText != null
                    ? Text(
                        widget.subject!.subjectIconText.toString(),
                        style: TextStyle(
                          fontFamily: 'Robo',
                          fontSize: 50,
                          color: subjectColor,
                        ),
                      )
                    : Text(
                        "ù",
                        style: TextStyle(
                          fontFamily: 'Robo',
                          fontSize: 50,
                          color: subjectColor,
                        ),
                      ),
                Text(
                  "${widget.subject?.subjectName?.replaceAll("_", "")}",
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: const PoppinsTextStyle.medium().size16(),
                ),
                SizedBox(
                  height: 2.h,
                  width: 20.w,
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
                      hSpace(2.w),
                      Expanded(
                        child: Text(
                          "0.0%",
                          style:
                              const PoppinsTextStyle.medium(color: Colors.grey)
                                  .size14(),
                        ),
                      )
                    ],
                  ),
                )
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

  goToSubjectDetailsScreen() {
    Navigator.pushNamed(context, Routes.subjectDetailScreen);
  }
}

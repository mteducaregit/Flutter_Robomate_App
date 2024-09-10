import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:robomate/helpers/app_common.dart';
import 'package:robomate/utils/session_manager.dart';

import '../../bloc/home_bloc.dart';
import '../../models/subject_list_model.dart';
import '../../routes/routes.dart';
import '../../utils/utils.dart';

class SubjectListItem extends BasePage {
  SubjectListModel? subject;

  SubjectListItem({Key? key, required this.subject}) : super(key: key);

  @override
  State<SubjectListItem> createState() => _SubjectListItem();
}

class _SubjectListItem extends BaseState<SubjectListItem> {
  Color? subjectColor = HexColor.fromHex("#478fcc");

  late HomeBloc _bloc;

  @override
  void initState() {
    _bloc = context.read<HomeBloc>();

    super.initState();
  }

  @override
  Widget build(BuildContext context) {
    subjectColor = HexColor.fromHex(widget.subject?.subjectColor ?? "#478fcc");
    final percentage = widget.subject?.percentage ?? 0.0;
    final percentageText = percentage.toStringAsFixed(1);
    return Container(
      height: 20.h,
      width: 20.w,
      margin: const EdgeInsets.symmetric(horizontal: 10),
      child: GestureDetector(
        onTap: () => goToSubjectDetailsScreen(widget.subject),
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
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: const PoppinsTextStyle.medium().size16(),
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

  Future<void> goToSubjectDetailsScreen(SubjectListModel? subject) async {
    SessionManager.instance.selectedSubject = subject;
    Map<String,dynamic> afEventValue = {"af_content" :subject?.subjectDisplayName,"af_customer_user_id":pref.userModel?.userCode ,"af_content_id":subject?.subjectCode,"af_content_type":subject?.subjectDisplayName};
    Map<String,dynamic> eventValue = {"content" :subject?.subjectDisplayName,"customer_user_id":pref.userModel?.userCode ,"content_id":subject?.subjectCode,"content_type":subject?.subjectDisplayName};

    Utils.AFLogEvent("af_content_view", afEventValue);
    Utils.FALogEvent("content_view", eventValue);
    Utils.FLlogEvent("content_view", eventValue);


    final result;
    if (context.deviceType() == ScreenType.mobile) {
      result = await Navigator.pushNamed(context, Routes.subjectDetailScreen);
    } else {
      result =
          await Navigator.pushNamed(context, Routes.subjectDetailTabletScreen);
    }

    setState(() {
      _bloc.getSubjectList(
          SessionManager.instance.selectedProduct.productCode ?? "");
    });
  }
}

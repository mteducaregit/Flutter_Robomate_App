import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:intl/intl.dart';
import 'package:robomate/helpers/app_common.dart';
import 'package:robomate/utils/session_manager.dart';
import 'package:sprintf/sprintf.dart';

import '../../bloc/home_bloc.dart';
import '../../helpers/app_message.dart';
import '../../models/product_model.dart';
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

  Future<void> goToSubjectDetailsScreen(SubjectListModel? subject) async {
    if (_bloc.state.isSubscriptionExpired) {
      popupSubscriptionExpired();
    } else {
      final result;
      try {
        var emailId = pref.userEmail;

        SessionManager.instance.selectedSubject = subject;
        Map<String, dynamic> afEventValue = {
          "af_content": subject?.subjectDisplayName,
          "af_customer_user_id": pref.userModel?.userCode,
          "af_content_id": subject?.subjectCode,
          "af_content_type": subject?.subjectDisplayName
        };
        Map<String, dynamic> eventValue = {
          "content": subject?.subjectDisplayName,
          "customer_user_id": pref.userModel?.userCode,
          "content_id": subject?.subjectCode,
          "content_type": subject?.subjectDisplayName
        };
        Map<String, dynamic> p2eventValue = {
          "af_customer_user_id": pref.userModel?.userCode,
          "user_email": "xxxx${emailId?.substring(4)}",
          "category_name": pref.selectedCourseCategory?.name,
          "course_selected": pref.selectedProduct?.courseDisplayName,
          "subject_name": subject?.subjectDisplayName,
          "action_performed": "subject viewed"
        };
        Utils.AFLogEvent("topic_browsed", p2eventValue);

        Utils.AFLogEvent("af_content_view", afEventValue);
        Utils.FALogEvent("content_view", eventValue);
        Utils.FLlogEvent("content_view", eventValue);
      } catch (e) {}
      if (context.deviceType() == ScreenType.mobile) {
        result = await Navigator.pushNamed(context, Routes.subjectDetailScreen);
      } else {
        result = await Navigator.pushNamed(
            context, Routes.subjectDetailTabletScreen);
      }

      setState(() {
        _bloc.getSubjectList(
            SessionManager.instance.selectedProduct.productCode ?? "");
      });
    }
  }

  void popupSubscriptionExpired() {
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
    final appConfi = pref.appConfiguration;
    String? token = pref.token;
    String? url = '';
    if (appConfi?.config?.storeUrl?.isNotEmpty == true) {
      url = sprintf(appConfi!.config!.storeUrl.toString(),
          [token, selectedProduct?.courseCode]);
    } else {
      url = sprintf(
          "http://roboestore.robomateplus.com/default.aspx?Token=%1\$s&CI=%2\$s",
          [token, selectedProduct?.courseCode]);
    }
    goToStorePage(url);
  }

  void goToStorePage(String? url) {
    AppLogger.log("url :${url}");
    Navigator.of(context)
        .pushNamed(Routes.appStoreScreen, arguments: {'url': url});
  }
}

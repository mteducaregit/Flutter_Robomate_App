// ignore_for_file: public_member_api_docs, sort_constructors_first
import 'package:connectivity_plus/connectivity_plus.dart';
import 'package:intl/intl.dart';
import 'package:keep_screen_on/keep_screen_on.dart';

import 'package:robomate/bloc/subject_details/video_play_bloc.dart';
import 'package:robomate/helpers/app_common.dart';
import 'package:robomate/helpers/app_message.dart';
import 'package:robomate/klt/util/rate_dialog.dart';
import 'package:robomate/models/VNoteModel.dart';
import 'package:robomate/utils/session_manager.dart';
import 'package:robomate/utils/utils.dart';

class IosVideoScreenCommonMethods {
  final VideoPlayBloc bloc;
  DateFormat formateDMYH = DateFormat('dd MMM yyyy HH:mm:ss');
  final connectivityResult = Connectivity().checkConnectivity();

  IosVideoScreenCommonMethods({
    required this.bloc,
  });

  enableWakeLock() {
    try {
      KeepScreenOn.turnOn();
    } catch (_) {}
  }

  disableWakeLock() {
    try {
      KeepScreenOn.turnOff();
    } catch (_) {}
  }

  String? getVideoUrl() {
    String? videoUrl = bloc.state.playableUrl ?? "";
    return videoUrl;
  }

  List<VNotesModel>? vNoteList() {
    return bloc.state.vNoteList;
  }

  void init(pref) {
    enableWakeLock();
    Map<String, dynamic> eventValue = {
      "Course_code": SessionManager.instance.selectedProduct.courseCode,
      "Course_name": SessionManager.instance.selectedProduct.courseCode,
      "Subject_code": SessionManager.instance.selectedSubject?.subjectCode,
      "Subject_name": SessionManager.instance.selectedSubject?.subjectName,
      "Subject_display_name":
          SessionManager.instance.selectedSubject?.subjectDisplayName,
      "video_view_count": bloc.state.viewText
    };
    var emailId = pref.userEmail;
    Map<String, dynamic> p2eventValue = {
      "af_customer_user_id": pref.userModel?.userCode,
      "user_email": "xxxx${emailId?.substring(4)}",
      "course_code": SessionManager.instance.selectedProduct.courseCode,
      "subject_code": SessionManager.instance.selectedSubject?.subjectCode,
      "subject_name": SessionManager.instance.selectedSubject?.subjectName,
    };
    Utils.AFLogEvent("video_selected_for_view", p2eventValue);
    Utils.AFLogEvent("Course_Subject_video_view", eventValue);
    Utils.FALogEvent("Course_Subject_video_view", eventValue);
    Utils.FLlogEvent("Course_Subject_video_view", eventValue);
  }

  void handleRateVideo({String? myRating, required BuildContext context}) {
    RateIconSelection selectedType = switch (myRating) {
      '1' => RateIconSelection.didNotHelpMe,
      '2' => RateIconSelection.canBeBetter,
      '3' => RateIconSelection.good,
      '4' => RateIconSelection.veryGood,
      '5' => RateIconSelection.lovingIt,
      _ => RateIconSelection.notSelected
    };

    AppMessage.showRatingDialog(
        context: context,
        shouldShow: true,
        selectedType: selectedType,
        onIconClick: (RateIconSelection select) {
          final rating = switch (select) {
            RateIconSelection.notSelected => '0',
            RateIconSelection.didNotHelpMe => '1',
            RateIconSelection.canBeBetter => '2',
            RateIconSelection.good => '3',
            RateIconSelection.veryGood => '4',
            RateIconSelection.lovingIt => '5',
          };
          bloc.updateRatingInStudentContentActivitySummaryDetails(rating);
          return null;
        });
  }

  Widget buildMyRating(VideoPlayState state) {
    int? rating = int.tryParse(state.overAllRating ?? "4");

    String myRatingIcon = switch (rating) {
      1 => "Ğ",
      2 => "Ģ",
      3 => "ĭ",
      4 => "ī",
      5 => "Ĩ",
      _ => "ī"
    };

    return Text(
      myRatingIcon,
      style: TextStyle(
          fontFamily: "Robo", color: HexColor.fromHex("#76D046"), fontSize: 14),
    );
  }

  Widget buildRatingContainer(VideoPlayState state) {
    return Column(
      mainAxisAlignment: MainAxisAlignment.start,
      children: [
        if (state.showSampleRate == true)
          const Text(
            "ĩ",
            style: TextStyle(
                fontFamily: 'Robo', fontSize: 30, color: Colors.black54),
          )
        else
          buildVideoRatingText(state.overAllRating ??
              (state.avLecture?.elementAtOrNull(0)?.totalRating ?? "3.2")),
        SizedBox(height: 0.3.h),
        Text(
          "Rate\nVideo",
          style: const PoppinsTextStyle.medium().size12(),
        ),
      ],
    );
  }

  Widget buildVideoRatingText(String text) {
    return Text(text,
        style: PoppinsTextStyle.medium(color: HexColor.fromHex("#76D046"))
            .size14());
  }

  showVNoteDialog(
      BuildContext context, VNotesModel vNote, List<VNotesModel> vNoteList) {
    AppMessage.showVNoteDialog(
        context: context,
        vNote: vNote,
        vNoteList: vNoteList,
        onNegativePressed: () {
          handleCancelNotes(vNote, vNoteList);
        },
        onPositivePressed: (isUpdate, note) {
          if (isUpdate) {
            AppLogger.log("handleAddNotes update");
            handleUpdateNotes(vNote, vNoteList, note);
          } else {
            AppLogger.log("handleAddNotes called");
            handleAddNotes(vNote, vNoteList, note);
          }
          return null;
        });
  }

  Future<void> handleCancelNotes(
      VNotesModel vNote, List<VNotesModel> vNoteList) async {
    await bloc.handleVNoteItem(vNoteList, vNote, false, "");
  }

  Future<void> handleAddNotes(
      VNotesModel vNote, List<VNotesModel> vNoteList, String note) async {
    vNote.createdDate = formateDMYH.format(DateTime.now());
    vNote.noteText = note;
    vNoteList.add(vNote);
    vNote.mode = "add";
    if (connectivityResult != ConnectivityResult.none) {
      vNote.isSynced = true;
    }
    AppLogger.log("handleVNoteItem add called");
    await bloc.handleVNoteItem(vNoteList, vNote, true, "add");
  }

  Future<void> handleUpdateNotes(
      VNotesModel vNote, List<VNotesModel> vNoteList, String note) async {
    vNote.createdDate = formateDMYH.format(DateTime.now());
    vNote.noteText = note;
    for (var vNoteItem in vNoteList) {
      vNoteItem.createdDate = vNote.createdDate;
      vNote.mode = "upd";
      AppLogger.log("handleVNoteItem update called");

      await bloc.handleVNoteItem(vNoteList, vNote, true, "upd");
    }
  }


  showRemoveAlert({required bool isRemoveInRevision, required BuildContext context}) {
    AppMessage.showAlertDialog(
      context,
      title: "Remove",
      content: 'Are you sure you want to  remove this from the Revision List?',
      positiveButtonText: 'YES',
      negativeButtonText: "NO",
      onPositivePressed: () {
        handleRemoveItem(isRemoveInRevision);
      },
    );
  }

  handleRemoveItem(bool isRemoveInRevision) async {
    await bloc.deleteRevisionListItem(isRemoveInRevision);
  }

  
}

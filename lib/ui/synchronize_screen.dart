import 'package:file_picker/file_picker.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:intl/intl.dart';
import 'package:open_file/open_file.dart';
import 'package:robomate/bloc/sync_bloc.dart';
import 'package:robomate/utils/enums/sub_scription_type.dart';
import 'package:robomate/utils/session_manager.dart';

import '../helpers/app_common.dart';
import '../helpers/app_message.dart';
import '../helpers/db_helper/course_db_helper.dart';

class SynchronizeScreen extends BasePage {
  const SynchronizeScreen({super.key});

  @override
  State<SynchronizeScreen> createState() => _SynchronizeScreenState();
}

class _SynchronizeScreenState extends BaseState<SynchronizeScreen> {
  SyncBloc bloc = SyncBloc();
  final DateFormat formateDMYH = DateFormat('dd MMM yyyy HH:mm:ss');
  final DateFormat formateYMD = DateFormat('yyyy-MM-dd HH:mm:ss');

  @override
  void initState() {
    AppLogger.log("initState");
    bloc.fetchTestData();
    bloc.fetchActivityData();
    bloc.fetchLectureAttendanceData();
    super.initState();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.grey.shade500,
      appBar: appBar(),
      body: BlocBuilder<SyncBloc, SyncState>(
          bloc: bloc,
          builder: (context, status) {
            return Container(
              padding: const EdgeInsets.all(10),
              child: ListView(
                children: [
                  buildUploadContainer(status),
                  SizedBox(
                    height: 1.h,
                  ),
                  buildTopDownloadUpdates(status),
                  SizedBox(
                    height: 1.h,
                  ),
                  buildCenterDownloadUpdates(status),
                  SizedBox(
                    height: 1.h,
                  ),
                  buildBottomDownloadUpdates(status),
                  SizedBox(
                    height: 1.h,
                  ),
                  //   buildSDCardContainer(status)
                ],
              ),
            );
          }),
    );
  }

  PreferredSizeWidget appBar() {
    return AppBar(
      backgroundColor: primaryColor,
      title: Text(
        "Synchronize Data/Content",
        style: PoppinsTextStyle.medium(color: Colors.white).size16(),
      ),
    );
  }

  Widget buildUploadContainer(SyncState status) {
    return Card(
      color: Colors.white,
      child: Padding(
        padding: EdgeInsets.all(18.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              "Upload All Data",
              style: PoppinsTextStyle.medium().size16(),
            ),
            Opacity(
              opacity: status.upActivityEnabled == true ||
                      pref.activityUploadDiff != 0
                  ? 1
                  : 0.5,
              child: buildContainerItem(
                  title: "My Activity",
                  subTitle: pref.activityUploadDiff == 0
                      ? " No data available"
                      : " Upload your activity data.",
                  iconData: pref.activityUploadDiff == 0 ? null : "U",
                  callBack: status.upActivityEnabled == true ||
                          pref.activityUploadDiff != 0
                      ? () {
                          handleMyActivity(status);
                        }
                      : null),
            ),
            if (!(SessionManager.instance.selectedProduct.subscriptionType ==
                    SubScriptionType.PRIMIUMPLUS.getValue ||
                SessionManager.instance.selectedProduct.subscriptionType ==
                    SubScriptionType.PRIMIUM.getValue))
              Opacity(
                opacity: status.upAttendanceEnabled == true ||
                        pref.lectureUploadDiff != 0
                    ? 1
                    : 0.5,
                child: buildContainerItem(
                    title: "My Attendance",
                    subTitle: pref.lectureUploadDiff == 0
                        ? " No data available"
                        : " You can upload lecture details",
                    iconData: pref.lectureUploadDiff == 0 ? null : "U",
                    callBack: status.upAttendanceEnabled == true ||
                            pref.lectureUploadDiff != 0
                        ? () {
                            handleUploadUserLecture(status);
                          }
                        : null),
              ),
            Opacity(
              opacity: status.upTestScoreEnabled == true ||
                      pref.testScoreUploadDiff != 0
                  ? 1
                  : 0.5,
              child: buildContainerItem(
                  title: "Test Score",
                  subTitle: pref.testScoreUploadDiff == 0
                      ? "No data available"
                      : "You can upload chapter test",
                  iconData: pref.testScoreUploadDiff == 0 ? null : "U",
                  callBack: status.upTestScoreEnabled == true ||
                          pref.testScoreUploadDiff != 0
                      ? () {
                          handleChapterTest(status);
                        }
                      : null),
            )
          ],
        ),
      ),
    );
  }

  Widget buildTopDownloadUpdates(SyncState status) {
    return Card(
      color: Colors.white,
      child: Padding(
        padding: EdgeInsets.all(18.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              "Download Updates",
              style: const PoppinsTextStyle.medium().size16(),
            ),
            Text(
              "No data available in download",
              style: const PoppinsTextStyle.regular().size14(),
            ),
            Opacity(
              opacity: ((pref.contentStructureDownloadDiff ?? 0) > 0 ||
                      pref.contentStructureDownloadDiff == -1)
                  ? 1
                  : 0.5,
              child: buildContainerItem(
                  title: "Update Content (new videos, tests, etc.)",
                  subTitle: status.updateContentSubTitle ??
                      "Content update available. ",
                  iconData: (pref.contentStructureDownloadDiff ?? 0) > 0 ||
                          pref.contentStructureDownloadDiff == -1
                      ? "D"
                      : "",
                  callBack: () {
                    if (((pref.contentStructureDownloadDiff ?? 0) > 0 ||
                        pref.contentStructureDownloadDiff == -1)) {
                      handleUpdateContent(status);
                    }
                  }),
            ),
            if (!(SessionManager.instance.selectedProduct.subscriptionType ==
                    SubScriptionType.PRIMIUMPLUS.getValue ||
                SessionManager.instance.selectedProduct.subscriptionType ==
                    SubScriptionType.PRIMIUM.getValue))
              Opacity(
                opacity: ((pref.lectureDownloadDiff ?? 0) > 0 ||
                        pref.lectureDownloadDiff == -1)
                    ? 1
                    : 0.5,
                child: buildContainerItem(
                    title: "Update Lecture Schedule",
                    subTitle: status.updateLectureSubTitle ??
                        "Lecture update available.",
                    iconData: (pref.lectureDownloadDiff ?? 0) > 0 ||
                            pref.lectureDownloadDiff == -1
                        ? "D"
                        : "",
                    callBack: ((pref.lectureDownloadDiff ?? 0) > 0 ||
                            pref.lectureDownloadDiff == -1)
                        ? () {
                            handleUpdateLecture(status);
                          }
                        : null),
              ),
            if (pref.isUATProduct == true)
              Opacity(
                opacity: ((pref.testDownloadDiff ?? 0) > 0 ||
                        pref.testDownloadDiff == -1)
                    ? 1
                    : 0.5,
                child: buildContainerItem(
                    title: "New Test",
                    subTitle: status.updateNewTestSubTitle ??
                        "Test update available. ",
                    iconData: (pref.testDownloadDiff ?? 0) > 0 ||
                            pref.testDownloadDiff == -1
                        ? "D"
                        : "",
                    callBack: ((pref.testDownloadDiff ?? 0) > 0 ||
                            pref.testDownloadDiff == -1)
                        ? () {
                            handleUpdateTest(status);
                          }
                        : null),
              ),
            if (!(SessionManager.instance.selectedProduct.subscriptionType ==
                    SubScriptionType.PRIMIUMPLUS.getValue ||
                SessionManager.instance.selectedProduct.subscriptionType ==
                    SubScriptionType.PRIMIUM.getValue))
              Opacity(
                opacity: ((pref.testActivationDownloadDiff ?? 0) > 0 ||
                        pref.testActivationDownloadDiff == -1)
                    ? 1
                    : 0.5,
                child: buildContainerItem(
                    title: "Activate Test/Solution",
                    subTitle: status.updateTestActivationSubTitle ??
                        "Your Teacher has activited new tests/scolutions.",
                    iconData: (pref.testActivationDownloadDiff ?? 0) > 0 ||
                            pref.testActivationDownloadDiff == -1
                        ? "D"
                        : "8",
                    callBack: ((pref.testActivationDownloadDiff ?? 0) > 0 ||
                            pref.testActivationDownloadDiff == -1)
                        ? () {
                            handleUpdateTestActivation(status);
                          }
                        : null),
              ),
            if (SessionManager.instance.selectedProduct.userCode
                    .toString()
                    .equalsIgnoreCase(
                        SessionManager.instance.selectedProduct.productCode) ==
                false)
              Opacity(
                opacity: ((pref.chapterActivationDownloadDiff ?? 0) > 0 ||
                        pref.chapterActivationDownloadDiff == -1)
                    ? 1
                    : 0.5,
                child: buildContainerItem(
                  title: "Chapter Activation",
                  subTitle: status.updateChapterActivationSubTitle ??
                      "Your Teacher has unlocked new chapter.",
                  iconData: (pref.chapterActivationDownloadDiff ?? 0) > 0 ||
                          pref.chapterActivationDownloadDiff == -1
                      ? "D"
                      : "8",
                  callBack: ((pref.chapterActivationDownloadDiff ?? 0) > 0 ||
                          pref.chapterActivationDownloadDiff == -1)
                      ? () {
                          AppLogger.log("handleChapterLock");
                          handleChapterLock();
                        }
                      : null,
                ),
              ),
          ],
        ),
      ),
    );
  }

  buildCenterDownloadUpdates(SyncState status) {
    return Card(
        color: Colors.white,
        child: Padding(
            padding: EdgeInsets.all(18.0),
            child:
                Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
              buildContainerItem(
                  title: "Restore My Data",
                  subTitle: "Please use WiFi connection to restore data.",
                  iconData: status.dlRestoreTick == true ? "D" : "8",
                  containerColor: Colors.green.shade800,
                  iconColor: Colors.white,
                  callBack: () {
                    handleRestoreMyData();
                  }),
              buildContainerItem(
                  title: "My Activity",
                  subTitle: "Restore all activities on this device.",
                  iconData: null,
                  callBack: null),
              buildContainerItem(
                  title: "Chapter Test",
                  subTitle: "Restore chapter tests on this device.",
                  iconData: null,
                  callBack: null),
              if (!(SessionManager.instance.selectedProduct.subscriptionType ==
                      SubScriptionType.PRIMIUMPLUS.getValue ||
                  SessionManager.instance.selectedProduct.subscriptionType ==
                      SubScriptionType.PRIMIUM.getValue))
                buildContainerItem(
                    title: "Lecture Schedule",
                    subTitle: "Restore lecture schedule on this device.",
                    iconData: null,
                    callBack: null)
            ])));
  }

  Widget buildBottomDownloadUpdates(SyncState status) {
    return Card(
        color: Colors.white,
        child: Padding(
            padding: EdgeInsets.all(18.0),
            child:
                Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
              if (!(SessionManager.instance.selectedProduct.subscriptionType ==
                      SubScriptionType.PRIMIUMPLUS.getValue ||
                  SessionManager.instance.selectedProduct.subscriptionType ==
                      SubScriptionType.PRIMIUM.getValue))
                buildContainerItem(
                    title: "User Batch Details",
                    subTitle: status.updateTestActivationSubTitle ??
                        "Download your batch details",
                    iconData: status.dlBatchDetailsTick == true ? "8" : "D",
                    callBack: () {
                      handleBatchDetails(status);
                    }),
              if (SessionManager.instance.selectedProduct.userCode
                      .toString()
                      .equalsIgnoreCase(SessionManager
                          .instance.selectedProduct.productCode) ==
                  false)
                buildContainerItem(
                    title: "Product Details",
                    subTitle: "Download your product details.",
                    iconData: status.dlBatchDetailsTick == true ? "8" : "D",
                    callBack: () {
                      handleUserProductDetails(status);
                    }),
              buildContainerItem(
                  title: "Profile Details",
                  subTitle: "Download your profile details",
                  iconData: status.dlUserDetailsTick == true ? "8" : "D",
                  callBack: () {
                    handleUserDetails();
                  })
            ])));
  }

  Widget buildSDCardContainer(SyncState status) {
    return Card(
        color: Colors.white,
        child: Padding(
            padding: EdgeInsets.all(18.0),
            child: buildContainerItem(
                title: "Browse SD Card Location",
                subTitle:
                    "Tap & Browse to \'sdcardloc.txt\' file available in your sdcard.",
                iconData: "đ",
                callBack: () {
                  handleSDCard();
                })));
  }

  Widget buildContainerItem(
      {required String title,
      required String subTitle,
      String? iconData,
      required VoidCallback? callBack,
      Color? containerColor,
      Color? iconColor}) {
    return InkWell(
      onTap: () => callBack != null ? callBack() : null,
      child: ListTile(
        title: Text(
          title,
          style: PoppinsTextStyle.medium().size14(),
        ),
        subtitle: Text(
          subTitle,
          style: PoppinsTextStyle.medium().size12(),
        ),
        trailing: Container(
          width: 40,
          height: 40,
          color: containerColor ?? Colors.transparent,
          child: Center(
            child: Text(
              iconData ?? "",
              style: TextStyle(
                  fontFamily: "Robo",
                  color: iconColor ?? Colors.green.shade800,
                  fontSize: 25),
            ),
          ),
        ),
      ),
    );
  }

  handleChapterTest(SyncState status) async {
    showLoaderWithText(context, "Please wait while syncing your data...");
    await bloc
        .handleChapterTest(status.testList)
        .then((value) => hideLoader(context));
  }

  handleUpdateContent(SyncState status) async {
    if (pref.isUATProduct == true) {
      showLoaderWithText(context, "Please wait while syncing your data...");

      await bloc.updateContent().then((value) {
        hideLoader(context);
      });
    } else {
      hideLoader(context);
      await bloc.getVersionUpdate().then((value) {
        AppMessage.showDownloadPopup(
            context: context, content: value, bloc: bloc);
      });
    }
  }

  handleUpdateLecture(SyncState status) async {
    showLoaderWithText(context, "Please wait while syncing your data...");
    await bloc.handleUpdateLecture().then((value) {
      hideLoader(context);
    });
  }

  handleUpdateTest(SyncState status) async {
    showLoaderWithText(context, "Please wait while syncing your data...");
    await bloc.handleUpdateTest().then((value) {
      hideLoader(context);
      if (value) {
        bloc.getVersionUpdate().then((value) {
          AppMessage.showDownloadPopup(
              context: context, content: value, bloc: bloc);
        });
      }
    });
  }

  handleUpdateTestActivation(SyncState status) async {
    showLoaderWithText(context, "Please wait while syncing your data...");
    await bloc.handleUpdateTestActivation().then((value) {
      hideLoader(context);
      if (value) {
        AppMessage.successMessage("Your data has been successfully updated.");
      }
    });
  }

  handleBatchDetails(SyncState status) async {
    showLoaderWithText(context, "Please wait while syncing your data...");
    await bloc.handleBatchDetails().then((value) {
      hideLoader(context);
      if (value) {
        AppMessage.successMessage("Your data has been successfully updated.");
      }
    });
  }

  handleUserProductDetails(SyncState status) async {
    showLoaderWithText(context, "Please wait while syncing your data...");
    await bloc.handleProductDetails().then((value) {
      hideLoader(context);
      if (value) {
        AppMessage.successMessage("Your data has been successfully updated.");
      }
    });
  }

  handleUserDetails() async {
    showLoaderWithText(context, "Please wait while syncing your data...");
    await bloc.handleUserDetails().then((value) {
      hideLoader(context);
      if (value) {
        AppMessage.successMessage("Your data has been successfully updated.");
      }
    });
  }

  handleChapterLock() async {
    showLoaderWithText(context, "Please wait while syncing your data...");
    await bloc.handleChapterLock().then((value) {
      hideLoader(context);
      if (value) {
        AppMessage.successMessage("Your data has been successfully updated.");
      }
    });
  }

  handleRestoreMyData() async {
    showLoaderWithText(context, "Please wait while syncing your data...");
    bloc.handleRestoreMyData(context).then((value) {
      hideLoader(context);
      if (value) {
        AppMessage.successMessage("Your data has been successfully updated.");
      }
    });
  }

  handleSDCard() async {
    //  OpenFile.open("/sdcard");
    FilePickerResult? result = await FilePicker.platform
        .pickFiles(type: FileType.custom, allowedExtensions: ['txt']);
  }

  handleMyActivity(SyncState status) async {
    showLoaderWithText(context, "Please wait while syncing your data...");
    await bloc.handleMyActivity(status.activityList).then((value) {
      hideLoader(context);
    });
  }

  handleUploadUserLecture(SyncState status) async {
    showLoaderWithText(context, "Please wait while syncing your data...");

    await bloc
        .handleUploadUserLecture(contentList: status.lectureList)
        .then((value) => hideLoader(context));
  }
}

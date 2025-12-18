import 'package:file_picker/file_picker.dart';
import 'package:flutter/services.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:intl/intl.dart';
import 'package:mtcomman/helpers/app_message.dart';
import 'package:robomate/bloc/sync_bloc.dart';
import 'package:mtcomman/utils/enums/sub_scription_type.dart';
import 'package:mtcomman/utils/session_manager.dart';

import 'package:mtcomman/helpers/app_common.dart';
import 'package:mtcomman/helpers/app_message.dart';
import 'package:mtcomman/helpers/db_helper/course_db_helper.dart';
import 'package:mtcomman/utils/mt_constants.dart';

class SynchronizeScreen extends BasePage {
  const SynchronizeScreen({super.key});

  @override
  State<SynchronizeScreen> createState() => _SynchronizeScreenState();
}

class _SynchronizeScreenState extends BaseState<SynchronizeScreen> {
  SyncBloc bloc = SyncBloc();
  final DateFormat formateDMYH = DateFormat('dd MMM yyyy HH:mm:ss');
  final DateFormat formateYMD = DateFormat('yyyy-MM-dd HH:mm:ss');
  bool _isBackButtonEnabled = true;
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
     return WillPopScope(
        onWillPop: () async {
      return _isBackButtonEnabled;
    },
    child:  Scaffold(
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
                  buildSDCardContainer(status)
                ],
              ),
            );
          }),
    ),
    );
  }

  PreferredSizeWidget appBar() {
    return AppBar(
      systemOverlayStyle: const SystemUiOverlayStyle(
        statusBarColor: primaryColor,
      ),
      backgroundColor: Colors.redAccent[700],
      title: Text(
        "Synchronize Data/Content",
        style: const TextStyle(fontFamily: "OpenSans", color: Colors.white)
            .size16(), //PoppinsTextStyle.medium(color: Colors.white).size16(),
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
              style: const TextStyle(
                      fontFamily: "OpenSans", fontWeight: FontWeight.bold)
                  .size16(), //PoppinsTextStyle.medium().size16(),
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
                  isClickable: pref.activityUploadDiff == 0 ? null : true,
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
                    isClickable: pref.lectureUploadDiff == 0 ? null : true,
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
                  isClickable: pref.testScoreUploadDiff == 0 ? null : true,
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
              style: const TextStyle(
                      fontFamily: "OpenSans", fontWeight: FontWeight.bold)
                  .size16(), //const PoppinsTextStyle.medium().size16(),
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
                      : "8",
                  isClickable: (pref.contentStructureDownloadDiff ?? 0) > 0 ||
                          pref.contentStructureDownloadDiff == -1
                      ? true
                      : false,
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
                        : "8",
                    isClickable: (pref.lectureDownloadDiff ?? 0) > 0 ||
                            pref.lectureDownloadDiff == -1
                        ? true
                        : false,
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
                        : "8",
                    isClickable: (pref.testDownloadDiff ?? 0) > 0 ||
                            pref.testDownloadDiff == -1
                        ? true
                        : false,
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
                    isClickable: (pref.testActivationDownloadDiff ?? 0) > 0 ||
                            pref.testActivationDownloadDiff == -1
                        ? true
                        : false,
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
                    isClickable:
                        (pref.chapterActivationDownloadDiff ?? 0) > 0 ||
                                pref.chapterActivationDownloadDiff == -1
                            ? true
                            : false,
                    callBack: ((pref.chapterActivationDownloadDiff ?? 0) > 0 ||
                            pref.chapterActivationDownloadDiff == -1)
                        ? () {
                            AppLogger.log(
                                "chapterActivationDownloadDiff: ${pref.chapterActivationDownloadDiff}");
                            AppLogger.log(
                                "updateChapterActivationSubTitle: ${status.updateChapterActivationSubTitle}");

                            AppLogger.log("handleChapterLock");
                            handleChapterLock();
                          }
                        : null,
                  )),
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
                  isClickable: true,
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
                    isClickable:
                        status.dlBatchDetailsTick == true ? true : false,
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
                    iconData: status.dlProductDetailsTick == true ? "8" : "D",
                    isClickable:
                        status.dlProductDetailsTick == true ? true : false,
                    callBack: () {
                      handleUserProductDetails(status);
                    }),
              buildContainerItem(
                  title: "Profile Details",
                  subTitle: "Download your profile details",
                  iconData: status.dlUserDetailsTick == true ? "8" : "D",
                  isClickable: status.dlUserDetailsTick == true ? true : false,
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
                isClickable: true,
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
      bool? isClickable,
      Color? iconColor}) {
    return isClickable == true
        ? InkWell(
            onTap: () => callBack != null ? callBack() : null,
            child: ListTile(
              title: Text(
                title,
                style: const TextStyle(
                        fontFamily: "OpenSans", fontWeight: FontWeight.bold)
                    .size14(), //PoppinsTextStyle.medium().size14(),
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
                        color: iconColor ?? Colors.green,
                        fontSize: 25),
                  ),
                ),
              ),
            ),
          )
        : ListTile(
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
                      color: iconColor ?? Colors.green,
                      fontSize: 25),
                ),
              ),
            ),
          );
  }

  handleChapterTest(SyncState status) async {
    _isBackButtonEnabled = false;
    showLoaderWithText(context, "Please wait while syncing your data...");
    await bloc
        .handleChapterTest(status.testList)
        .then((value) {
      _isBackButtonEnabled = true;
      hideLoader(context);
    } );
  }

  handleUpdateContent(SyncState status) async {
    if (pref.isUATProduct == true) {
      showLoaderWithText(context, "Please wait while syncing your data...");
      _isBackButtonEnabled = false;
      await bloc.updateContent().then((value) {
        _isBackButtonEnabled = true;
        hideLoader(context);
      });
    } else {
      _isBackButtonEnabled = true;
      hideLoader(context);
      await bloc.getVersionUpdate().then((value) {
        AppMessage.showDownloadPopup(
            context: context,
            content: value,
          updatedDBVersion: (dbVersion) {
            bloc.updatedDBVersion=dbVersion;
          },
            serviceUrl: (url){
              bloc.getServiceData(url, onProgress: (received, total) {
                showProgress(received, total);
              });
            },
        );
      });
    }
  }

  handleUpdateLecture(SyncState status) async {
    _isBackButtonEnabled = false;
    showLoaderWithText(context, "Please wait while syncing your data...");
    await bloc.handleUpdateLecture().then((value) {
      _isBackButtonEnabled = true;
      hideLoader(context);
    });
  }
  void showProgress(int received, int total) {
    showLoaderWithText(
      context,
      "$received of $total tests loaded.",
    );
  }
  handleUpdateTest(SyncState status) async {
    _isBackButtonEnabled = false;
   // showLoaderWithText(context, "Please wait while syncing your data...");
    await bloc.handleUpdateTest(onProgress: (received, total) {
      showProgress(received, total);
    }).then((value) {
      _isBackButtonEnabled = true;
      AppMessage.successMessage("Your data has been successfully updated.");
      hideLoader(context);
      if (value) {
        bloc.getVersionUpdate().then((value) {
          AppMessage.showDownloadPopup(
              context: context,
              content: value,
               updatedDBVersion: (dbVersion) {
                 bloc.updatedDBVersion=dbVersion;
               },
              serviceUrl: (url ){
                bloc.getServiceData(url, onProgress: (received, total) {
                  showProgress(received, total);
                });
              }

          );
        });
      }
    });
  }

  handleUpdateTestActivation(SyncState status) async {
    _isBackButtonEnabled = false;
    showLoaderWithText(context, "Please wait while syncing your data...");
    await bloc.handleUpdateTestActivation().then((value) {
      _isBackButtonEnabled = true;
      hideLoader(context);
      if (value) {
        AppMessage.successMessage("Your data has been successfully updated.");
      }
    });
  }

  handleBatchDetails(SyncState status) async {
    _isBackButtonEnabled = false;
    showLoaderWithText(context, "Please wait while syncing your data...");
    await bloc.handleBatchDetails().then((value) {
      _isBackButtonEnabled = true;
      hideLoader(context);
      if (value) {
        AppMessage.successMessage("Your data has been successfully updated.");
      }
    });
  }

  handleUserProductDetails(SyncState status) async {
    _isBackButtonEnabled = false;
    showLoaderWithText(context, "Please wait while syncing your data...");
    await bloc.handleProductDetails().then((value) {
      _isBackButtonEnabled = true;
      hideLoader(context);
      if (value) {
        AppMessage.successMessage("Your data has been successfully updated.");
      }
    });
  }

  handleUserDetails() async {
    _isBackButtonEnabled = false;
    showLoaderWithText(context, "Please wait while syncing your data...");
    await bloc.handleUserDetails().then((value) {
      _isBackButtonEnabled = true;
      hideLoader(context);
      if (value) {
        AppMessage.successMessage("Your data has been successfully updated.");
      }
    });
  }

  handleChapterLock() async {
    _isBackButtonEnabled = false;
    showLoaderWithText(context, "Please wait while syncing your data...");
    await bloc.handleChapterLock().then((value) {
      setState(() {
        pref.chapterActivationDownloadDiff = 0;
      });
      _isBackButtonEnabled = true;
      AppMessage.successMessage("Your data has been successfully updated.");
      hideLoader(context);
      /*if (value) {
        AppMessage.successMessage("Your data has been successfully updated.");
      }*/
    });
  }

  handleRestoreMyData() async {
    showLoaderWithText(context, "Please wait while syncing your data...");
    await bloc.handleRestoreMyData(context).then((value) {
      hideLoader(context);
      if (value) {
        AppMessage.successMessage("Your data has been successfully updated.");
      }
    });
  }

  handleSDCard() async {
    //  OpenFile.open("/sdcard");
    String filePath = '';
    FilePickerResult? result = await FilePicker.platform
        .pickFiles(type: FileType.custom, allowedExtensions: ['txt']);

    if (result != null) {
      filePath = result.files.single.path!;

      if (filePath.contains(MtConstants.externalSDCardLocName)) {
        String sdcardPath =
            '${filePath.substring(0, filePath.lastIndexOf('/'))}/${MtConstants.rootFolderName}';
        pref.sdcardLocation = sdcardPath;
        pref.sdCartLocation = true;
        AppMessage.successMessage(
            "Your SD card path has been successfully updated.");
      } else {
        AppMessage.errorMessage("Unable to find sdcard location.");
      }
    } else {
      AppMessage.errorMessage("Unable to find sdcard location.");
    }
  }

  handleMyActivity(SyncState status) async {
    showLoaderWithText(context, "Please wait while syncing your data...");
    _isBackButtonEnabled = false;
    await bloc.handleMyActivity(status.activityList).then((value) {
      _isBackButtonEnabled = true;
      hideLoader(context);
    });
  }

  handleUploadUserLecture(SyncState status) async {
    _isBackButtonEnabled = false;
    showLoaderWithText(context, "Please wait while syncing your data...");
    await bloc
        .handleUploadUserLecture(contentList: status.lectureList)
        .then((value) {
      _isBackButtonEnabled = true;
      hideLoader(context);
    }
    );
  }
}

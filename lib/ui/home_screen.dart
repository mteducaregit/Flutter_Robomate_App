import 'dart:async';
import 'dart:convert';
import 'dart:io';

import 'package:dio/dio.dart';
import 'package:file_picker/file_picker.dart';
import 'package:flutter/cupertino.dart';
import 'package:flutter/services.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:in_app_update/in_app_update.dart';
import 'package:intl/intl.dart';
import 'package:robomate/bloc/schedule_bloc.dart';
import 'package:mtcomman/helpers/app_common.dart';
import 'package:mtcomman/models/banner_model.dart';
import 'package:robomate/routes/routes.dart';
import 'package:robomate/ui/drawer_screen.dart';
import 'package:robomate/ui/subject_details/subject_detail.dart';
import 'package:robomate/ui/widgets/banner_view.dart';
import 'package:robomate/ui/widgets/live_status_screen.dart';
import 'package:robomate/ui/widgets/subject_list_item_container.dart';
import 'package:mtcomman/utils/session_manager.dart';
import 'package:sprintf/sprintf.dart';
import 'package:url_launcher/url_launcher.dart';

import '../bloc/auth/signIn_bloc.dart';
import '../bloc/home_bloc.dart';
import '../bloc/subject_details/subject_detail_bloc.dart';
import 'package:mtcomman/helpers/app_message.dart';
import 'package:mtcomman/models/product_model.dart';
import 'package:mtcomman/models/subject_list_model.dart';
import 'package:mtcomman/utils/base64_util.dart';
import 'package:mtcomman/utils/enums/sub_scription_type.dart';
import 'package:mtcomman/utils/keys.dart';
import 'package:mtcomman/utils/utils.dart';
import 'widgets/menu_container.dart';

class HomeScreen extends BasePage {
  const HomeScreen({Key? key}) : super(key: key);

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends BaseState<HomeScreen> {
  HomeBloc _bloc = HomeBloc();
  final SignInBloc _signInBloc = SignInBloc();
  SubjectDetailsBloc subBloc = SubjectDetailsBloc();
  late ScheduleBloc scheduleBloc;
  List<BannerModel> _banners = [];
  bool isDataLoaded = false;
  bool isFromLMSCategory = false;
  var platform = const MethodChannel("example.robomate/channel");

  @override
  void initState() {
    // initBlocObserver()
    //   ..context = context
    //   ..addHandlers();

    _bloc = context.read<HomeBloc>();

    scheduleBloc = context.read<ScheduleBloc>();

    fetchData();
    productDownload();
    checkDatabaseVersion();
    _bloc.getServiceData();
    _bloc.callSyncSettingService();
    _bloc.getContentRatingAndTestRanking(context);
/*    SystemChrome.setPreferredOrientations(
        [DeviceOrientation.portraitUp, DeviceOrientation.portraitDown]);*/
    updateCheck();
    super.initState();
  }

  @override
  Widget build(BuildContext context) {
    tabletView();
    return BlocBuilder<HomeBloc, HomeState>(
        bloc: _bloc,
        builder: (context, state) {
          return Scaffold(
            appBar: appBar(context, state),
            drawer: AppDrawer(mContext: context),
            body: isDataLoaded ? homeContainer(state) : Container(),
            floatingActionButton: Column(
              mainAxisAlignment: MainAxisAlignment.end,
              children: [
                FloatingActionButton(
                  onPressed: () async {
                    _makeCall();
                  },
                  backgroundColor: Colors.green[400],
                  elevation: 10.0,
                  // Set the elevation
                  mini: false,
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(30.0),
                  ),
                  // child: const Icon(
                  //   Icons.phone,
                  //   color: Colors.white,
                  // ),
                  child: Image.asset(
                    "assets/icons/ic_tollfree.png",
                    height: 30,
                    width: 30,
                    fit: BoxFit.contain,
                  ),
                ),
                const SizedBox(
                  height: 10,
                ),
                floatingActionButton(state)
                /* state.qrScannerEnabled
                    ? floatingActionButton()
                    : const SizedBox(
                        height: 0,
                      ),*/
              ],
            ),
          );
        });
  }

  PreferredSizeWidget appBar(BuildContext context, HomeState state) {
    return AppBar(
      backgroundColor: primaryColor,
      title: GestureDetector(
        onTap: () {
          showDialog(
              context: context,
              builder: (context) {
                return const LiveStatusScreen();
              });
        },
        child: Container(
          margin: const EdgeInsets.all(10),
          child: Stack(
            children: [
              Image.asset(
                'assets/icons/ic_logo.webp',
              ),
              Positioned(
                top: 0,
                right: 15,
                child: Image.asset(
                  "assets/images/gif/live_status.gif",
                  key: UniqueKey(),
                  height: 40,
                ),
              ),
            ],
          ),
        ),
      ),
      centerTitle: true,
      actions: [
        Stack(
          children: [
            IconButton(
                onPressed: () {
                  handleSyncActionBar();
                },
                icon: const Icon(
                  Icons.cloud_sync,
                  color: Colors.white,
                )),
            if (state.syncCountIsVisible)
              Positioned(
                top: 0,
                right: 15,
                child: Container(
                  // color: Colors.green,
                  width: 13,
                  height: 13,
                  decoration: BoxDecoration(
                      color: Colors.green,
                      border: Border.all(
                        color: Colors.green,
                      ),
                      borderRadius:
                          const BorderRadius.all(Radius.circular(20))),
                  child: Center(
                    child: Text(
                      state.syncCountValue ?? "",
                      style: const PoppinsTextStyle.medium(color: Colors.white)
                          .size12(),
                    ),
                  ),
                ),
              )
          ],
        ),
      ],
    );
  }

  Widget homeContainer(HomeState state) {
    return SingleChildScrollView(
      child: Column(
        children: [
          buildCourseContainer(state),
          if (SessionManager.instance.selectedProduct.getSubscriptionType() ==
              SubScriptionType.MTCLASSROOM.getStringName)
            buildSchedule(),
          if (_banners.isNotEmpty) BannerView(banners: _banners),
          vSpace(20),
          buildSubjectList(state),
          MenuContainer(mContext: context),
          vSpace(20),
          // _bloc.state.tblistList.isNotEmpty
          //     ? const FreeCourseList()
          //     : const SizedBox(),
          //Space for floating button
          vSpace(60),
        ],
      ),
    );
  }

  Widget floatingActionButton(HomeState state) {
    return FloatingActionButton(
      onPressed: () async {
        final result =
            await Navigator.pushNamed(context, Routes.qrScannerScreen);
        if (result != null) {
          print("print scan result ----> ${result}");
          setState(() {
            _bloc.getContentRatingAndTestRanking(context);
            productDownload();
          });
          /* Navigator.push(
              context,
              MaterialPageRoute(
                  builder: (context) => SubjectDetailScreen(
                        result: result.toString(),
                      )));*/
        }
      },
      backgroundColor: Colors.green,
      elevation: 10.0,
      mini: false,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(30.0),
      ),
      child: const Icon(
        Icons.qr_code_scanner,
        color: Colors.white,
      ),
    );
  }

  Widget buildCourseContainer(HomeState state) {
    final currentCourse = SessionManager.instance.selectedProduct;
    return InkWell(
      onTap: () async {
        final result =
            await Navigator.pushNamed(context, Routes.subscribedCourseScreen);
        AppLogger.log("back navigation :$result");
        if (result != null && result == true) {
          setState(() {
            _bloc.getContentRatingAndTestRanking(context);
            productDownload();
            checkDatabaseVersion();
          });
        }
      },
      child: Container(
        color: lightYellow,
        child: Center(
          child: Row(
            children: [
              Expanded(
                flex: 7,
                child: ListTile(
                    dense: true,
                    leading: Text(
                      "Ɣ",
                      style: TextStyle(
                          fontFamily: 'Robo',
                          fontSize: 22.sp,
                          color: brownColor),
                    ),
                    title: Text(
                      currentCourse.productName ?? "",
                      style: const PoppinsTextStyle.medium()
                          .size15()
                          .copyWith(color: brownColor),
                    ),
                    subtitle: Text(
                      state.subscriptionRemaining ?? "",
                      style: const PoppinsTextStyle.light()
                          .size14()
                          .copyWith(color: brownColor),
                    )),
              ),
              Expanded(
                  flex: 2,
                  child: state.subscribeButton
                      ? Padding(
                          padding: const EdgeInsets.all(8.0),
                          child: OutlinedButton(
                              onPressed: buyButtonHandled,
                              child: Text(
                                state.subscribeButtonText ?? "N/A",
                                style: const PoppinsTextStyle.light()
                                    .size14()
                                    .copyWith(color: brownColor),
                              )),
                        )
                      : const Spacer())
            ],
          ),
        ),
      ),
    );
  }

  Widget buildSchedule() {
    return Container(
      height: 50,
      width: 100.w,
      padding: const EdgeInsets.symmetric(horizontal: 20),
      child: InkWell(
        onTap: () => goToMySchedulePage(),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Text(
              "Schedule",
              style: const PoppinsTextStyle.medium(color: Colors.blueAccent)
                  .size16(),
            ),
            const Text(
              ">",
              style: TextStyle(fontFamily: "Robo"),
            ),
          ],
        ),
      ),
    );
  }

  Widget buildSubjectList(HomeState state) {
    return SizedBox(
      height: 20.h,
      width: 100.w,
      child: ListView.builder(
        scrollDirection: Axis.horizontal,
        itemCount: state.subjectList?.length,
        itemBuilder: (context, index) {
          return SubjectListItem(
            subject: state.subjectList?.elementAt(index),
            subjectTap: () {
              goToSubjectDetailsScreen(
                  state.subjectList?.elementAt(index), index);
            },
          );
        },
      ),
    );
  }

  fetchData() async {
    await _bloc.initialiseData().then((value) async {
      try {
        List responses = await Future.wait([
          _bloc.loadBannerFromLocal(),
          _bloc.getYoutubeTblstList(),
          _bloc.getProductBanner(),
          _bloc.getAllLMSCourseList(),
          _bloc.getChapterActivation(),
        ]);
        _banners = responses[0].banner ?? [];
        if (responses[2].banner != null && responses[2]!.banner!.isNotEmpty) {
          _banners = responses[2].banner ?? [];
        } else {
          _bloc.loadBannerFromLocal();
        }
        setState(() {
          isDataLoaded = true;
        });
      } catch (e) {
        // if (mounted) {
        //  }

        AppLogger.log(e.toString());
      }
    });

    // await _bloc.loadBannerFromLocal().then((value) {
    //   _banners = value.banner ?? [];
    // });
    // await _bloc.getYoutubeTblstList();
    // await _bloc
    //     .getProductBanner(SessionManager.instance.selectedProduct.productCode)
    //     .then((value) {
    //   if (value?.banner != null && value!.banner!.isNotEmpty) {
    //     _banners = value.banner ?? [];
    //   } else {
    //     _bloc.loadBannerFromLocal();
    //   }
    // });
    // await _bloc.getAllLMSCourseList();
  }

  productDownload() {
    /*_bloc.checkProductDBExist().then((value) {
      if (value) {
        _bloc.getCoursePath();
      } else {*/
    _bloc.getSubjectList(
        SessionManager.instance.selectedProduct.productCode ?? "");
    // }
    //  });
  }

  void _makeCall() async {
    final Uri launchUri = Uri(
      scheme: 'tel',
      path: "1800 2100 009",
    );

    try {
      if (await canLaunchUrl(launchUri)) {
        await launchUrl(launchUri);
      }
    } catch (e) {
      AppLogger.log(e.toString());
    }
  }

  void buyButtonHandled() {
    if (_bloc.state.subscribeButtonText?.contains("BUY") ?? true) {
      checkAndOpenStorePage(SessionManager.instance.selectedProduct);
    } else {
      renew(SessionManager.instance.selectedProduct);
    }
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
    AppLogger.log("checkAndOpenStorePage url  : $url");
  }

  renew(ProductModel? selectedProduct) {
    final appConfig = pref.appConfiguration;
    String? token = pref.token;
    String? url = '';
    if (appConfig?.config?.storeUrlRenew?.isNotEmpty == true) {
      url = sprintf(appConfig!.config!.storeUrlRenew.toString(),
          [token, selectedProduct?.courseCode, selectedProduct?.productCode]);
    } else {
      url = sprintf(
          "http://roboestore.robomateplus.com/default.aspx?Token=%1\$s&CI=%2\$sPC=%3\$s",
          [token, selectedProduct?.courseCode, selectedProduct?.productCode]);
    }
    goToStorePage(url);
    AppLogger.log("renew url  : $url");
  }

  void goToStorePage(String? url) {
    Navigator.of(context)
        .pushNamed(Routes.appStoreScreen, arguments: {'url': url});
  }

  void checkDatabaseVersion() {}

  goToMySchedulePage() async {
    if (!(SessionManager.instance.selectedProduct.isOnline ?? true)) {
      showLoader(context);
      await scheduleBloc.initData().then((value) {
        hideLoader(context);
        if (value) {
          Navigator.of(context).pushNamed(Routes.myScheduleScreen);
        }
      });
    } else {
      List<String> str = [
        "images/groups_concept_small.png@Study Groups@Your subscription provides read only access to Study Groups."
            "Upgrade to Premium version to get complete access.",
        "images/performance_concept_small.png@Performance Reports@It provides detailed Topic/Chapter/Subject wise performance along with rankings.  ",
        "images/schedule_concept_small.png@Time Table@It provides Day & Subject wise study schedule prepared by experienced teachers",
        "images/test_concept_small.png@Various Tests@These short tests evaluates your preparedness on each topic/subject and "
            "provides detailed insights."
      ];

      Navigator.of(context).pushNamed(Routes.showPremiumFeatureScreen,
          arguments: {"pageViewValue": str, "position": 2});
    }
  }

  Future<void> playInternalVideo(String keyData) async {
    try {
      /* Map<String, dynamic> jsonObject = jsonDecode(
           keyData);
       var url = jsonObject["url"];*/
      var key = Keys.qrScannerTempKey;
      String? strDecJson =
          await Base64Utils.callDartEncryption(keyData, key ?? "", key);
      var response = await _bloc.getVideoFlag();

      bool isPythonFlag =
          response.data["VideoPalyerAPIFlag"].toString().contains("python");

      if (isPythonFlag) {
        await _bloc.accessContentUrl(strDecJson ?? " ").then((response) async {
          try {
            var datas = await decodeResponse(response);
            var fileUrl = datas?["ContentUrl"];
            var hasToken = datas?["hasToken"];
            var subTitlePath = datas?["SubtitleUrl"];
            var authorizationToken = '';

            if (hasToken) {
              authorizationToken =
                  "${pref.appConfiguration?.config?.apiRootUrl ?? "https://roboapi.robomateplus.in/"}${sprintf("ams/getkey?KID=%1\$s", [
                    strDecJson
                  ])}";
            }

            Map<String, dynamic> ar = {
              "url": fileUrl,
              "authUrl": authorizationToken,
              "subTitleUrl": subTitlePath
            };
            goToQRVideoScreen(ar);
          } catch (e) {
            AppMessage.errorMessage("No Video Available");
          }
        });
      } else {
        await loadUrlWithAsset("", strDecJson ?? "");
      }
    } catch (e) {
      AppMessage.errorMessage("No Video Available");
    }
  }

  Future<void> loadUrlWithAsset(String path, String productContentCode) async {
    await _bloc
        .generateUrlWithAssetName(path, productContentCode)
        .then((response) async {
      String fileUrl = response?.message ?? "";
      bool hasToken = response?.hasToken ?? false;
      String authUrl = response?.token ?? "";
      String subtitleUrl = response?.subTitlePath ?? "";

      Map<String, dynamic> ar = {
        "url": fileUrl,
        "authUrl": authUrl,
        "subTitleUrl": subtitleUrl
      };
      goToQRVideoScreen(ar);
    });
  }

  Future<Map<String, dynamic>?> decodeResponse(Response? response) async {
    var encVal = response?.headers["ENC"] != null ? true : false;
    if (encVal) {
      if (response?.data.containsKey("ApiData")) {
        try {
          String strEncResponse = response?.data["ApiData"];
          String key = Keys.adminTempKey; // Retrieve key from resources
          String? strIV;
          if (pref.userModel?.userCode == null ||
              (pref.userModel?.userCode?.length ?? 0) < 16) {
            strIV = key;
          } else {
            strIV = pref.userModel?.userCode?.substring(0, 16);
          }
          var strDecResponse = await Base64Utils.callDartEncryption(
              strEncResponse, strIV ?? "", key);
          Map<String, dynamic> objDec = json.decode(strDecResponse ?? "");
          return objDec;
        } catch (e) {
          return null;
        }
      }
      return null;
    }
    return null;
  }

  Future<String?> callNativeQREncryption(String response, String key) async {
    try {
      var arguments = {'response': response, 'key': key};
      var v = await platform.invokeMethod("nativeQREncryption", arguments);
      // {"response": response, "strIV": strIV, "key": key}
      return v;
    } catch (e) {}
    return null;
  }

  void handleSyncActionBar() {
    if (isConnectionAvailable) {
      showLoader(context);
      _bloc.handleSyncActionBar().then((value) {
        hideLoader(context);
        if (value) {
          goToSynchronizePage();
        }
      });
    } else {
      AppMessage.errorMessage("Internet connection unavailable.");
    }
  }

  void goToSynchronizePage() {
    Navigator.of(context).pushNamed(Routes.synchronizeScreen);
  }

  void goToQRVideoScreen(Map<String, dynamic> ar) {
    Navigator.pushNamed(context, Routes.qrVideoScreen, arguments: ar);
  }

  void goToFullYoutubeVideoScreen(Map<String, dynamic>? arguments) {
    Navigator.pushNamed(context, Routes.youtubeFullVideoScreen,
        arguments: arguments);
  }

  void handleQRCodeReturn(String? result) {
    if (!isEmpty(result)) {
      try {
        Map<String, dynamic> jsonObject = jsonDecode(result!);

        var type = jsonObject["type"];
        var url = jsonObject["url"];
        if (type.toString().equalsIgnoreCase("mp4")) {
          Map<String, dynamic> arguments = {
            "url": url,
            "isHasToken": false,
            "authUrl": "",
            "videoPosition": "0"
          };

          goToQRVideoScreen(arguments);
        } else if (type.toString().equalsIgnoreCase("youtube")) {
          Map<String, dynamic>? arguments;
          arguments?["videoId"] = url;

          goToFullYoutubeVideoScreen(arguments);
        } else {
          playInternalVideo(result);
        }
      } catch (e) {
        if (!isEmpty(result)) {
          if (result!.contains("youtu.be")) {
            String videoID = result.substring(result.lastIndexOf("/") + 1);
            Map<String, dynamic> argument = {"videoId": videoID};
            goToFullYoutubeVideoScreen(argument);
          } else {
            String keyData = result; // Replace with your actual key_data string
            String pattern = r"(?<=watch\?v=|/videos/|embed\\/)[^#\&\?]*";
            RegExp regExp = RegExp(pattern);
            Match? match = regExp.firstMatch(keyData);

            if (match != null) {
              String youtubeId = match.group(0)!;
              Map<String, dynamic> argument = {"videoId": youtubeId};
              goToFullYoutubeVideoScreen(argument);
            } else {
              playInternalVideo(keyData);
            }
          }
        }
      }
    }
  }

  Future<void> updateCheck() async {
    try {
      final info = await InAppUpdate.checkForUpdate();
      if (info.updateAvailability == UpdateAvailability.updateAvailable) {
        if (info.immediateUpdateAllowed) {
          await InAppUpdate.performImmediateUpdate().then((result) {
            if (result == AppUpdateResult.userDeniedUpdate) {
              _showUpdateDeniedDialog(context);
            } else if (result == AppUpdateResult.inAppUpdateFailed) {
              _showUpdateDeniedDialog(context);
            }
          }).catchError((e) {
            //    _showUpdateDeniedDialog(context);
          });
        }
      }
    } catch (e) {
      print("Failed to check for updates: ${e.toString()}");
      //  _showUpdateDeniedDialog(context);
    }
  }

  void _showUpdateDeniedDialog(BuildContext context) {
    showDialog(
      context: context,
      barrierDismissible: false,
      builder: (BuildContext context) {
        return AlertDialog(
          title: const Text('Update Available'),
          content: const Text(
              'To continue to use the Robomate+ app, you must update your app to the latest version'),
          actions: [
            TextButton(
              child: const Text('Update'),
              onPressed: () {
                updateCheck();
              },
            ),
          ],
        );
      },
    );
  }

  void tabletView() {
    final double deviceWidth = MediaQuery.of(context).size.width;
    if (deviceWidth > 600) {
      SystemChrome.setPreferredOrientations([
        DeviceOrientation.landscapeLeft,
        DeviceOrientation.landscapeRight,
      ]);
    } else {
      SystemChrome.setPreferredOrientations([
        DeviceOrientation.portraitUp,
        DeviceOrientation.portraitDown,
      ]);
    }
  }

  Future<void> goToSubjectDetailsScreen(
      SubjectListModel? subject, int index) async {
    if (_bloc.state.isSubscriptionExpired) {
      popupSubscriptionExpired();
    } else {
      final result;
      try {
        var emailId = pref.userEmail;

        SessionManager.instance.selectedSubject = subject;
        try {
          SessionManager.instance.selectedSubjectIndex = index;
        } catch (e) {
          AppLogger.log(e.toString());
        }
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
}

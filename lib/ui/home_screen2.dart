import 'dart:convert';

import 'package:dio/dio.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:robomate/bloc/home_bloc.dart';
import 'package:robomate/bloc/schedule_bloc.dart';
import 'package:robomate/cubits/home_screen_cubit/home_screen_cubit.dart';
import 'package:robomate/helpers/app_common.dart';
import 'package:robomate/helpers/app_helper.dart';
import 'package:robomate/helpers/app_message.dart';
import 'package:robomate/models/product_model.dart';
import 'package:robomate/routes/routes.dart';
import 'package:robomate/ui/drawer_screen.dart';
import 'package:robomate/ui/widgets/banner_view.dart';
import 'package:robomate/ui/widgets/live_status_screen.dart';
import 'package:robomate/ui/widgets/menu_container.dart';
import 'package:robomate/ui/widgets/progress_indicator.dart';
import 'package:robomate/ui/widgets/subject_list_item_container.dart';
import 'package:robomate/ui/youtube_videos/free_course_screen.dart';
import 'package:robomate/utils/base64_util.dart';
import 'package:robomate/utils/enums/sub_scription_type.dart';
import 'package:robomate/utils/keys.dart';
import 'package:robomate/utils/session_manager.dart';
import 'package:skeletonizer/skeletonizer.dart';
import 'package:sprintf/sprintf.dart';
import 'package:url_launcher/url_launcher.dart';

class HomeScreen2 extends BasePage {
  const HomeScreen2({Key? key}) : super(key: key);

  @override
  State<HomeScreen2> createState() => _HomeScreen2State();
}

class _HomeScreen2State extends BaseState<HomeScreen2>
    with WidgetsBindingObserver {
  HomeBloc _bloc = HomeBloc();
  late HomeScreenCubit _initialBloc;
  late HomeScreenCubit courseContainerBloc;
  late HomeScreenCubit _homeScreenCubit1;
  late HomeScreenCubit _homeScreenCubit2;
  late HomeScreenCubit _homeScreenCubit3;
  late HomeScreenCubit _homeScreenCubit4;
  late HomeScreenCubit _homeScreenCubit5;
  late ProgressDialog _progressDialog;
  ScheduleBloc? scheduleBloc;
  BuildContext? _dialogContext;
  @override
  void initState() {
    super.initState();

    // blocs
    _bloc = context.read<HomeBloc>();
    scheduleBloc = context.read<ScheduleBloc>();

    _initialBloc = HomeScreenCubit();
    courseContainerBloc = HomeScreenCubit();
    _homeScreenCubit1 = HomeScreenCubit();
    _homeScreenCubit2 = HomeScreenCubit();
    _homeScreenCubit3 = HomeScreenCubit();
    _homeScreenCubit4 = HomeScreenCubit();
    _homeScreenCubit5 = HomeScreenCubit();
    // WidgetsBinding.instance.addObserver(this);
    _progressDialog = ProgressDialog(context);
    // call events
    _initialBloc.postLogin();

    _homeScreenCubit1.callSyncSettingService();
    _homeScreenCubit2.getProductBanner();
    courseContainerBloc.getContentRatingAndTestRanking(context);
    _homeScreenCubit4.getSubjectList();
    _homeScreenCubit5.subscribeBanner();
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    _bloc.close();
    scheduleBloc!.close();
    _initialBloc.close();
    courseContainerBloc.close();
    _homeScreenCubit1.close();
    _homeScreenCubit2.close();
    _homeScreenCubit3.close();
    _homeScreenCubit4.close();
    _homeScreenCubit5.close();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      resizeToAvoidBottomInset: false,
      appBar: appBar(context),
      drawer: AppDrawer(mContext: context),
      body: BlocListener<HomeScreenCubit, HomeScreenState>(
        bloc: _initialBloc,
        listener: (context, state) {
          AppLogger.debug(tag: "TAG", message: "STATE $state");
          if (state is PostLoginCompleted) {
            _homeScreenCubit1.getCoursePath();
          }
          if (state is GetCouresePathInitState) {
            _progressDialog.showAlertDialog();
          }
          if (state is GetCouresePathCompletedState) {
            _progressDialog.dimissDialog();
            _homeScreenCubit1.downloadCourse(
              url: state.coursePath,
              destinationFileName: state.destinationFileName,
            );
          }
          if (state is DownloadInitiated) {
            _progressDialog.showAlertDialog();
          }
          if (state is DownloadProgress) {
            _progressDialog.dimissDialog();
            _dialogContext = context;
            showProgressDialog(context, state.progress);
          }
          if (state is DownloadCompleted) {
            closeProgressDialog();

            _homeScreenCubit1.unzipAndDeleteFile(
              state.destinationFileName,
              state.directory,
            );
          }
          if (state is UnzippingInitiated) {
            _progressDialog.showAlertDialog(
                message: "Please wait for a while, we're setting up!");
          }
          if (state is UnzippingCompleted) {
            _progressDialog.dimissDialog();
          }
        },
        child: SingleChildScrollView(
          child: Column(
            children: [
              buildCourseContainer(),
              if (SessionManager.instance.selectedProduct
                      .getSubscriptionType() ==
                  SubScriptionType.MTCLASSROOM.getStringName)
                buildSchedule(),
              BlocBuilder(
                bloc: _homeScreenCubit2,
                builder: (context, state) {
                  if (state is BannerPicsState) {
                    return BannerView(banners: state.response.banner!);
                  } else {
                    return Skeletonizer(
                      enabled: true,
                      child: Container(
                        height:
                            AppHelper.instance.isTablet(context) ? 33.h : 200,
                        margin: const EdgeInsets.symmetric(horizontal: 0.0),
                        decoration: BoxDecoration(
                          borderRadius: BorderRadius.circular(0.0),
                          image: DecorationImage(
                            fit: AppHelper.instance.isTablet(context)
                                ? BoxFit.contain
                                : BoxFit.cover,
                            image: const AssetImage(
                                    "assets/images/ic_banner_1.jpeg")
                                as ImageProvider,
                          ),
                        ),
                      ),
                    );
                  }
                },
              ),
              vSpace(20),
              buildSubjectList(),
              MenuContainer(mContext: context),
              vSpace(20),
              BlocBuilder<HomeScreenCubit, HomeScreenState>(
                builder: (context, state) {
                  if (state is FreeCourseListState) {
                    if (state.tbcntList != null &&
                        state.tblistList != null &&
                        state.tbcntList!.isNotEmpty &&
                        state.tblistList!.isNotEmpty) {
                      return const FreeCourseList();
                    } else {
                      return const SizedBox.shrink();
                    }
                  } else {
                    return const SizedBox.shrink();
                  }
                },
              ),
              vSpace(60),
            ],
          ),
        ),
      ),
      floatingActionButton: Column(
        mainAxisAlignment: MainAxisAlignment.end,
        children: [
          FloatingActionButton(
            onPressed: () async {
              makeCall();
            },
            backgroundColor: Colors.green,
            elevation: 10.0,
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
          const SizedBox(height: 10),
          BlocBuilder<HomeScreenCubit, HomeScreenState>(
            bloc: courseContainerBloc,
            builder: (context, state) {
              if (state is SubscriptionDetailsState) {
                if (state.qrScannerEnable) {
                  return FloatingActionButton(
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
                    onPressed: () async {
                      // Navigate to the QR scanner screen and wait for the result
                      final result = await Navigator.pushNamed(
                          context, Routes.qrScannerScreen);

                      // Handle the returned QR code result
                      if (result != null && result is String) {
                        handleQRCodeReturn(result);
                      }
                    },
                  );
                } else {
                  return const SizedBox.shrink();
                }
              } else {
                return const SizedBox.shrink();
              }
            },
          )
        ],
      ),
    );
  }

  // Widgets
  PreferredSizeWidget appBar(BuildContext context) {
    return AppBar(
      backgroundColor: primaryColor,
      title: GestureDetector(
        onTap: () {
          showDialog(
            context: context,
            builder: (context) {
              return const LiveStatusScreen();
            },
          );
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
              onPressed: () => handleSyncActionBar(),
              icon: const Icon(
                Icons.cloud_sync,
                color: Colors.white,
              ),
            ),
            BlocBuilder<HomeScreenCubit, HomeScreenState>(
              bloc: _homeScreenCubit1,
              builder: (context, state) {
                if (state is SyncDataState) {
                  return Positioned(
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
                        borderRadius: const BorderRadius.all(
                          Radius.circular(20),
                        ),
                      ),
                      child: Center(
                        child: Text(
                          state.syncCount,
                          style:
                              const PoppinsTextStyle.medium(color: Colors.white)
                                  .size12(),
                        ),
                      ),
                    ),
                  );
                } else {
                  return const SizedBox.shrink();
                }
              },
            ),
          ],
        ),
      ],
    );
  }

  Widget buildCourseContainer() {
    return BlocBuilder<HomeScreenCubit, HomeScreenState>(
      bloc: courseContainerBloc,
      builder: (context, state) {
        final currentCourse = SessionManager.instance.selectedProduct;
        print(currentCourse.productName);
        if (state is SubscriptionDetailsState) {
          return InkWell(
            onTap: () async {
              final result = await Navigator.pushNamed(
                  context, Routes.subscribedCourseScreen);
              if (result != null && result == true) {
                setState(() {
                  _bloc.getContentRatingAndTestRanking(context);
                  _homeScreenCubit4.getSubjectList();
                  // productDownload();
                  // checkDatabaseVersion();
                });
              }
            },
            child: Container(
              color: lightYellow,
              child: Row(
                children: [
                  Expanded(
                    flex: 6,
                    child: ListTile(
                      dense: true,
                      leading: Text(
                        "Ɣ",
                        style: TextStyle(
                          fontFamily: 'Robo',
                          fontSize: 22.sp,
                          color: brownColor,
                        ),
                      ),
                      title: Text(
                        currentCourse.productName ?? "",
                        style:
                            const PoppinsTextStyle.medium().size15().copyWith(
                                  color: brownColor,
                                ),
                      ),
                      subtitle: (state.subscriptionRemaining != "")
                          ? Text(
                              state.subscriptionRemaining ?? "",
                              style: const PoppinsTextStyle.light()
                                  .size14()
                                  .copyWith(color: brownColor),
                            )
                          : null,
                    ),
                  ),
                  if (state.subscribeButton)
                    Expanded(
                      flex: 2,
                      child: Padding(
                        padding: const EdgeInsets.all(8.0),
                        child: OutlinedButton(
                          onPressed: buyButtonHandled,
                          child: Text(
                            state.subscribeButtonText,
                            style: const PoppinsTextStyle.light()
                                .size14()
                                .copyWith(color: brownColor),
                          ),
                        ),
                      ),
                    )
                ],
              ),
            ),
          );
        } else {
          final currentCourse = SessionManager.instance.selectedProduct;
          return InkWell(
            onTap: () async {
              final result = await Navigator.pushNamed(
                  context, Routes.subscribedCourseScreen);
              if (result != null && result == true) {
                setState(() {
                  _bloc.getContentRatingAndTestRanking(context);
                  // productDownload();
                  // checkDatabaseVersion();
                });
              }
            },
            child: Container(
              color: lightYellow,
              child: Row(
                children: [
                  Expanded(
                    flex: 6,
                    child: ListTile(
                      dense: true,
                      leading: Text(
                        "Ɣ",
                        style: TextStyle(
                          fontFamily: 'Robo',
                          fontSize: 22.sp,
                          color: brownColor,
                        ),
                      ),
                      title: Text(
                        currentCourse.productName ?? "",
                        style:
                            const PoppinsTextStyle.medium().size15().copyWith(
                                  color: brownColor,
                                ),
                      ),
                    ),
                  ),
                ],
              ),
            ),
          );
        }
      },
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

  Widget buildSubjectList() {
    return BlocBuilder<HomeScreenCubit, HomeScreenState>(
      bloc: _homeScreenCubit4,
      // buildWhen: (prev, current) => current is SubjectsListState,
      builder: (context, state) {
        if (state is SubjectsListState) {
          return SizedBox(
            height: 20.h,
            width: 100.w,
            child: (state.subjectList!.isEmpty)
                ? const Card(
                    elevation: 0,
                    borderOnForeground: true,
                    margin: EdgeInsets.symmetric(horizontal: 15, vertical: 10),
                    child: Center(
                      child: Text("No Subjects"),
                    ),
                  )
                : ListView.builder(
                    scrollDirection: Axis.horizontal,
                    itemCount: state.subjectList?.length,
                    itemBuilder: (context, index) {
                      return SubjectListItem(
                        subject: state.subjectList?.elementAt(index),
                      );
                    },
                  ),
          );
        }
        if (state is SubjectsListInitState) {
          return SizedBox(
            height: 20.h,
            width: 100.w,
            child: ListView.separated(
              scrollDirection: Axis.horizontal,
              itemCount: 4,
              padding: const EdgeInsets.only(left: 10, right: 10, bottom: 10),
              separatorBuilder: (context, index) => const SizedBox(width: 5),
              itemBuilder: (context, index) {
                return Skeletonizer(
                  enabled: true,
                  child: Container(
                    height: AppHelper.instance.isTablet(context) ? 33.h : 200,
                    width: context.mediaQuery.size.width * 0.35,
                    decoration: BoxDecoration(
                      borderRadius: BorderRadius.circular(10),
                      image: DecorationImage(
                        fit: AppHelper.instance.isTablet(context)
                            ? BoxFit.contain
                            : BoxFit.cover,
                        image:
                            const AssetImage("assets/images/ic_banner_1.jpeg")
                                as ImageProvider,
                      ),
                    ),
                  ),
                );
              },
            ),
          );
        } else {
          return SizedBox(
            height: 20.h,
            width: 100.w,
            child: ListView.builder(
              scrollDirection: Axis.horizontal,
              itemCount: 1,
              itemBuilder: (context, index) {
                return SizedBox(
                  width: context.mediaQuery.size.width * 0.35,
                  child: const Card(
                    child: Center(
                      child: Text("No Item"),
                    ),
                  ),
                );
              },
            ),
          );
        }
      },
    );
  }

  // Methods
  goToMySchedulePage() async {
    if (!(SessionManager.instance.selectedProduct.isOnline ?? true)) {
      showLoader(context);
      await scheduleBloc!.initData().then((value) {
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

      Navigator.of(context).pushNamed(
        Routes.showPremiumFeatureScreen,
        arguments: {"pageViewValue": str, "position": 2},
      );
    }
  }

  void checkDatabaseVersion() {}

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

  void handleSyncActionBar() {
    if (isConnectionAvailable) {
      showLoader(context);
      _bloc.handleSyncActionBar().then((value) {
        hideLoader(context);
        if (value) {
          Navigator.of(context).pushNamed(Routes.synchronizeScreen);
        }
      });
    } else {
      AppMessage.errorMessage("Internet connection unavailable.");
    }
  }

  void makeCall() async {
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

  void goToQRVideoScreen(Map<String, dynamic> ar) {
    Navigator.pushNamed(context, Routes.qrVideoScreen, arguments: ar);
  }

  void goToFullYoutubeVideoScreen(Map<String, dynamic>? arguments) {
    Navigator.pushNamed(context, Routes.youtubeFullVideoScreen,
        arguments: arguments);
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

  Future<void> playInternalVideo(String keyData) async {
    try {
      /* Map<String, dynamic> jsonObject = jsonDecode(
           keyData);
       var url = jsonObject["url"];*/
      var key = Keys.qrScannerTempKey;
      String? strDecJson =
          await Base64Utils.callDartEncryption(keyData, key, key);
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
      // bool hasToken = response?.hasToken ?? false;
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

  void showProgressDialog(BuildContext context, double progress) {
    showDialog(
      context: context,
      barrierDismissible: false, // Prevent dismissing by tapping outside
      builder: (BuildContext context) {
        return AlertDialog(
          title: const Text('Downloading'),
          content: Column(
            mainAxisSize: MainAxisSize
                .min, // Make dialog size just big enough for its content
            children: [
              SizedBox(
                height: 20, // Height for progress indicator
                child: LinearProgressIndicator(
                  value: progress, // Value should be between 0.0 and 1.0
                ),
              ),
              const SizedBox(height: 10), // Space between elements
              Text('${(progress * 100).toStringAsFixed(0)}%'),
            ],
          ),
          actions: [
            TextButton(
              onPressed: () {
                Navigator.of(context).pop(); // Close the dialog
              },
              child: const Text('Cancel'),
            ),
          ],
        );
      },
    );
  }

  void closeProgressDialog() {
    if (_dialogContext != null) {
      Navigator.of(_dialogContext!).pop(); // Close the dialog
      _dialogContext = null; // Reset the dialog context
    }
  }
}

import 'dart:developer';

import 'package:connectivity_plus/connectivity_plus.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:intl/intl.dart';
import 'package:keep_screen_on/keep_screen_on.dart';
import 'package:robomate/models/VNoteModel.dart';
import 'package:robomate/ui/widgets/gamification_view.dart';
import 'package:robomate/utils/html_datas.dart';
import 'package:robomate/utils/listener/test_display_click_listener.dart';
import 'package:robomate/utils/listener/video_click_listener.dart';
import 'package:sprintf/sprintf.dart';
import 'package:video_player/video_player.dart';
import 'package:webview_flutter/webview_flutter.dart';
import '../../bloc/home_bloc.dart';
import '../../bloc/subject_details/video_play_bloc.dart';
import '../../chewie_lib/src/chewie_player.dart';
import '../../helpers/app_common.dart';
import '../../helpers/app_message.dart';
import '../../klt/features/answers/bloc/answer_bloc.dart';
import '../../klt/features/answers/model/answer_model.dart';
import '../../klt/features/welcome/bloc/welcome_bloc.dart';
import '../../klt/features/welcome/model/welcome_model.dart';
import '../../klt/util/rate_dialog.dart';
import '../../models/product_content_details_model.dart';
import '../../models/product_model.dart';
import '../../models/test_model.dart';
import '../../routes/routes.dart';
import '../../utils/session_manager.dart';
import '../../utils/utils.dart';
import '../widgets/test_item_container.dart';

class VideoPlayScreen extends BasePage {
  const VideoPlayScreen({super.key});

  @override
  State<VideoPlayScreen> createState() => _VideoPlayScreenState();
}

class _VideoPlayScreenState extends BaseState<VideoPlayScreen>
    with SingleTickerProviderStateMixin
    implements TestDisplayClickListener, VideoClickListener {
  late VideoPlayBloc _bloc;
  final connectivityResult = Connectivity().checkConnectivity();

  final DateFormat formateDMYH = DateFormat('dd MMM yyyy HH:mm:ss');

  String? AVFileUrlOnline;
  WebViewController webViewController = WebViewController();
  String? avFileUrlOffline;
  String? playableUrl;
  var arg;
  VideoPlayerController? _videoPlayerController;
  ChewieController? _chewieController;

  String viewType = "videoplayer";
  late HomeBloc homeBloc;

  bool _isVideoCompleted = false; // Add this flag
  int i = 0;
  String _internalVideoUrl = '';

  @override
  void initState() {
    _enableWakeLock();
    homeBloc = context.read<HomeBloc>();
    _bloc = context.read<VideoPlayBloc>();
    Future.delayed(const Duration(milliseconds: 10)).then((value) {
      arg = context.arguments as Map?;
      initVideoController();
    });

    Map<String, dynamic> eventValue = {
      "Course_code": SessionManager.instance.selectedProduct.courseCode,
      "Course_name": SessionManager.instance.selectedProduct.courseCode,
      "Subject_code": SessionManager.instance.selectedSubject?.subjectCode,
      "Subject_name": SessionManager.instance.selectedSubject?.subjectName,
      "Subject_display_name":
          SessionManager.instance.selectedSubject?.subjectDisplayName,
      "video_view_count": _bloc.state.viewText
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

    super.initState();
  }

  @override
  void didUpdateWidget(covariant VideoPlayScreen oldWidget) {
    AppLogger.log("didUpdateWidget");

    super.didUpdateWidget(oldWidget);
  }

  // @override
  // void deactivate() {
  //   _disableWakeLock();
  //   AppLogger.log("deactivate");
  // _bloc.updateVideoPauseStatus(
  //     videoTimePosition:
  //         _videoPlayerController?.value.position.inMilliseconds ?? 1000);
  // _videoPlayerController?.removeListener(_onVideoPlayerChanged);
  //   _videoPlayerController?.dispose();
  //   _chewieController?.dispose();
  //   super.deactivate();
  // }

  @override
  void dispose() {
    _disableWakeLock();

    _bloc.updateVideoPauseStatus(
        videoTimePosition:
            _videoPlayerController?.value.position.inMilliseconds ?? 1000);
    _bloc.updateCacheVideoState();
    _bloc.clear();
    _videoPlayerController?.removeListener(_onVideoPlayerChanged);
    _videoPlayerController?.dispose();
    _chewieController?.dispose();

    super.dispose();
  }

  _enableWakeLock() {
    try {
      KeepScreenOn.turnOn();
    } catch (_) {}
  }

  _disableWakeLock() {
    try {
      KeepScreenOn.turnOff();
    } catch (_) {}
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: context.deviceType() == ScreenType.mobile
          ? buildAppBar(context, arg)
          : null,
      body: BlocBuilder<VideoPlayBloc, VideoPlayState>(
        bloc: _bloc,
        builder: (context, state) {
          return state.htmlUrl != null
              ? state.isHtmlContentAvl == true
                  ? WebViewWidget(
                      controller: webViewController
                        ..loadRequest(
                          Uri.parse(state.htmlUrl.toString()),
                        ),
                    )
                  : WebViewWidget(
                      controller: webViewController
                        ..loadHtmlString(
                          HTMLDatas.loadHTMLData(
                            state.htmlUrl.toString(),
                            true,
                          ),
                        ),
                    )
              : buildOrientation(state);
        },
      ),
      // floatingActionButton: buildBuyNow(),
    );
  }

  buildOrientation(VideoPlayState state) {
    return state.playableUrl?.isNotEmpty == true
        ? buildOrientationBuilder(state)
        : buildEmpty();
  }

  buildOrientationBuilder(VideoPlayState state) {
    if (context.deviceType() == ScreenType.tablet) {
      initVideoController();
    }
    return OrientationBuilder(
        builder: (BuildContext context, Orientation orientation) {
      return buildOrientationItem(state);
    });
  }

  buildOrientationItem(VideoPlayState state) {
    return Column(
      mainAxisSize: MainAxisSize.max,
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        buildVideoView(state),
        Padding(
          padding: const EdgeInsets.all(8.0),
          child: Text(
              "${SessionManager.instance.selectedChapterModule?.moduleDisplayName}",
              style: const TextStyle(
                      fontFamily: "OpenSans",
                      color: Colors.black,
                      fontWeight: FontWeight.bold)
                  .size16() //const PoppinsTextStyle.medium(color: Colors.black).size16(),
              ),
        ),
        state.isLoading == true
            ? const AppLoader()
            : buildBottomContainer(state),
        const Divider(
          color: Colors.black54,
        ),
        buildTestList(state)
      ],
    );
  }

  buildEmpty() {
    return Container(
      color: Colors.white70,
      child: Column(
        children: [
          const Expanded(
              flex: 6,
              child: Text(
                "ß",
                style: TextStyle(
                    fontFamily: "Robo", fontSize: 300, color: Colors.black45),
              )),
          Flexible(
            flex: 1,
            child: Text(
              "No Module Selected",
              style:
                  const PoppinsTextStyle.medium(color: Colors.black45).size14(),
            ),
          ),
          Flexible(
            flex: 1,
            child: Text(
              "Please select a chapter/module to view the lecture.",
              style:
                  const PoppinsTextStyle.medium(color: Colors.black45).size14(),
            ),
          )
        ],
      ),
    );
  }

  buildVideoView(VideoPlayState state) {
    // if (Platform.isIOS) {
    //   return SizedBox(
    //     height: context.deviceType() == ScreenType.mobile ? 25.5.h : 32.h,
    //     width: 100.w,
    //     child: NativeVideoPlayerView(
    //       onViewReady: (controller) async {
    //         final videoSource = await VideoSource.init(
    //           path: playableUrl!,
    //           type: VideoSourceType.network,
    //         );
    //         await controller.loadVideoSource(videoSource);
    //       },
    //     ),
    //   );
    // } else {
    return SizedBox(
      height: context.deviceType() == ScreenType.mobile ? 25.5.h : 32.h,
      width: 100.w,
      child: _chewieController != null
          ? Chewie(
              controller: _chewieController!,
              listener: this,
            )
          : Container(
              color: Colors.black,
            ),
    );
    // }
  }

  buildBottomContainer(VideoPlayState state) {
    return Container(
      height: context.deviceType() == ScreenType.mobile ? 11.h : 13.h,
      width: 100.w,
      margin: const EdgeInsets.symmetric(horizontal: 15, vertical: 10),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Column(
            mainAxisAlignment: MainAxisAlignment.start,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                "${state.avLecture?.elementAtOrNull(0)?.dimension2 ?? ""} : ${state.avLecture?.elementAtOrNull(0)?.dimension2Value ?? ""}  ${state.avLecture?.elementAtOrNull(0)?.dimension2Unit ?? ""}",
                style: const PoppinsTextStyle.medium(color: Colors.black45)
                    .size14(),
              ),
              vSpace(0.5.h),
              Text(
                "${state.avLecture?.elementAtOrNull(0)?.dimension3 ?? ""} : ${state.avLecture?.elementAtOrNull(0)?.dimension3Value ?? ""}  ${state.avLecture?.elementAtOrNull(0)?.dimension3Unit ?? ""}",
                style: const PoppinsTextStyle.medium(color: Colors.black45)
                    .size14(),
              ),
              vSpace(0.5.h),
              Text(
                sprintf("View: %1\$s", [state.viewText ?? 0]),
                style: const PoppinsTextStyle.medium(color: Colors.black45)
                    .size14(),
              )
            ],
          ),
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              /* Column(
                mainAxisAlignment: MainAxisAlignment.start,
                children: [
                  SizedBox(
                      height: 45, width: 35, child: circularWithOutProgress()),
                  //circularProgressWithText(percentage: 10)),
                  vSpace(0.3.h),
                  Text(
                    "Save\nOffline",
                    style: const PoppinsTextStyle.medium().size12(),
                  ),
                ],
              ),*/
              hSpace(3.h),
              InkWell(
                  onTap: () {
                    handleRateVideo(myRating: state.overAllRating);
                  },
                  child: Column(
                    children: [
                      if (!(state.showSampleRate == true)) buildMyRating(state),
                      buildRatingContainer(state),
                    ],
                  ))
            ],
          ),
        ],
      ),
    );
  }

  buildRatingContainer(VideoPlayState state) {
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
        vSpace(0.3.h),
        Text(
          "Rate\nVideo",
          style: const PoppinsTextStyle.medium().size12(),
        ),
      ],
    );
  }

  buildMyRating(VideoPlayState state) {
    int? rating = int.tryParse(state.overAllRating ?? "4");

    String myRatingIcon = switch (rating) {
      1 => "Ğ",
      2 => "Ģ",
      3 => "ĭ",
      4 => "ī",
      5 => "Ĩ",
      _ => "ī"
    };

    return Text(myRatingIcon,
        style: TextStyle(
            fontFamily: "Robo",
            color: HexColor.fromHex("#76D046"),
            fontSize: 14));
  }

  buildVideoRatingText(String text) {
    return Text(text,
        style: PoppinsTextStyle.medium(color: HexColor.fromHex("#76D046"))
            .size14());
  }

  buildTestList(VideoPlayState state) {
    return Expanded(
      child: ListView.builder(
          itemCount: state.avLectureTest?.length,
          itemBuilder: (context, index) {
            return TestItemContainer(
              lectureTest: state.avLectureTest?.elementAt(index),
              listener: this,
            );
          }),
    );
  }

  AppBar buildAppBar(BuildContext context, Map? arg) {
    return AppBar(
      shadowColor: HexColor.fromHex(
          SessionManager.instance.selectedSubject?.subjectColor ?? ""),
      elevation: 0,
      flexibleSpace: Image.asset(
        "assets/images/subject_bg.png",
        fit: BoxFit.cover,
      ),
      backgroundColor: HexColor.fromHex(
          SessionManager.instance.selectedSubject?.subjectColor ?? ""),
      title: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text("${SessionManager.instance.selectedSubject?.subjectDisplayName}",
              style: const TextStyle(
                      fontFamily: "OpenSans", color: Colors.white)
                  .size16() //const PoppinsTextStyle.medium(color: Colors.white).size16(),
              ),
          Text("${(arg?["chapterModuleDisplayName"] as String?)}",
              style: const TextStyle(
                      fontFamily: "OpenSans", color: Colors.white)
                  .size16() //const PoppinsTextStyle.medium(color: Colors.white).size16(),
              ),
        ],
      ),
      leading: IconButton(
        icon: const Icon(Icons.arrow_back_ios_new, color: Colors.white),
        onPressed: () {
          Navigator.pop(context);
        },
      ),
      actions: [
        Padding(
          padding: const EdgeInsets.all(8.0),
          child: InkWell(
            onTap: () {
              handleGamification();
            },
            child: Image.asset(
              "assets/images/coinbag.png",
              height: 35,
              width: 35,
            ),
          ),
        ),
        Stack(
          children: [
            IconButton(
              onPressed: () {
                handleSyncActionBar();
              },
              icon: const Text(
                "S",
                style: TextStyle(
                  fontFamily: 'Robo',
                  fontSize: 25,
                  color: Colors.white,
                ),
              ),
            ),
            if (homeBloc.state.syncCountIsVisible)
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
                      homeBloc.state.syncCountValue ?? "",
                      style: const PoppinsTextStyle.medium(color: Colors.white)
                          .size12(),
                    ),
                  ),
                ),
              )
          ],
        )
      ],
    );
  }

  Widget circularProgressWithText({required int percentage}) {
    var value = percentage / 100.0;
    var size = 42.0;

    return Stack(
      alignment: AlignmentDirectional.center,
      children: <Widget>[
        Center(
          child: SizedBox(
            width: size,
            height: size,
            child: CircularProgressIndicator(
              strokeWidth: 3,
              value: value,
            ),
          ),
        ),
        const Center(
            child: Text(
          "D",
          style: TextStyle(
              fontFamily: 'Robo', fontSize: 30, color: Colors.black54),
        )),
      ],
    );
  }

  Widget circularWithOutProgress() {
    var size = 35.0;
    return Stack(
      alignment: AlignmentDirectional.center,
      children: <Widget>[
        Center(
          child: Image.asset(
            'assets/images/circular.png',
            height: size,
            width: size,
            fit: BoxFit.cover,
          ),
        ),
        const Center(
            child: Text(
          "D",
          style: TextStyle(
              fontFamily: 'Robo', fontSize: 20, color: Colors.black54),
        )),
      ],
    );
  }

  Widget buildBuyNow() {
    return Container(
      height: 75.0,
      width: 75.0,
      color: Colors.transparent,
      child: FloatingActionButton(
          onPressed: () => buyNowTapHandle(context),
          backgroundColor: redDarkColor,
          shape:
              RoundedRectangleBorder(borderRadius: BorderRadius.circular(50)),
          child: Text(
            "BuyNow",
            style: const PoppinsTextStyle.medium(color: Colors.white).size14(),
          )),
    );
  }

  buyNowTapHandle(BuildContext context) {
    if (pref.subscribeButtonText?.trim().equalsIgnoreCase("BUY") ?? true) {
      checkAndOpenStorePage(context, SessionManager.instance.selectedProduct);
    } else {
      renew(context, SessionManager.instance.selectedProduct);
    }
  }

  checkAndOpenStorePage(BuildContext context, ProductModel? selectedProduct) {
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
    AppLogger.log("checkAndOpenStorePage url  : $url");
  }

  renew(BuildContext context, ProductModel? selectedProduct) {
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
    goToStorePage(context, url);
    AppLogger.log("renew url  : $url");
  }

  void goToStorePage(BuildContext context, String? url) {
    Navigator.of(context)
        .pushNamed(Routes.appStoreScreen, arguments: {'url': url});
  }

  handleGamification() {
    AppLogger.log("handleGamification");
    showDialog(
        context: context,
        builder: (context) {
          return const PopScope(
              canPop: true, // prevent back
              child: AlertDialog(content: GamificationScreen()));
        }).then((value) {});
  }

  setupWebController() {
    webViewController.enableZoom(false);
    webViewController.setJavaScriptMode(JavaScriptMode.unrestricted);
    webViewController.setNavigationDelegate(
      NavigationDelegate(
        onPageStarted: (String url) {
          showLoader(context);
        },
        onProgress: (int progress) {
          hideLoader(context);
        },
        onPageFinished: (String url) {
          hideLoader(context);
        },
        onWebResourceError: (WebResourceError error) {
          hideLoader(context);
        },
      ),
    );
  }

  initVideoController() {
    if (i <= 0 ||
        !(_internalVideoUrl.equalsIgnoreCase(_bloc.state.playableUrl))) {
      if (_videoPlayerController != null) {
        _videoPlayerController?.pause();
        _bloc.updateVideoPauseStatus(
            videoTimePosition:
                _videoPlayerController?.value.position.inMilliseconds ?? 1000);
        _videoPlayerController?.removeListener(_onVideoPlayerChanged);
        _videoPlayerController?.dispose();
        if (_chewieController != null) {
          _chewieController?.dispose();
        }
      }

      AVFileUrlOnline = _bloc.state.avFileUrlOnline;
      late String videoUrl;
      late bool? isHasToken;
      late String authUrl;
      List<VNotesModel>? vNoteList = [];
      int? videoPosition = 0;
      videoUrl = _bloc.state.playableUrl ?? "";
      isHasToken = _bloc.state.isHasToken;
      authUrl = _bloc.state.authUrl ?? "";
      vNoteList = _bloc.state.vNoteList;
      videoPosition = _bloc.state.videoPosition;

      _internalVideoUrl = videoUrl;
      if (videoUrl.isNotEmpty) {
        ++i;
      }
      log(videoUrl);
      AppLogger.log("_videoPlayerController  url : $videoUrl");
      final encodedUrl = Uri.encodeFull(videoUrl);

      _videoPlayerController = VideoPlayerController.networkUrl(
        Uri.parse(encodedUrl),
        isHasToken: isHasToken,
        authUrl: authUrl,
        subTitleUrl: "",
        httpHeaders: {
          "Accept-Ranges": "bytes",
          "Authorization":
              "Bearer=eyJhbGciOiJIUzI1NiIsInR5cCI6IkpXVCJ9.eyJpc3MiOiJ4YW5nZXJzIiwiYXVkIjoiZ2xvYmFsIn0.9lTRfUnuHLT_trgieF5fGqIyMMPR_Vcseu_ppNMZA1E",
        },
      )
        ..addListener(_onVideoPlayerChanged)
        ..initialize().then(
          (_) {
            // _chewieController = ChewieController(
            //   videoPlayerController: _videoPlayerController!,
            //   aspectRatio: 16 / 9,
            //   autoPlay: false,
            //   looping: true,
            //   allowMuting: false,
            //   allowedScreenSleep: false,
            //   fullScreenByDefault: false,
            //   showControls: true,
            //   showRevision: true,
            //   showVNote: true,
            //   showFullScreenButton: true,
            //   vNoteList: vNoteList ?? [],
            // );
            setState(() {
              // _videoPlayerController?.seekTo(
              //     Duration(milliseconds: videoPosition?.toInt() ?? 1000));
              // _videoPlayerController?.play();
              // _videoPlayerController?.setLooping(false);
            });
          },
          onError: (e) {
            log("error--->${e.toString()}");
          },
        );
      log("INITILATION COMPLETED");
    }
  }

  void _onVideoPlayerChanged() {
    if (_videoPlayerController?.value.isCompleted == true &&
        !_isVideoCompleted) {
      AppLogger.log("_onVideoPlayerChanged is completed ");

      if (_bloc.state.viewText == 0) {
        handleRateVideo();
      }
      _bloc.setVideoCompleteData(
          _videoPlayerController?.value, arg?["chapterCode"] as String?);
      _isVideoCompleted = true;
    }
    log("_videoPlayerController COMPLETED");
  }

  @override
  void testClick(ProductContentDetailModel? model, bool isTest) async {
    Map<String, dynamic> eventValue = {
      "test_name": model?.productContentDisplayName,
    };
    if (isTest) {
      eventValue["Action_performed"] = "test_started";
    } else {
      eventValue["Action_performed"] = "test_solution_viewed";
      eventValue["solution_viewed"] = "Yes";
    }
    Utils.AFLogEvent("Test_Assessment", eventValue);
    Utils.FALogEvent("Test_Assessment", eventValue);
    Utils.FLlogEvent("Test_Assessment", eventValue);
    if (isTest) {
      _videoPlayerController?.pause();
      goToTestWelcomeScreen(model);
    } else {
      TestModel? test = await _bloc.getTestCodeWiseTestList(model, isTest);

      if (!isEmpty(test?.paperQuestionCode)) {
        if (model?.testAttemptCount != null && model?.testAttemptCount != 0) {
          goToTestDisplayScreen(model, test);
        } else {
          AppMessage.errorMessage(
              "Hi, you have not attempted the Test. Please attempt the test and then view the solution.");
        }
      } else {
        AppMessage.errorMessage(
            "Hi, you have not attempted the Test. Please attempt the test and then view the solution.");
      }
    }
  }

  goToTestWelcomeScreen(ProductContentDetailModel? model) {
    BlocProvider.of<KTWelcomeBloc>(context).add(
      KTWelcomePassDataEvent(
          data: KTWelcomeModel(
              noOfQuestion: !isEmpty(model?.dimension2Value)
                  ? int.tryParse(model?.dimension2Value ?? "0")
                  : 0,
              testCategory: model?.testCategoryName ?? "N/A",
              chapterCode: model?.chapterCode ?? "N/A",
              testDisplayName: model?.productContentDisplayName ?? "N/A",
              contentTypeCode: model?.contentTypeCode ?? "N/A",
              testCode: model?.testCode ?? "N/A",
              productContentCode: model?.productContentCode ?? "N/A",
              duration: !isEmpty(model?.dimension3Value)
                  ? int.parse(model?.dimension3Value ?? "0")
                  : 0,
              testTypeCode: model?.contentTypeCode ?? "",
              solutionStatus: model?.solutionStatus ?? "",
              isQuestionChanged: model?.isQuestionUpdated ?? false),
          color: "#CC3644"),
    );

    Navigator.of(context).pushNamed(Routes.testWelcomeScreen, arguments: null);
  }

  @override
  void revisionAddClick(bool isRemoveInRevision) {
    AppMessage.showAddRevisionListDialog(context, isRemoveInRevision);
  }

  @override
  void revisionRemoveClick(bool isRemoveInRevision) {
    AppLogger.log("revisionRemoveClick");
    showRemoveAlert(isRemoveInRevision);
  }

  showRemoveAlert(bool isRemoveInRevision) {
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
    await _bloc.deleteRevisionListItem(isRemoveInRevision);
  }

  void handleSyncActionBar() {
    if (isConnectionAvailable) {
      showLoader(context);
      homeBloc.handleSyncActionBar().then((value) {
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

  @override
  void addVNoteClick(VNotesModel vNote, List<VNotesModel> vNoteList) {
    showVNoteDialog(vNote, vNoteList);
  }

  showVNoteDialog(VNotesModel vNote, List<VNotesModel> vNoteList) {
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
    await _bloc.handleVNoteItem(vNoteList, vNote, false, "");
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
    await _bloc.handleVNoteItem(vNoteList, vNote, true, "add");
  }

  Future<void> handleUpdateNotes(
      VNotesModel vNote, List<VNotesModel> vNoteList, String note) async {
    vNote.createdDate = formateDMYH.format(DateTime.now());
    vNote.noteText = note;
    for (var vNoteItem in vNoteList) {
      vNoteItem.createdDate = vNote.createdDate;
      vNote.mode = "upd";
      AppLogger.log("handleVNoteItem update called");

      await _bloc.handleVNoteItem(vNoteList, vNote, true, "upd");
    }
  }

  void handleRateVideo({String? myRating}) {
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
          _bloc.updateRatingInStudentContentActivitySummaryDetails(rating);
          return null;
        });
  }

// todo:Linn  navigate to testDisplayScreen
  void goToTestDisplayScreen(
      ProductContentDetailModel? model, TestModel? test) {
    //  if(_videoPlayerController!=null) {
    _videoPlayerController?.pause();
    //  }

    KTAnswerModel answerModel = KTAnswerModel.wrapFromChapter(
        test: test ?? TestModel(),
        product: model ?? ProductContentDetailModel());

    BlocProvider.of<KTAnswerBloc>(context).add(
      KTAnswerSetDataEvent(model: answerModel),
    );

    Navigator.of(context).pushNamed(Routes.testAnswersScreen, arguments: null);
  }

  @override
  void fullScreen(bool setFullScreen) {}
}

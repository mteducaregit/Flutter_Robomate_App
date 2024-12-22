import 'dart:developer';

import 'package:flutter/services.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:native_video_player/native_video_player.dart';
import 'package:robomate/bloc/home_bloc.dart';
import 'package:robomate/bloc/subject_details/video_play_bloc.dart';
import 'package:robomate/helpers/app_common.dart';
import 'package:robomate/helpers/app_message.dart';
import 'package:robomate/klt/features/answers/bloc/answer_bloc.dart';
import 'package:robomate/klt/features/answers/model/answer_model.dart';
import 'package:robomate/klt/features/welcome/bloc/welcome_bloc.dart';
import 'package:robomate/klt/features/welcome/model/welcome_model.dart';
import 'package:robomate/models/VNoteModel.dart';
import 'package:robomate/models/product_content_details_model.dart';
import 'package:robomate/models/test_model.dart';
import 'package:robomate/routes/routes.dart';
import 'package:robomate/utils/video_player_utils/ios_player_controllers.dart';
import 'package:robomate/utils/listener/native_player_listener.dart';
import 'package:robomate/utils/video_player_utils/ios_video_screen_common_methods.dart';
import 'package:robomate/ui/widgets/ios_videoplayer_fullscreen.dart';
import 'package:robomate/ui/widgets/test_item_container.dart';
import 'package:robomate/ui/widgets/video_player_screen_widgets.dart';
import 'package:robomate/utils/html_datas.dart';
import 'package:robomate/utils/listener/test_display_click_listener.dart';
import 'package:robomate/utils/listener/video_click_listener.dart';
import 'package:robomate/utils/session_manager.dart';
import 'package:robomate/utils/utils.dart';
import 'package:sprintf/sprintf.dart';
import 'package:volume_controller/volume_controller.dart';
import 'package:webview_flutter/webview_flutter.dart';

class IOSVideoPlayerScreen extends BasePage {
  const IOSVideoPlayerScreen({super.key});

  @override
  State<IOSVideoPlayerScreen> createState() => _IOSVideoPlayerScreenState();
}

class _IOSVideoPlayerScreenState extends BaseState<IOSVideoPlayerScreen>
    implements TestDisplayClickListener, VideoClickListener {
  late VideoPlayerScreenWidgets videoPlayerScreenWidgets;
  late HomeBloc homeBloc;
  late VideoPlayBloc _bloc;
  late IosVideoScreenCommonMethods playerCommonMethods;

  WebViewController webViewController = WebViewController();
  NativeVideoPlayerController? _controller;
  bool isPlaying = false;
  int videoPlayingTime = 0;
  int videoDuration = 0;
  bool loader = true;
  List<VNotesModel> vNoteList = [];
  var arg;
  VideoPlayerListenerManager? _listenerManager;
  String? videoURL;

  @override
  void initState() {
    super.initState();
    homeBloc = context.read<HomeBloc>();
    _bloc = context.read<VideoPlayBloc>();
    playerCommonMethods = IosVideoScreenCommonMethods(bloc: _bloc);
    playerCommonMethods.init(pref);
  }

  @override
  void addVNoteClick(VNotesModel vNote, List<VNotesModel> vNoteList) {
    playerCommonMethods.showVNoteDialog(context, vNote, vNoteList);
  }

  @override
  void revisionAddClick(bool isAddedInRevision) {
    AppLogger.log("revisionAddClick");
    AppMessage.showAddRevisionListDialog(context, isAddedInRevision);
  }

  @override
  void revisionRemoveClick(bool isRemoveInRevision) {
    AppLogger.log("revisionRemoveClick");
    playerCommonMethods.showRemoveAlert(
        isRemoveInRevision: isRemoveInRevision, context: context);
  }

  @override
  void fullScreen(bool setFullScreen) {}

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
      _controller?.pause();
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

  void goToTestDisplayScreen(
      ProductContentDetailModel? model, TestModel? test) {
    //  if(_videoPlayerController!=null) {
    _controller?.pause();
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
  void didChangeDependencies() {
    super.didChangeDependencies();
    arg = ModalRoute.of(context)?.settings.arguments as Map?;
    videoPlayerScreenWidgets = VideoPlayerScreenWidgets(
      context,
      homeBloc,
      isConnectionAvailable,
    );
  }

  @override
  void dispose() {
    if (_controller != null) {
      _controller!.stop();
    }

    SystemChrome.setPreferredOrientations([
      DeviceOrientation.portraitUp,
      DeviceOrientation.portraitDown,
    ]);
    _listenerManager?.removeListeners();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: context.deviceType() == ScreenType.mobile
          ? videoPlayerScreenWidgets.buildAppBar(arg)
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
              : playerWidget(state);
        },
      ),
    );
  }

  Widget playerWidget(VideoPlayState state) {
    Size size = MediaQuery.of(context).size;
    return Column(
      children: [
        Stack(
          children: [
            if (loader)
              Positioned(
                top: size.height * 0.11,
                left: size.width * 0.45,
                child: const CircularProgressIndicator(),
              ),
            AspectRatio(
              aspectRatio: 16 / 9,
              child: NativeVideoPlayerView(
                onViewReady: _initController,
              ),
            ),
            PlayerControlWidgets(
              isFullScreen: false,
              controller: _controller,
              isPlaying: isPlaying,
              vNoteList: vNoteList,
              listener: this,
              videoDuration: formatDuration(videoDuration),
              videoPlayingTime: formatDuration(videoPlayingTime),
              onPlayTap: () async {
                if (_listenerManager != null) {
                  _listenerManager!.togglePlayPause();
                }
              },
              onSeek: (value) async {
                setState(() {
                  loader = true;
                  videoPlayingTime = value.toInt();
                });
                await _controller?.seekTo(value.toInt());
                setState(() {
                  loader = false;
                });
              },
              onTapFullScreen: () async {
                final currentPosition =
                    _controller?.playbackInfo?.position ?? 0;
                _controller?.pause();
                setState(() {
                  isPlaying = false;
                });

                if (!context.mounted) return;

                final returnedPosition = await Navigator.push<int>(
                  context,
                  PageRouteBuilder(
                    pageBuilder: (context, animation, secondaryAnimation) =>
                        IosVideoplayerFullscreen(
                      vNoteList: vNoteList.isNotEmpty ? vNoteList : [],
                      currentPosition: currentPosition,
                      url: videoURL ?? "",
                    ),
                    transitionsBuilder:
                        (context, animation, secondaryAnimation, child) {
                      return FadeTransition(opacity: animation, child: child);
                    },
                    transitionDuration: const Duration(milliseconds: 200),
                  ),
                );

                if (returnedPosition != null) {
                  await _controller?.seekTo(returnedPosition);
                  _listenerManager?.togglePlayPause();

                  setState(() {
                    videoPlayingTime = returnedPosition;
                    isPlaying = true;
                  });
                  setState(() {}); //don't remove, play icon won't get update
                }
              },
            )
          ],
        ),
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
                    playerCommonMethods.handleRateVideo(
                      context: context,
                      myRating: state.overAllRating,
                    );
                  },
                  child: Column(
                    children: [
                      if (!(state.showSampleRate == true))
                        playerCommonMethods.buildMyRating(state),
                      playerCommonMethods.buildRatingContainer(state),
                    ],
                  ))
            ],
          ),
        ],
      ),
    );
  }

  Future<void> _initController(NativeVideoPlayerController controller) async {
    _controller = controller;

    VolumeController()
        .getVolume()
        .then((volume) => _controller?.setVolume(volume));

    _listenerManager = VideoPlayerListenerManager(
      controller: controller,
      context: context,
      onLoaderComplete: () {
        setState(() {
          loader = false;
        });
      },
      onVideoDurationUpdate: (duration) {
        setState(() {
          videoDuration = duration;
        });
      },
      onPlaybackPositionUpdate: (currentPosition) {
        setState(() {
          videoPlayingTime = currentPosition;
        });
      },
      onPlaybackEndUpdate: (playingStatus) {
        setState(() {
          isPlaying = playingStatus;
        });
        _controller?.stop();
      },
      onPlayPauseUpdate: (playingStatus) {
        setState(() {
          isPlaying = playingStatus;
        });
      },
    );
    await _loadVideoSource();
  }

  Future<void> _loadVideoSource() async {
    final videoSource = await _createVideoSource();
    await _controller?.loadVideoSource(videoSource);
  }

  Future<VideoSource> _createVideoSource() async {
    String? videoUrl = playerCommonMethods.getVideoUrl();
    List<VNotesModel>? vNotesModel = playerCommonMethods.vNoteList();

    setState(() {
      videoURL = videoUrl;
      vNoteList = vNotesModel ?? [];
    });

    return VideoSource.init(
      path: videoUrl ?? "-",
      type: VideoSourceType.network,
      headers: {
        "Accept-Encoding": "gzip",
        "Authorization":
            "Bearer=eyJhbGciOiJIUzI1NiIsInR5cCI6IkpXVCJ9.eyJpc3MiOiJ4YW5nZXJzIiwiYXVkIjoiZ2xvYmFsIn0.9lTRfUnuHLT_trgieF5fGqIyMMPR_Vcseu_ppNMZA1E",
      },
    );
  }
}

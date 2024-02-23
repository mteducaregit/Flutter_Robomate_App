import 'package:chewie/chewie.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:simple_circular_progress_bar/simple_circular_progress_bar.dart';
import 'package:video_player/video_player.dart';

import '../../bloc/subject_details/subject_detail_bloc.dart';
import '../../bloc/subject_details/video_play_bloc.dart';
import '../../helpers/app_common.dart';
import '../../utils/session_manager.dart';
import '../widgets/test_item_container.dart';

class VideoPlayScreen extends BasePage {
  const VideoPlayScreen({super.key});

  @override
  State<VideoPlayScreen> createState() => _VideoPlayScreenState();
}

class _VideoPlayScreenState extends BaseState<VideoPlayScreen>
    with SingleTickerProviderStateMixin {
  final VideoPlayBloc _bloc = VideoPlayBloc();

  late VideoPlayerController _videoPlayerController;
  ChewieController? _chewieController;
  @override
  void initState() {
    initVideoController();
    _bloc.getContentTypeCode(
        modelCode:
            SessionManager.instance.selectedChapterModule?.moduleCode ?? "");
    super.initState();
  }

  @override
  Widget build(BuildContext context) {
    final arg = context.arguments as Map?;
    return Scaffold(
      appBar: buildAppBar(context, arg),
      body: BlocBuilder<VideoPlayBloc, VideoPlayState>(
          bloc: _bloc,
          builder: (context, state) {
            return Column(
              mainAxisSize: MainAxisSize.max,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                SizedBox(
                  height: 30.h,
                  width: 100.w,
                  child: _videoPlayerController.value.isInitialized
                      ? AspectRatio(
                          aspectRatio: _videoPlayerController.value.aspectRatio,
                          child: VideoPlayer(_videoPlayerController),
                        )
                      : Container(
                          child: Text("Video is not intitialized"),
                        ),
                ),
                Text(
                  "   ${SessionManager.instance.selectedChapterModule?.moduleDisplayName}",
                  style: const PoppinsTextStyle.medium(color: Colors.black)
                      .size16(),
                ),
                Container(
                  height: 11.h,
                  width: 100.w,
                  margin: EdgeInsets.symmetric(horizontal: 15, vertical: 10),
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Column(
                        mainAxisAlignment: MainAxisAlignment.start,
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            "Size : 11.1 MB",
                            style: PoppinsTextStyle.medium().size14(),
                          ),
                          vSpace(0.5.h),
                          Text(
                            "Duration : 4.12 Minutes",
                            style: PoppinsTextStyle.medium().size14(),
                          ),
                          vSpace(0.5.h),
                          Text(
                            "View : 0",
                            style: PoppinsTextStyle.medium().size14(),
                          )
                        ],
                      ),
                      Row(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Column(
                            children: [
                              Container(
                                  height: 45,
                                  width: 35,
                                  child: circularWithOutProgress()),
                              //circularProgressWithText(percentage: 10)),
                              vSpace(0.3.h),
                              Text(
                                "Save\nOffline",
                                style: PoppinsTextStyle.medium().size14(),
                              ),
                            ],
                          ),
                          hSpace(5.w),
                          Column(
                            children: [
                              const Text(
                                "ĩ",
                                style: TextStyle(
                                    fontFamily: 'Robo',
                                    fontSize: 30,
                                    color: Colors.black54),
                              ),
                              vSpace(0.3.h),
                              Text(
                                "Rate\nVideo",
                                style: PoppinsTextStyle.medium().size14(),
                              ),
                            ],
                          )
                        ],
                      ),
                    ],
                  ),
                ),
                const Divider(
                  color: Colors.black54,
                ),
                Expanded(
                  child: ListView.builder(
                      itemCount: state.avLectureTest?.length,
                      itemBuilder: (context, index) {
                        return TestItemContainer(
                            lectureTest: state.avLectureTest?.elementAt(index));
                      }),
                )
              ],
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
          Text(
            "${SessionManager.instance.selectedSubject?.subjectDisplayName}",
            style: const PoppinsTextStyle.medium(color: Colors.white).size16(),
          ),
          Text(
            "${arg?["chapterModuleDisplayName"]}",
            style: const PoppinsTextStyle.medium(color: Colors.white).size16(),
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
            onTap: () {},
            child: Image.asset(
              "assets/images/coinbag.png",
              height: 35,
              width: 35,
            ),
          ),
        ),
        Padding(
          padding: const EdgeInsets.all(8.0),
          child: InkWell(
            onTap: () {},
            child: const Text("S",
                style: TextStyle(
                    fontFamily: 'Robo', fontSize: 25, color: Colors.white)),
          ),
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
        Center(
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
        Center(
            child: Text(
          "D",
          style: TextStyle(
              fontFamily: 'Robo', fontSize: 20, color: Colors.black54),
        )),
      ],
    );
  }

  initVideoController() {
    _videoPlayerController = VideoPlayerController.networkUrl(Uri.parse(
        "https://8842eac4f101491e8444895ff77a5be0.azureedge.net/f257cfce-1990-4ada-bcd7-41ade28d7eac/Module_01.ism/manifest(format=m3u8-aapl)"))
      ..initialize().then((_) {
        _chewieController = ChewieController(
          videoPlayerController: _videoPlayerController,
          aspectRatio: 16 / 9,
          autoPlay: false,
          looping: true,
          allowMuting: false,
          allowedScreenSleep: false,
          fullScreenByDefault: false,
          showControls: true,
        );
        setState(() {
          _chewieController!.play();
        });
      }, onError: (e) {
        AppLogger.log("error--->${e.toString()}");
      });
  }
}

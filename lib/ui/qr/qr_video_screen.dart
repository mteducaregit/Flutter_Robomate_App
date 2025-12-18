import 'dart:convert';

import 'package:mtcomman/models/VNoteModel.dart';
import 'package:robomate_video_player/robomate_video_player.dart';

import '../../chewie_lib/src/chewie_player.dart';
import 'package:mtcomman/helpers/app_common.dart';
import '../../utils/listener/video_click_listener.dart';

class QRVideoScreen extends BasePage {
  const QRVideoScreen({super.key});

  @override
  State<QRVideoScreen> createState() => _QRVideoScreenState();
}

class _QRVideoScreenState extends BaseState<QRVideoScreen>   with SingleTickerProviderStateMixin
    implements  VideoClickListener {
  VideoPlayerController? _videoPlayerController;
  ChewieController? _chewieController;
  String? AVFileUrlOnline;
  String? avFileUrlOffline;
  String? playableUrl;
  var arg;

  @override
  void initState() {
    Future.delayed(const Duration(milliseconds: 100)).then((value) {
      arg =   context.arguments as Map?;
      initVideoController();
    });

    super.initState();
  }
  @override
  Widget build(BuildContext context) {
    return  Scaffold(
      body:  _chewieController != null
          ? Chewie(
        controller: _chewieController!,
        listener: this,
      )
          : Container(
        color: Colors.black,
      ),
    );
  }

  @override
  void addVNoteClick(VNotesModel vNote, List<VNotesModel> vNoteList) {
  }

  @override
  void revisionAddClick(bool isAddedInRevision) {
  }

  @override
  void revisionRemoveClick(bool isRemoveInRevision) {
  }

  initVideoController() {

      _videoPlayerController = VideoPlayerController.networkUrl(
        Uri.parse( arg["videoUrl"]),
        isHasToken:  arg["isHasToken"] ,
        authUrl:  arg["authUrl"],
        subTitleUrl: arg["subTitleUrl"]
      )
        ..initialize().then((_) {
          _chewieController = ChewieController(
              videoPlayerController: _videoPlayerController!,
              aspectRatio: 16 / 9,
              autoPlay: false,
              looping: true,
              allowMuting: false,
              allowedScreenSleep: false,
              fullScreenByDefault: false,
              showControls: true,
              showRevision:  false,
              showVNote: false,
              showFullScreenButton: true,
              vNoteList: []
          );
          setState(() {
            _videoPlayerController?.seekTo(Duration(milliseconds: int.tryParse(
                arg?["videoPosition"].toString() ?? "1000") ?? 1000));
            _videoPlayerController?.play();
            _videoPlayerController?.setLooping(false);
          });
        }, onError: (e) {
          AppLogger.log("error--->${e.toString()}");
        });
    }

  @override
  void fullScreen(bool setFullScreen) {
  }
}

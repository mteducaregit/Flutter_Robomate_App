import 'dart:developer';

import 'package:flutter/services.dart';
import 'package:native_video_player/native_video_player.dart';
import 'package:robomate/bloc/home_bloc.dart';
import 'package:robomate/helpers/app_common.dart';
import 'package:robomate/ui/widgets/ios_player_controllers.dart';
import 'package:robomate/ui/widgets/ios_videoplayer_fullscreen.dart';
import 'package:robomate/ui/widgets/video_player_screen_widgets.dart';
import 'package:robomate/utils/utils.dart';
import 'package:volume_controller/volume_controller.dart';

class IOSVideoPlayerScreen extends BasePage {
  const IOSVideoPlayerScreen({super.key});

  @override
  State<IOSVideoPlayerScreen> createState() => _IOSVideoPlayerScreenState();
}

class _IOSVideoPlayerScreenState extends BaseState<IOSVideoPlayerScreen> {
  NativeVideoPlayerController? _controller;

  bool isAutoplayEnabled = false;
  bool isPlaybackLoopEnabled = false;
  bool isPlaying = false;
  bool showControls = false;
  int videoPlayingTime = 0;
  int videoDuration = 0;
  late VideoPlayerScreenWidgets videoPlayerScreenWidgets;
  late HomeBloc homeBloc;
  bool loader = true;
  var arg;

  @override
  void initState() {
    super.initState();
    homeBloc = HomeBloc();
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

  void _removeAllListeners() {
    _controller?.onPlaybackStatusChanged
        .removeListener(_onPlaybackStatusChanged);
    _controller?.onPlaybackPositionChanged
        .removeListener(_onPlaybackPositionChanged);
    _controller?.onPlaybackSpeedChanged.removeListener(_onPlaybackSpeedChanged);
    _controller?.onVolumeChanged.removeListener(_onPlaybackVolumeChanged);
    _controller?.onPlaybackReady.removeListener(_onPlaybackReady);
    _controller?.onPlaybackEnded.removeListener(_onPlaybackEnded);
    _controller?.onError.removeListener(_onError);
  }

  @override
  void dispose() {
    _removeAllListeners();
    _controller = null;

    SystemChrome.setPreferredOrientations([
      DeviceOrientation.portraitUp,
      DeviceOrientation.portraitDown,
    ]);

    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    Size size = MediaQuery.of(context).size;
    return Scaffold(
      appBar: context.deviceType() == ScreenType.mobile
          ? videoPlayerScreenWidgets.buildAppBar(arg)
          : null,
      body: Column(
        children: [
          Stack(
            children: [
              if (loader)
                Positioned(
                  top: size.height * 0.11,
                  left: size.width * 0.45,
                  child: const CircularProgressIndicator(),
                ),
              InkWell(
                onTap: () {
                  print("----------");
                },
                child: AspectRatio(
                  aspectRatio: 16 / 9,
                  child: NativeVideoPlayerView(
                    onViewReady: _initController,
                  ),
                ),
              ),
              PlayerControlWidgets(
                showControls: showControls,
                controller: _controller,
                isPlaying: isPlaying,
                videoDuration: formatDuration(videoDuration),
                videoPlayingTime: formatDuration(videoPlayingTime),
                onPlayTap: playPause,
                onSeek: (value) async {
                  setState(() {
                    loader = true;
                    videoPlayingTime = value.toInt();
                  });
                  await _controller?.seekTo(value.toInt());
                },
                onTapFullScreen: () async {
                  Navigator.push(
                    context,
                    MaterialPageRoute(
                      builder: (context) => IosVideoplayerFullscreen(
                        controller: _controller,
                        videoPlayer: NativeVideoPlayerView(
                          onViewReady: _initController,
                        ),
                      ),
                    ),
                  );
                },
              )
            ],
          ),
        ],
      ),
    );
  }

  Future<void> _initController(NativeVideoPlayerController controller) async {
    _controller = controller;
    _controller?.setVolume(80);
    VolumeController()
        .getVolume()
        .then((volume) => _controller?.setVolume(volume));

    _controller?.onPlaybackStatusChanged.addListener(_onPlaybackStatusChanged);
    _controller?.onPlaybackPositionChanged
        .addListener(_onPlaybackPositionChanged);
    _controller?.onPlaybackSpeedChanged.addListener(_onPlaybackSpeedChanged);
    _controller?.onVolumeChanged.addListener(_onPlaybackVolumeChanged);
    _controller?.onPlaybackReady.addListener(_onPlaybackReady);
    _controller?.onPlaybackEnded.addListener(_onPlaybackEnded);
    _controller?.onError.addListener(_onError);

    await _loadVideoSource();
  }

  Future<void> _loadVideoSource() async {
    final videoSource = await _createVideoSource();
    await _controller?.loadVideoSource(videoSource);
  }

  Future<VideoSource> _createVideoSource() async {
    return VideoSource.init(
      // path:
      //     "https://ep-sream-shd-mkio.eastus.streaming.mediakind.com/6a68af0a-ea3b-4bf0-8055-fbfa6f26306c/01.mp4",
      path:
          "https://www.sample-videos.com/video321/mp4/720/big_buck_bunny_720p_1mb.mp4",
      // path:
      //     "https://ep-sream-shd-mkio.eastus.streaming.mediakind.com/66f86dfd-7f8b-4a93-9f7f-24b519c1d23f/2_6_1.ism/video_82280.m3u8(encryption=cbc)",

      type: VideoSourceType.network,
      headers: {
        "Accept-Encoding": "gzip",
        "Authorization":
            "Bearer=eyJhbGciOiJIUzI1NiIsInR5cCI6IkpXVCJ9.eyJpc3MiOiJ4YW5nZXJzIiwiYXVkIjoiZ2xvYmFsIn0.9lTRfUnuHLT_trgieF5fGqIyMMPR_Vcseu_ppNMZA1E",
      },
    );
  }

  void _onPlaybackReady() {
    int duration = _controller?.videoInfo?.duration ?? 0;
    setState(() {
      loader = false;
      videoDuration = duration;
    });
  }

  void _onPlaybackStatusChanged() {
    setState(() {
      showControls = true;
    });
  }

  void _onPlaybackPositionChanged() {
    int currentPosition = _controller?.playbackInfo?.position ?? 0;
    setState(() {
      videoPlayingTime = currentPosition;
      showControls = true;
    });
  }

  void _onPlaybackSpeedChanged() {
    setState(() {
      showControls = true;
    });
  }

  void _onPlaybackVolumeChanged() {
    setState(() {
      showControls = true;
    });
  }

  void _onPlaybackEnded() {
    setState(() {
      showControls = true;
      isPlaying = false;
    });
  }

  void _onError() {
    final error = _controller?.playbackInfo!.error;
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text('An error occurred: $error')),
    );
  }

  void playPause() {
    _controller?.isPlaying().then((isPlaying) {
      if (isPlaying) {
        _controller?.pause();
        setState(() {
          this.isPlaying = false;
        });
      } else {
        _controller?.play();
        setState(() {
          this.isPlaying = true;
        });
      }
    });
  }
}

import 'dart:developer';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:native_video_player/native_video_player.dart';
import 'package:robomate/bloc/subject_details/video_play_bloc.dart';
import 'package:robomate/helpers/app_message.dart';
import 'package:robomate/models/VNoteModel.dart';
import 'package:robomate/utils/listener/native_player_listener.dart';
import 'package:robomate/utils/listener/video_click_listener.dart';
import 'package:robomate/utils/utils.dart';
import 'package:robomate/utils/video_player_utils/ios_player_controllers.dart';
import 'package:robomate/utils/video_player_utils/ios_video_screen_common_methods.dart';
import 'package:volume_controller/volume_controller.dart';

class IosVideoplayerFullscreen extends StatefulWidget {
  final String url;
  final List<VNotesModel> vNoteList;
  final int? currentPosition;

  const IosVideoplayerFullscreen({
    Key? key,
    required this.url,
    required this.vNoteList,
    this.currentPosition,
  }) : super(key: key);

  @override
  State<IosVideoplayerFullscreen> createState() =>
      _IosVideoplayerFullscreenState();
}

class _IosVideoplayerFullscreenState extends State<IosVideoplayerFullscreen>
    implements VideoClickListener {
  bool isPlaying = false;
  int videoPlayingTime = 0;
  int videoDuration = 0;
  bool loader = true;
  late VideoPlayBloc _bloc;
  late IosVideoScreenCommonMethods playerCommonMethods;
  VideoPlayerListenerManager? _listenerManager;
  NativeVideoPlayerController? _controller;
  List<VNotesModel> vNoteList = [];
  var arg;

  @override
  void initState() {
    super.initState();
    _bloc = context.read<VideoPlayBloc>();
    playerCommonMethods = IosVideoScreenCommonMethods(bloc: _bloc);
    _setupScreen();
  }

  void _setupScreen() {
    SystemChrome.setPreferredOrientations([
      DeviceOrientation.landscapeLeft,
      DeviceOrientation.landscapeRight,
    ]);
    SystemChrome.setEnabledSystemUIMode(SystemUiMode.immersiveSticky);
  }

  @override
  Widget build(BuildContext context) {
    return PopScope(
      onPopInvoked: (val) {
        _handleBackPress();
      },
      child: Scaffold(
        resizeToAvoidBottomInset: true,
        body: Container(
          height: MediaQuery.of(context).size.height,
          width: MediaQuery.of(context).size.width,
          color: Colors.black,
          child: SafeArea(
            child: Stack(
              children: [
                Center(
                  child: AspectRatio(
                    aspectRatio: 16 / 9,
                    child: NativeVideoPlayerView(
                      onViewReady: _initController,
                    ),
                  ),
                ),
                if (loader) ...[
                  const Center(
                    child: CircularProgressIndicator(),
                  ),
                ] else ...[
                  _buildControls(),
                ],
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildControls() {
    return Positioned(
      bottom: 0,
      left: 0,
      right: 0,
      child: PlayerControlWidgets(
        isFullScreen: true,
        controller: _controller,
        isPlaying: isPlaying,
        vNoteList: widget.vNoteList,
        videoDuration: formatDuration(videoDuration),
        videoPlayingTime: formatDuration(videoPlayingTime),
        onPlayTap: _handlePlayPause,
        onSeek: _handleSeek,
        listener: this,
        onTapFullScreen: () {
          // Navigator.pop(context);
          _handleBackPress();
        },
      ),
    );
  }

  Future<void> _handlePlayPause() async {
    await _listenerManager!.togglePlayPause();
    // Update the playing state after toggle
    final newPlayingState = await _controller?.isPlaying() ?? false;
    print(newPlayingState);
    setState(() {
      isPlaying = newPlayingState;
    });
  }

  Future<void> _handleSeek(double value) async {
    print(value);
    setState(() {
      loader = true;
      videoPlayingTime = value.toInt();
    });
    await _controller?.seekTo(value.toInt());
    setState(() {
      loader = false;
    });
  }

  Future<bool> _handleBackPress() async {
    // Save the current position before exiting fullscreen
    final currentPosition = _controller?.playbackInfo?.position ?? 0;

    // Reset screen orientation
    SystemChrome.setPreferredOrientations([
      DeviceOrientation.portraitUp,
      DeviceOrientation.portraitDown,
    ]);
    SystemChrome.setEnabledSystemUIMode(
      SystemUiMode.manual,
      overlays: SystemUiOverlay.values,
    );

    // Pop with current position
    Navigator.of(context).pop(currentPosition);
    return true;
  }

  @override
  void dispose() {
    _controller?.stop();
    _listenerManager?.removeListeners();
    super.dispose();
  }

  @override
  void addVNoteClick(VNotesModel vNote, List<VNotesModel> vNoteList) {
    playerCommonMethods.showVNoteDialog(context, vNote, vNoteList);
  }

  @override
  void revisionAddClick(bool isAddedInRevision) {
    AppMessage.showAddRevisionListDialog(context, isAddedInRevision);
  }

  @override
  void revisionRemoveClick(bool isRemoveInRevision) {
    playerCommonMethods.showRemoveAlert(
      isRemoveInRevision: isRemoveInRevision,
      context: context,
    );
  }

  @override
  void fullScreen(bool setFullScreen) {}

  Future<void> _initController(NativeVideoPlayerController controller) async {
    _controller = controller;
    VolumeController()
        .getVolume()
        .then((volume) => _controller?.setVolume(volume));
    _listenerManager = VideoPlayerListenerManager(
      controller: controller,
      context: context,
      onLoaderComplete: () async {
        _controller?.seekTo(widget.currentPosition ?? 0);
        await controller.play();
        setState(() {
          isPlaying = true;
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
      },
      onPlayPauseUpdate: (playingStatus) {
        setState(() {
          isPlaying = playingStatus;
        });
      },
    );

    await _loadVideoSource();

    // await _controller?.seekTo(widget.currentPosition ?? 0);
    // setState(() {
    //   isPlaying = isPlaying;
    //   videoPlayingTime = _controller?.playbackInfo?.position ?? 0;
    //   videoDuration = _controller!.videoInfo?.duration ?? 0;
    // });
  }

  Future<void> _loadVideoSource() async {
    final videoSource = await _createVideoSource();
    await _controller?.loadVideoSource(videoSource);
  }

  Future<VideoSource> _createVideoSource() async {
    log("URL ${widget.url}");
    return VideoSource.init(
      path: widget.url,
      type: VideoSourceType.network,
      headers: {
        "Accept-Encoding": "gzip",
        "Authorization":
            "Bearer=eyJhbGciOiJIUzI1NiIsInR5cCI6IkpXVCJ9.eyJpc3MiOiJ4YW5nZXJzIiwiYXVkIjoiZ2xvYmFsIn0.9lTRfUnuHLT_trgieF5fGqIyMMPR_Vcseu_ppNMZA1E",
      },
    );
  }
}

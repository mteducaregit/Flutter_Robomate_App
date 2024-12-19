import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:native_video_player/native_video_player.dart';
import 'package:robomate/ui/base/base_page.dart';
import 'package:robomate/ui/widgets/ios_player_controllers.dart';
import 'package:robomate/utils/utils.dart';

class IosVideoplayerFullscreen extends BasePage {
  final Widget videoPlayer;
  final NativeVideoPlayerController? controller;
  const IosVideoplayerFullscreen({
    super.key,
    required this.videoPlayer,
    required this.controller,
  });

  @override
  State<IosVideoplayerFullscreen> createState() =>
      _IosVideoplayerFullscreenState();
}

class _IosVideoplayerFullscreenState
    extends BaseState<IosVideoplayerFullscreen> {
  @override
  void initState() {
    super.initState();
    SystemChrome.setPreferredOrientations([
      DeviceOrientation.landscapeRight,
      DeviceOrientation.landscapeLeft,
    ]);
  }

  @override
  Widget build(BuildContext context) {
    return PopScope(
      onPopInvoked: (val) async {
        await SystemChrome.setPreferredOrientations([
          DeviceOrientation.portraitUp,
        ]);
        await SystemChrome.setEnabledSystemUIMode(SystemUiMode.edgeToEdge);
        return;
      },
      child: Scaffold(
        body: Stack(
          children: [
            widget.videoPlayer,
            PlayerControlWidgets(
              showControls: true,
              controller: widget.controller,
              isPlaying: false,
              videoDuration: formatDuration(560),
              videoPlayingTime: formatDuration(20),
              onPlayTap: () {},
              onSeek: (value) async {
                setState(() {
                  // loader = true;
                  // videoPlayingTime = value.toInt();
                });
                await widget.controller?.seekTo(value.toInt());
              },
              onTapFullScreen: () async {
                Navigator.pop(context);
              },
            )
          ],
        ),
      ),
    );
  }
}

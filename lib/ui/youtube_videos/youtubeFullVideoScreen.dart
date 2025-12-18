import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter/services.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:youtube_player_iframe/youtube_player_iframe.dart';

import '../../bloc/youtube_bloc.dart';
import 'package:mtcomman/helpers/app_common.dart';
import 'package:mtcomman/models/demo_video_model.dart';

class YoutubeFullVideoScreen extends BasePage {
  const YoutubeFullVideoScreen({super.key});

  @override
  State<YoutubeFullVideoScreen> createState() => _YoutubeFullVideoScreenState();
}

class _YoutubeFullVideoScreenState extends BaseState<YoutubeFullVideoScreen> {
  YoutubePlayerController? _controller;

  @override
  void initState() {
    super.initState();
    Future.delayed(const Duration(milliseconds: 100)).then((value) {
      setupData();
    });
  }

  setupData() {
    final arg = context.arguments as Map;
    setupYoutubeController(arg['videoId']);
  }

  @override
  Widget build(BuildContext context) {
    return _controller != null
        ? YoutubePlayerScaffold(
        controller: _controller!,
        builder: (context, player) {
          return Scaffold(
            body: SafeArea(
              child:SizedBox(width: 100.w, child: player),
            ),
          );
        })
        : Container(
      color: Colors.transparent,
    );
  }


  setupYoutubeController(String videoId) {
    _controller = YoutubePlayerController(
      params: const YoutubePlayerParams(
        showControls: true,
        mute: false,
        showFullscreenButton: true,
        loop: false,
      ),
    );
    _controller?.loadVideoById(videoId: videoId);
    setState(() {});
  }

}

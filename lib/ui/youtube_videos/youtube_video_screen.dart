import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter/services.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:youtube_player_iframe/youtube_player_iframe.dart';

import '../../bloc/youtube_bloc.dart';
import 'package:mtcomman/helpers/app_common.dart';
import 'package:mtcomman/models/demo_video_model.dart';

class YoutubeVideoScreen extends BasePage {
  const YoutubeVideoScreen({super.key});

  @override
  State<YoutubeVideoScreen> createState() => _YoutubeVideoScreenState();
}

class _YoutubeVideoScreenState extends BaseState<YoutubeVideoScreen> {
  YoutubeBloc bloc = YoutubeBloc();
  YoutubePlayerController? _controller;

  @override
  void initState() {
    SystemChrome.setSystemUIOverlayStyle(
        const SystemUiOverlayStyle(statusBarColor: Colors.red));
    Future.delayed(const Duration(milliseconds: 100)).then((value) {
      setupData();
    });
    super.initState();
  }

  setupData() {
    final arg = context.arguments as Map;
    setupYoutubeController(arg['videoId']);
    bloc.saveDataInTbcnt(arg['tbcntList'] as List<Tbcnt>);
  }

  @override
  Widget build(BuildContext context) {
    return _controller != null
        ? YoutubePlayerScaffold(
            autoFullScreen: false,
            controller: _controller!,
            builder: (context, player) {
              return Scaffold(
                appBar: appBar(),
                body: SafeArea(
                  child: BlocBuilder<YoutubeBloc, YoutubeState>(
                      bloc: bloc,
                      builder: (context, state) {
                        return buildLayout(player);
                      }),
                ),
              );
            })
        : Container(
            color: Colors.transparent,
          );
  }

  PreferredSizeWidget appBar() {
    return AppBar(
      shadowColor: Colors.red,
      elevation: 0,
      backgroundColor: Colors.red,
      leading: IconButton(
        icon: const Icon(Icons.arrow_back_ios_new, color: Colors.white),
        onPressed: () => Navigator.of(context).pop(),
      ),
    );
  }

  Widget buildLayout(Widget player) {
    bool isTablet = MediaQuery.of(context).size.width >= 600;
    return isTablet ? buildTabletLayout(player) : buildPhoneLayout(player);
  }

  Column buildTabletLayout(Widget player) {
    return Column(
      children: [
        Expanded(
          flex: 5,
          child: SizedBox(width: 100.w, child: player),
        ),
        bloc.isFullScreen
            ? const Spacer()
            : Expanded(
                flex: 3,
                child: ListView.builder(
                    itemCount: bloc.tbcntList?.length,
                    itemBuilder: (context, index) {
                      return youtubeVideoListItem(
                          bloc.tbcntList?.elementAt(index), index);
                    }),
              )
      ],
    );
  }

  Column buildPhoneLayout(Widget player) {
    return Column(
      children: [
        Expanded(
          flex: 2,
          child: SizedBox(width: 100.w, child: player),
        ),
        bloc.isFullScreen
            ? const Spacer()
            : Expanded(
                flex: 3,
                child: ListView.builder(
                    itemCount: bloc.tbcntList?.length,
                    itemBuilder: (context, index) {
                      return youtubeVideoListItem(
                          bloc.tbcntList?.elementAt(index), index);
                    }),
              )
      ],
    );
  }

  Widget youtubeVideoListItem(Tbcnt? tbcnt, int index) {
    var thumNail = getYoutubeThumbnail(tbcnt?.path ?? '');
    return Container(
      padding: const EdgeInsets.all(10),
      child: GestureDetector(
        onTap: () {
          changeSelectItem(index);
        },
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            videoThumNail(thumNail),
            hSpace(2.h),
            videoDesc(tbcnt),
          ],
        ),
      ),
    );
  }

  Widget videoThumNail(String? thumNail) {
    return ClipRRect(
      borderRadius: BorderRadius.circular(8.0),
      child: CachedNetworkImage(
        height: 100.0,
        width: 100.0,
        imageUrl: thumNail ??
            "https://storage.googleapis.com/gweb-uniblog-publish-prod/original_images/youtube-logo.jpeg",
        placeholder: (context, url) => Image.network(
            "https://storage.googleapis.com/gweb-uniblog-publish-prod/original_images/youtube-logo.jpeg"),
        errorWidget: (context, url, error) => const Icon(Icons.error),
      ),
    );
  }

  Column videoDesc(Tbcnt? tbcnt) {
    return Column(
      mainAxisAlignment: MainAxisAlignment.center,
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            SizedBox(
              width: 10.h,
              child: Text(
                tbcnt?.ccname ?? "",
                maxLines: 2,
                style: const PoppinsTextStyle.medium(color: Colors.black54)
                    .size12(),
                overflow: TextOverflow.ellipsis,
              ),
            ),
            SizedBox(
              width: 10.h,
              child: Text(
                tbcnt?.displayname ?? '',
                maxLines: 2,
                style: const PoppinsTextStyle.medium(color: Colors.pinkAccent)
                    .size12(),
                overflow: TextOverflow.ellipsis,
              ),
            ),
          ],
        ),
        vSpace(2.h),
        SizedBox(
            width: 20.h,
            child: Text(
              tbcnt?.desc ?? '',
              style: const PoppinsTextStyle.semiBold().size12(),
              maxLines: 2,
              overflow: TextOverflow.ellipsis,
            )),
      ],
    );
  }

  changeSelectItem(int index) {
    bloc.selectYoutubeVideoItem(index);
    // Check if the selected video index is within the bounds of the list
    if (bloc.selectedVideoIndex >= 0 &&
        bloc.selectedVideoIndex < bloc.tbcntList.length) {
      var selectedTbcnt = bloc.tbcntList[bloc.selectedVideoIndex];
      var videoId = convertYoutubeUrlToId(selectedTbcnt.path);

      // Check if the videoId is not null or empty before loading
      if (videoId != null && videoId.isNotEmpty) {
        _controller?.loadVideoById(videoId: videoId);
      }
    }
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
    _controller?.setFullScreenListener(
      (isFullScreen) {
        bloc.changeVideoScreenSize(isFullScreen);
      },
    );
    _controller?.loadVideoById(videoId: videoId);
    setState(() {});
  }

  String? getYoutubeThumbnail(String videoUrl) {
    final Uri? uri = Uri.tryParse(videoUrl);
    if (uri == null) {
      return null;
    }
    var id = convertYoutubeUrlToId(videoUrl);
    return 'https://img.youtube.com/vi/${id}/0.jpg';
  }

  String? convertYoutubeUrlToId(String url, {bool trimWhitespaces = true}) {
    if (!url.contains("http") && (url.length == 11)) return url;
    if (trimWhitespaces) url = url.trim();

    for (var exp in [
      RegExp(
          r"^https:\/\/(?:www\.|m\.)?youtube\.com\/watch\?v=([_\-a-zA-Z0-9]{11}).*$"),
      RegExp(
          r"^https:\/\/(?:www\.|m\.)?youtube(?:-nocookie)?\.com\/embed\/([_\-a-zA-Z0-9]{11}).*$"),
      RegExp(r"^https:\/\/youtu\.be\/([_\-a-zA-Z0-9]{11}).*$")
    ]) {
      Match? match = exp.firstMatch(url);
      if (match != null && match.groupCount >= 1) return match.group(1);
    }

    return null;
  }
}

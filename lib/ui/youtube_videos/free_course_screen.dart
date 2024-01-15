import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:robomate/bloc/home_bloc.dart';

import '../../helpers/app_common.dart';
import '../../models/demo_video_model.dart';
import '../../routes/routes.dart';

class FreeCourseList extends BasePage {
  const FreeCourseList({Key? key}) : super(key: key);

  @override
  State<FreeCourseList> createState() => _FreeCourseListState();
}

class _FreeCourseListState extends BaseState<FreeCourseList> {
  late HomeBloc bloc;

  @override
  Widget build(BuildContext context) {
    bloc = BlocProvider.of<HomeBloc>(context);

    return Padding(
      padding: const EdgeInsets.all(10.0),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text("Free Class", style: const PoppinsTextStyle.regular().size16()),
          vSpace(2.h),
          youtubeVideoCourseList(),
          vSpace(2.h),
          youtubeVideoList()
        ],
      ),
    );
  }

  Widget youtubeVideoCourseList() {
    AppLogger.log(
        "listview: tblistList length ${bloc.state.tblistList.length}");
    return SizedBox(
      width: 100.w,
      height: 5.h,
      child: ListView.builder(
        shrinkWrap: true,
        scrollDirection: Axis.horizontal,
        itemCount: bloc.state.tblistList.length,
        itemBuilder: (BuildContext context, int index) {
          AppLogger.log(
              "listview: tblistList ${bloc.state.tblistList.elementAtOrNull(index)?.name.toString()}");
          return TextButton(
              onPressed: () {
                // Navigator.push(context,MaterialPageRoute(builder: (context) => YoutubeAppDemo()));
                selectTbcntList(index);
              },
              child: Text(
                bloc.state.tblistList.elementAtOrNull(index)!.name.toString(),
                style: PoppinsTextStyle.semiBold(
                  color: bloc.state.selectedTbListIndex == index
                      ? Colors.redAccent
                      : Colors.blueAccent,
                ).size16(),
              ));
        },
      ),
    );
  }

  Widget youtubeVideoList() {
    return SizedBox(
      width: 200.w,
      height: 13.h,
      child: ListView.builder(
        shrinkWrap: true,
        scrollDirection: Axis.horizontal,
        itemCount: bloc.state.tbcntList.length,
        itemBuilder: (BuildContext context, int index) {
          return youtubeVideoListItem(bloc.state.tbcntList.elementAt(index));
        },
      ),
    );
  }

  Widget youtubeVideoListItem(Tbcnt tbcnt) {
    var videoId = convertYoutubeUrlToId(tbcnt.path);
    var thumbnail = getYoutubeThumbnail(tbcnt.path);
    return Container(
      padding: const EdgeInsets.all(10),
      child: GestureDetector(
        onTap: () {
          goToYoutubeVideoScreen(videoId, bloc.state.tbcntList);
        },
        child: Row(
          children: [
            ClipRRect(
              borderRadius: BorderRadius.circular(8.0),
              child: CachedNetworkImage(
                height: 100.0,
                width: 100.0,
                imageUrl: thumbnail ??
                    "https://storage.googleapis.com/gweb-uniblog-publish-prod/original_images/youtube-logo.jpeg",
                placeholder: (context, url) => Image.network(
                    "https://storage.googleapis.com/gweb-uniblog-publish-prod/original_images/youtube-logo.jpeg"),
                errorWidget: (context, url, error) => const Icon(Icons.error),
              ),
            ),
            hSpace(2.h),
            Column(
              mainAxisAlignment: MainAxisAlignment.center,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    SizedBox(
                      width: 10.h,
                      child: Text(
                        tbcnt.ccname,
                        maxLines: 2,
                        style:
                            const PoppinsTextStyle.medium(color: Colors.black54)
                                .size12(),
                        overflow: TextOverflow.ellipsis,
                      ),
                    ),
                    SizedBox(
                      width: 10.h,
                      child: Text(
                        tbcnt.displayname,
                        maxLines: 2,
                        style: const PoppinsTextStyle.medium(
                                color: Colors.pinkAccent)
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
                      tbcnt.desc,
                      style: const PoppinsTextStyle.semiBold().size12(),
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                    )),
              ],
            )
          ],
        ),
      ),
    );
  }

  String? getYoutubeThumbnail(String videoUrl) {
    final Uri? uri = Uri.tryParse(videoUrl);
    if (uri == null) {
      return null;
    }
    var id = convertYoutubeUrlToId(videoUrl);
    return 'https://img.youtube.com/vi/$id/0.jpg';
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

  selectTbcntList(int index) async {
    await bloc.getYoutubeTbcntList(index);
  }


  void goToYoutubeVideoScreen(String? videoId, List<Tbcnt> tbcntList) {
    Navigator.of(context).pushNamed(Routes.youtubeVideoScreen,
        arguments: {'videoId': videoId, 'tbcntList': tbcntList});
  }
}

// ignore_for_file: public_member_api_docs, sort_constructors_first
import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import 'package:robomate/cubits/home_screen_cubit/home_screen_cubit.dart';

import '../../helpers/app_common.dart';
import '../../models/demo_video_model.dart';
import '../../routes/routes.dart';

class FreeCourseList extends BasePage {
  final HomeScreenCubit bloc;
  final List<Tbcnt> tbcntList;
  final List<Tblst> tblistList;

  const FreeCourseList({
    Key? key,
    required this.bloc,
    required this.tbcntList,
    required this.tblistList,
  }) : super(key: key);

  @override
  State<FreeCourseList> createState() => _FreeCourseListState();
}

class _FreeCourseListState extends BaseState<FreeCourseList> {
  int? selectedCourse;
 @override
  void initState() {
   selectedCourse=0;
    super.initState();
  }
  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.all(10.0),
      child: BlocBuilder<HomeScreenCubit, HomeScreenState>(
          bloc: widget.bloc,
          builder: (context, state) {
            return Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  "Free Class",
                  style: const PoppinsTextStyle.regular().size16(),
                ),
                vSpace(2.h),
                youtubeVideoCourseList(widget.tblistList),
                vSpace(2.h),
                youtubeVideoList(widget.tbcntList)
              ],
            );
          }),
    );
  }

  Widget youtubeVideoCourseList(List<Tblst> tblistList) {
    return SizedBox(
      width: 100.w,
      height: 5.h,
      child: ListView.builder(
        shrinkWrap: true,
        scrollDirection: Axis.horizontal,
        itemCount: tblistList.length,
        itemBuilder: (BuildContext context, int index) {
          return TextButton(
            onPressed: () {
              selectTbcntList(index);
            },
            child: Text(
              tblistList.elementAtOrNull(index)!.name.toString(),
              style: PoppinsTextStyle.semiBold(
                color: selectedCourse == index
                    ? Colors.redAccent
                    : Colors.blueAccent,
              ).size16(),
            ),
          );
        },
      ),
    );
  }

  Widget youtubeVideoList(List<Tbcnt> tbcntList) {
    return SizedBox(
      width: 100.w,
      height: 13.h,
      child: ListView.builder(
        shrinkWrap: true,
        scrollDirection: Axis.horizontal,
        itemCount: tbcntList.length,
        itemBuilder: (BuildContext context, int index) {
          return youtubeVideoListItem(tbcntList.elementAt(index));
        },
      ),
    );
  }

  Widget youtubeVideoListItem(Tbcnt tbcnt) {
    var videoId = convertYoutubeUrlToId(tbcnt.path);
    var thumbnail = getYoutubeThumbnail(tbcnt.path);
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10),
      child: GestureDetector(
        onTap: () {
          goToYoutubeVideoScreen(videoId, widget.tbcntList);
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
                      width: 10.w,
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
                      width: 10.w,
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
                  width: 20.w,
                  child: Text(
                    tbcnt.desc,
                    style: const PoppinsTextStyle.semiBold().size12(),
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                  ),
                ),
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
    setState(() {
      selectedCourse = index;
    });

    var  seletedCourseCode=widget. tblistList.elementAtOrNull(index)?.code;
    await widget.bloc.getYoutubeTbcntList(seletedCourseCode);
  }

  void goToYoutubeVideoScreen(String? videoId, List<Tbcnt> tbcntList) {
    Navigator.of(context).pushNamed(
      Routes.youtubeVideoScreen,
      arguments: {'videoId': videoId, 'tbcntList': tbcntList},
    );
  }
}

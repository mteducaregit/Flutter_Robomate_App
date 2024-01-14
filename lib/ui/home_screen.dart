import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter/services.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:robomate/helpers/app_common.dart';
import 'package:robomate/models/demo_video_model.dart';

import '../bloc/home_bloc.dart';
import '../helpers/app_message.dart';
import '../routes/routes.dart';

class HomeScreen extends BasePage {
  const HomeScreen({Key? key}) : super(key: key);

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends BaseState<HomeScreen> {
  HomeBloc bloc = HomeBloc();
  @override
  void initState() {
    SystemChrome.setPreferredOrientations(
        [DeviceOrientation.portraitUp, DeviceOrientation.portraitDown]);
    super.initState();
    getYoutubeTblstList();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: appBar(),
      drawer: drawer(),
      body: BlocBuilder<HomeBloc, HomeState>(
          bloc: bloc,
          builder: (context, state) {
            AppLogger.log("home BlocBuilder");
            return homeContainer(state);
          }),
    );
  }

  PreferredSizeWidget appBar() {
    return AppBar(
      backgroundColor: primaryColor,
      title: Container(
        margin: const EdgeInsets.all(10),
        child: Image.asset(
          'assets/icons/ic_logo.webp',
        ),
      ),
      actions: [
        IconButton(
          icon: const Icon(
            Icons.cloud_sync,
            color: Colors.white,
          ),
          onPressed: getYoutubeTblstList,
        ),
      ],
    );
  }

  Widget drawer() {
    return Drawer(
      child: Container(
        child: Column(
          children: [
            Container(
              width: 100.h,
              color: primaryColor,
              child: Column(
                children: [
                  vSpace(
                    5.h,
                  ),
                  _profilePic(
                    url:
                        'https://c.ndtvimg.com/2021-10/nn6emufo_ms-dhoni-ipl_650x400_07_October_21.jpg?im=FeatureCrop,algorithm=dnn,width=806,height=605',
                  ),
                  vSpace(
                    1.h,
                  ),
                  Text(
                    'NAME_ROBOMATE',
                    style:
                        const PoppinsTextStyle.semiBold().size16().colorWhite(),
                  ),
                  Text(
                    'CLASS',
                    style: const PoppinsTextStyle.light().size12().colorWhite(),
                  ),
                  vSpace(
                    2.h,
                  ),
                ],
              ),
            ),
            const Flexible(
              child: ListTile(
                leading: Icon(
                  Icons.person_outline,
                ),
                title: Text('My Profile'),
              ),
            ),
            const Flexible(
              child: ListTile(
                leading: Icon(
                  Icons.list,
                ),
                title: Text('Courses'),
              ),
            ),
            const Flexible(
              child: ListTile(
                leading: Icon(
                  Icons.my_library_books_outlined,
                ),
                title: Text('Test'),
              ),
            ),
            const Flexible(
              child: ListTile(
                leading: Icon(
                  Icons.menu_book_sharp,
                ),
                title: Text('Books'),
              ),
            ),
            const Flexible(
              child: ListTile(
                leading: Icon(
                  Icons.cloud_sync,
                ),
                title: Text('Sync Course Data'),
              ),
            ),
            const Flexible(
              child: ListTile(
                leading: Icon(
                  Icons.share,
                ),
                title: Text('Share This App'),
              ),
            ),
            const Flexible(
              child: ListTile(
                leading: Icon(
                  Icons.settings_outlined,
                ),
                title: Text('Content Settings'),
              ),
            ),
            const Flexible(
              child: ListTile(
                leading: Icon(
                  Icons.read_more,
                ),
                title: Text('About Robomate+'),
              ),
            ),
            const Spacer(),
            Flexible(
              child: ListTile(
                title: Text(
                  'Privacy Policy',
                  style: const PoppinsTextStyle.semiBold()
                      .size12()
                      .colorBlue()
                      .fw500(),
                  textAlign: TextAlign.center,
                ),
              ),
            ),
            Flexible(
              child: ListTile(
                title: InkWell(onTap: showLogoutAlert, child: Text('Logout')),
              ),
            ),
            vSpace(
              2.h,
            ),
          ],
        ),
      ),
    );
  }

  Widget homeContainer(HomeState state) {
    return Container(
      margin: const EdgeInsets.all(10),
      child: Column(
        children: [youtubeFreeClassContainer(state)],
      ),
    );
  }

  Column youtubeFreeClassContainer(HomeState state) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text("Free Class", style: PoppinsTextStyle.regular().size14()),
        vSpace(2.h),
        youtubeVideoCourseList(state),
        vSpace(2.h),
        youtubeVideoList(state)
      ],
    );
  }

  Widget youtubeVideoCourseList(HomeState state) {
    AppLogger.log("listview: tblistList length ${bloc.tblistList.length}");
    return SizedBox(
      width: 100.w,
      height: 5.h,
      child: ListView.builder(
        shrinkWrap: true,
        scrollDirection: Axis.horizontal,
        itemCount: bloc.tblistList.length,
        itemBuilder: (BuildContext context, int index) {
          AppLogger.log(
              "listview: tblistList ${bloc.tblistList.elementAtOrNull(index)?.name.toString()}");
          return TextButton(
              onPressed: () {
                // Navigator.push(context,MaterialPageRoute(builder: (context) => YoutubeAppDemo()));
                selectTbcntList(index);
              },
              child: Text(
                bloc.tblistList.elementAtOrNull(index)!.name.toString() ?? "",
                style: PoppinsTextStyle.semiBold(
                  color: bloc.selectedTbListIndex == index
                      ? Colors.redAccent
                      : Colors.blueAccent,
                ).size16(),
              ));
        },
      ),
    );
  }

  Widget youtubeVideoList(HomeState state) {
    return SizedBox(
      width: 200.w,
      height: 13.h,
      child: ListView.builder(
        shrinkWrap: true,
        scrollDirection: Axis.horizontal,
        itemCount: bloc.tbcntList.length,
        itemBuilder: (BuildContext context, int index) {
          return youtubeVideoListItem(bloc.tbcntList.elementAt(index));
        },
      ),
    );
  }

  Widget _profilePic({required String url}) {
    return CircleAvatar(
      radius: 50,
      backgroundImage: CachedNetworkImageProvider(
        url,
      ),
    );
  }

  Widget youtubeVideoListItem(Tbcnt tbcnt) {
    var videoId = convertYoutubeUrlToId(tbcnt.path);
    var thumNail = getYoutubeThumbnail(tbcnt.path);
    return Container(
      padding: const EdgeInsets.all(10),
      child: GestureDetector(
        onTap: () {
          goToYoutubeVideoScreen(videoId, bloc.tbcntList);
        },
        child: Row(
          children: [
            ClipRRect(
              borderRadius: BorderRadius.circular(8.0),
              child: CachedNetworkImage(
                height: 100.0,
                width: 100.0,
                imageUrl: thumNail ??
                    "https://storage.googleapis.com/gweb-uniblog-publish-prod/original_images/youtube-logo.jpeg",
                placeholder: (context, url) => Image.network(
                    "https://storage.googleapis.com/gweb-uniblog-publish-prod/original_images/youtube-logo.jpeg"),
                errorWidget: (context, url, error) => new Icon(Icons.error),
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
                        style: PoppinsTextStyle.medium(color: Colors.black54)
                            .size12(),
                        overflow: TextOverflow.ellipsis,
                      ),
                    ),
                    SizedBox(
                      width: 10.h,
                      child: Text(
                        tbcnt.displayname,
                        maxLines: 2,
                        style: PoppinsTextStyle.medium(color: Colors.pinkAccent)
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
                      style: PoppinsTextStyle.semiBold().size12(),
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

  showLogoutAlert() {
    showDialog<void>(
      context: context,
      barrierDismissible: false, // user must tap button!
      builder: (BuildContext context) {
        return AlertDialog(
          title: Text('Logout', style: PoppinsTextStyle.semiBold().size20()),
          content: SingleChildScrollView(
            child: ListBody(
              children: <Widget>[
                Text('Are you sure you want to logout?',
                    style: PoppinsTextStyle.regular().size14()),
              ],
            ),
          ),
          actions: <Widget>[
            TextButton(
              onPressed: () => Navigator.pop(context, 'Cancel'),
              child: Text('NO',
                  style: PoppinsTextStyle.regular(color: Colors.green.shade700)
                      .size16()),
            ),
            TextButton(
              onPressed: handleLogout,
              child: Text('YES',
                  style: PoppinsTextStyle.regular(color: Colors.green.shade700)
                      .size16()),
            ),
          ],
        );
      },
    );
  }

  selectTbcntList(int index) async {
    await bloc.getYoutubeTbcntList(index);
  }

  getYoutubeTblstList() async {
    await bloc.getYoutubeTblstList();
  }

  handleLogout() async {
    showLoader(context);
    await bloc.logout().then((value) {
      hideLoader(context);
      if (value) {
        Navigator.pushNamedAndRemoveUntil(
            context, Routes.loginScreen, (r) => false);
      }
    }, onError: (error) {
      hideLoader(context);
      AppMessage.errorMessage(error);
    });
  }

  void goToYoutubeVideoScreen(String? videoId, List<Tbcnt> tbcntList) {
    Navigator.of(context).pushNamed(Routes.youtubeVideoScreen,
        arguments: {'videoId': videoId, 'tbcntList': tbcntList});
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

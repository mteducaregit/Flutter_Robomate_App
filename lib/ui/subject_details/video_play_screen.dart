import 'dart:io' show Platform;

import 'package:connectivity_plus/connectivity_plus.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:intl/intl.dart';
import 'package:robomate/models/VNoteModel.dart';
import 'package:robomate/ui/widgets/gamification_view.dart';
import 'package:robomate/utils/listener/test_display_click_listener.dart';
import 'package:robomate/utils/listener/video_click_listener.dart';
import 'package:sprintf/sprintf.dart';
import 'package:video_player/video_player.dart';
import 'package:webview_flutter/webview_flutter.dart';
import '../../bloc/home_bloc.dart';
import '../../bloc/subject_details/video_play_bloc.dart';
import '../../chewie_lib/src/chewie_player.dart';
import '../../helpers/app_common.dart';
import '../../helpers/app_message.dart';
import '../../models/product_content_details_model.dart';
import '../../models/product_model.dart';
import '../../routes/routes.dart';
import '../../utils/session_manager.dart';
import '../widgets/test_item_container.dart';

class VideoPlayScreen extends BasePage {
  const VideoPlayScreen({super.key});

  @override
  State<VideoPlayScreen> createState() => _VideoPlayScreenState();
}

class _VideoPlayScreenState extends BaseState<VideoPlayScreen>
    with SingleTickerProviderStateMixin
    implements TestDisplayClickListener, VideoClickListener {
  late VideoPlayBloc _bloc;
  final connectivityResult = Connectivity().checkConnectivity();

  final DateFormat formateDMYH = DateFormat('dd MMM yyyy HH:mm:ss');

  String? AVFileUrlOnline;
  WebViewController webViewController = WebViewController();
  String? avFileUrlOffline;
  String? playableUrl;
  var arg;
  VideoPlayerController? _videoPlayerController;
  ChewieController? _chewieController;

  String viewType = "videoplayer";
  late HomeBloc homeBloc;

  bool _isVideoCompleted = false; // Add this flag
  int i=0;
   String _internalVideoUrl ='';
  @override
  void initState() {

    homeBloc = context.read<HomeBloc>();
    _bloc = context.read<VideoPlayBloc>();
    Future.delayed(const Duration(milliseconds: 100)).then((value) {
      arg =   context.arguments as Map?;
     initVideoController();
    });

    super.initState();
  }

  @override
  void deactivate() {
    AppLogger.log("deactivate");
    _bloc.updateVideoPauseStatus(videoTimePosition:_videoPlayerController?.value.position.inMilliseconds??1000);
    _videoPlayerController?.removeListener(_onVideoPlayerChanged);
    _videoPlayerController?.dispose();
    _chewieController?.dispose();
    super.deactivate();
  }
  @override
  void dispose() {
    _bloc.updateVideoPauseStatus(videoTimePosition:_videoPlayerController?.value.position.inMilliseconds??1000);

    _bloc.clear();
    _videoPlayerController?.removeListener(_onVideoPlayerChanged);
    _videoPlayerController?.dispose();
    _chewieController?.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {


    return Scaffold(
      appBar:    context.deviceType()==ScreenType.mobile  ? buildAppBar(context, arg) :null,
      body: BlocBuilder<VideoPlayBloc, VideoPlayState>(
          bloc: _bloc,
          builder: (context, state) {

            return state.htmlUrl != null
                ? state.isHtmlContentAvl == true
                ? WebViewWidget(
                controller: webViewController
                  ..loadRequest(Uri.parse(state.htmlUrl.toString())))
                : WebViewWidget(
                controller: webViewController
                  ..loadHtmlString(loadHTMLData(
                    state.htmlUrl.toString(),
                    true,
                  )))
                :    buildOrientation(state);
          }),
      floatingActionButton: buildBuyNow(),
    );
  }


 buildOrientation(VideoPlayState state)
 {
   return state.playableUrl?.isNotEmpty==true ? buildOrientationBuilder(state) : buildEmpty();
 }

  buildOrientationBuilder(VideoPlayState state)
  {
    if( context.deviceType()==ScreenType.tablet ) {

      initVideoController();
    }
    return   OrientationBuilder(
        builder: (BuildContext context, Orientation orientation) {
          return  buildOrientationItem(state);
        }
    ) ;
  }


  buildOrientationItem(VideoPlayState state)
  {
     return Column(
       mainAxisSize: MainAxisSize.max,
       crossAxisAlignment: CrossAxisAlignment.start,
       children: [
         buildVideoView(state),
         Text(
           "${SessionManager.instance.selectedChapterModule?.moduleDisplayName}",
           style:
           const PoppinsTextStyle.medium(color: Colors.black)
               .size16(),
         ),
         state.isLoading == true
             ? const AppLoader()
             : buildBottomContainer(state),
         const Divider(
           color: Colors.black54,
         ),
         buildTestList(state)
       ],
     );
  }
 buildEmpty()
 {
    return   Container(
      color: Colors.white70,
      child: Column(
        children: [
          Expanded(
              flex: 6,
              child: Text("ß", style: TextStyle(fontFamily: "Robo",
                  fontSize: 300,
                  color: Colors.black45),)),
          Flexible(
            flex: 1,
            child: Text(
              "No Module Selected",
              style:
              const PoppinsTextStyle.medium(color: Colors.black45)
                  .size14(),
            ),
          ),
          Flexible(
            flex: 1,
            child: Text(
              "Please select a chapter/module to view the lecture.",
              style:
              const PoppinsTextStyle.medium(color: Colors.black45)
                  .size14(),
            ),
          )
        ],
      ),
    );
 }
 buildVideoView(VideoPlayState state)
 {
    return   SizedBox(
        height:   context.deviceType()==ScreenType.mobile  ? 28.5.h : 32.h,
        width: 100.w,
        child:  _chewieController != null
            ? Chewie(
          controller: _chewieController!,
          listener: this,
        )
            : Container(
          color: Colors.black,
        ));
 }
 buildBottomContainer(VideoPlayState state)
 {
    return   Container(
      height:  context.deviceType()==ScreenType.mobile  ? 11.h : 13.h,
      width: 100.w,
      margin: const EdgeInsets.symmetric(
          horizontal: 15, vertical: 10),
      child: Row(
        mainAxisAlignment:
        MainAxisAlignment.spaceBetween,
        children: [
          Column(
            mainAxisAlignment: MainAxisAlignment.start,
            crossAxisAlignment:
            CrossAxisAlignment.start,
            children: [
              Text(
                "${state.avLecture?.elementAtOrNull(0)?.dimension2 ?? ""} : ${state.avLecture?.elementAtOrNull(0)?.dimension2Value ?? ""}  ${state.avLecture?.elementAtOrNull(0)?.dimension2Unit ?? ""}",
                style:
                const PoppinsTextStyle.medium().size14(),
              ),
              vSpace(0.5.h),
              Text(
                "${state.avLecture?.elementAtOrNull(0)?.dimension3 ?? ""} : ${state.avLecture?.elementAtOrNull(0)?.dimension3Value ?? ""}  ${state.avLecture?.elementAtOrNull(0)?.dimension3Unit ?? ""}",
                style:
                PoppinsTextStyle.medium().size14(),
              ),
              vSpace(0.5.h),
              Text(
                sprintf("View: %1\$s", [
                  state.viewText??0
                ]),
                style: const PoppinsTextStyle.medium()
                    .size14(),
              )
            ],
          ),
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Column(
                mainAxisAlignment: MainAxisAlignment.start,
                children: [
                  SizedBox(
                      height: 45,
                      width: 35,
                      child: circularWithOutProgress()),
                  //circularProgressWithText(percentage: 10)),
                  vSpace(0.3.h),
                  Text(
                    "Save\nOffline",
                    style:
                    const PoppinsTextStyle.medium()
                        .size12(),
                  ),
                ],
              ),
              hSpace(3.h),
              Column(
                mainAxisAlignment: MainAxisAlignment.start,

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
                    style: PoppinsTextStyle.medium()
                        .size12(),
                  ),
                ],
              )
            ],
          ),
        ],
      ),
    );
 }

  buildTestList(VideoPlayState state)
  {
     return      Expanded(
       child: ListView.builder(
           itemCount: state.avLectureTest?.length,
           itemBuilder: (context, index) {
             return TestItemContainer(
               lectureTest:
               state.avLectureTest?.elementAt(index),
               listener: this,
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
            "${(arg?["chapterModuleDisplayName"] as String?)}",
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
            onTap: () {
              handleGamification();
            },
            child: Image.asset(
              "assets/images/coinbag.png",
              height: 35,
              width: 35,
            ),
          ),
        ),
        Stack(
          children: [
            IconButton(
                onPressed: () {
                  handleSyncActionBar();
                },
                icon: const Icon(
                  Icons.cloud_sync,
                  color: Colors.white,
                )),
            if (homeBloc.state.syncCountIsVisible)
              Positioned(
                top: 0,
                right: 15,
                child: Container(
                  // color: Colors.green,
                  width: 13,
                  height: 13,
                  decoration: BoxDecoration(
                      color: Colors.green,
                      border: Border.all(
                        color: Colors.green,
                      ),
                      borderRadius: BorderRadius.all(Radius.circular(20))),
                  child: Center(
                    child: Text(
                      homeBloc.state.syncCountValue ?? "",
                      style:
                      PoppinsTextStyle.medium(color: Colors.white).size12(),
                    ),
                  ),
                ),
              )
          ],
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
        const Center(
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
        const Center(
            child: Text(
              "D",
              style: TextStyle(
                  fontFamily: 'Robo', fontSize: 20, color: Colors.black54),
            )),
      ],
    );
  }

  Widget buildBuyNow() {
    return Container(
      height: 75.0,
      width: 75.0,
      color: Colors.transparent,
      child: FloatingActionButton(
          onPressed: () => buyNowTapHandle(context),
          backgroundColor: redDarkColor,
          shape:
          RoundedRectangleBorder(borderRadius: BorderRadius.circular(50)),
          child: Text(
            "BuyNow",
            style: const PoppinsTextStyle.medium(color: Colors.white).size14(),
          )),
    );
  }

  buyNowTapHandle(BuildContext context) {
    if (pref.subscribeButtonText?.trim().equalsIgnoreCase("BUY") ?? true) {
      checkAndOpenStorePage(context, SessionManager.instance.selectedProduct);
    } else {
      renew(context, SessionManager.instance.selectedProduct);
    }
  }

  checkAndOpenStorePage(BuildContext context, ProductModel? selectedProduct) {
    final appConfi = pref.appConfiguration;
    String? token = pref.token;
    String? url = '';
    if (appConfi?.config?.storeUrl?.isNotEmpty == true) {
      url = sprintf(appConfi!.config!.storeUrl.toString(),
          [token, selectedProduct?.courseCode]);
    } else {
      url = sprintf(
          "http://roboestore.robomateplus.com/default.aspx?Token=%1\$s&CI=%2\$s",
          [token, selectedProduct?.courseCode]);
    }
    AppLogger.log("checkAndOpenStorePage url  : $url");
  }

  renew(BuildContext context, ProductModel? selectedProduct) {
    final appConfig = pref.appConfiguration;
    String? token = pref.token;
    String? url = '';
    if (appConfig?.config?.storeUrlRenew?.isNotEmpty == true) {
      url = sprintf(appConfig!.config!.storeUrlRenew.toString(),
          [token, selectedProduct?.courseCode, selectedProduct?.productCode]);
    } else {
      url = sprintf(
          "http://roboestore.robomateplus.com/default.aspx?Token=%1\$s&CI=%2\$sPC=%3\$s",
          [token, selectedProduct?.courseCode, selectedProduct?.productCode]);
    }
    goToStorePage(context, url);
    AppLogger.log("renew url  : $url");
  }

  void goToStorePage(BuildContext context, String? url) {
    Navigator.of(context)
        .pushNamed(Routes.appStoreScreen, arguments: {'url': url});
  }

  handleGamification() {
    AppLogger.log("handleGamification");
    showDialog(
        context: context,
        builder: (context) {
          return const PopScope(
              canPop: true, // prevent back
              child: AlertDialog(content: GamificationScreen()));
        }).then((value) {});
  }

  setupWebController() {
    webViewController.enableZoom(false);
    webViewController.setJavaScriptMode(JavaScriptMode.unrestricted);
    webViewController.setNavigationDelegate(
      NavigationDelegate(
        onPageStarted: (String url) {
          showLoader(context);
        },
        onProgress: (int progress) {
          hideLoader(context);
        },
        onPageFinished: (String url) {
          hideLoader(context);
        },
        onWebResourceError: (WebResourceError error) {
          hideLoader(context);
        },
      ),
    );
  }

  String loadHTMLData(String data, bool screenTypeMobile) {
    StringBuffer str = StringBuffer();
    str.write('<!DOCTYPE html>');
    str.write('<html>');
    str.write('<head>');
    str.write(
        '<meta http-equiv="content-type" content="text/html; charset=UTF-8">');
    if (screenTypeMobile) {
      str.write(
          '<link rel="stylesheet" href="file:///android_asset/mt_template.css" type="text/css" />');
    } else {
      str.write(
          '<link rel="stylesheet" href="file:///android_asset/mt_template_tablet.css" type="text/css" />');
    }
    str.write(
        '<link rel="stylesheet" href="file:///android_asset/style.css" type="text/css" />');
    if (data.toLowerCase().contains("akrutidevnatraj") ||
        data.toLowerCase().contains("akruti_marathi")) {
      str.write('<style type="text/css">\n'
          '@font-face {font-family:"Akruti";\n'
          'src: url("file:///android_asset/fonts/AakritiRegular.ttf");}' +
          '\n' +
          '@font-face {font-family:"Akruti_Marathi";\n'
              'src: url("file:///android_asset/fonts/AKRUTI_L.ttf");}' +
          '\n' +
          '@font-face {font-family:"akrutidevnatraj";' +
          'src: url("file:///android_asset/fonts/akrutidevnatrajnormal.ttf");}' +
          '\n');
      str.write(applySymbolFont());
      str.write('\n');
      str.write('p {\n'
          '    margin: 0 0 10px;\n'
          '}\n');
      str.write(
          '#questionTemplateQuestion > table > tbody > tr:first-child > td:first-child {\n'
              '            min-width: 30px;\n'
              '        #questionTemplateQuestion > table > tbody > tr > td:last-child {\n'
              '            min-width: 15px;\n'
              '            text-align: left !important;\n'
              '        }');
      str.write('</style>');
    }
    // Replace "your_mathjax_delimeter" with your actual MathJax delimiter
    String delimiter = "your_mathjax_delimiter";
    if (data.contains(delimiter)) {
      str.write(getMathJaxData(delimiter));
    }
    str.write(
        '<script src="file:///android_asset/appjs/jquery-2.2.0.min.js"></script>');
    str.write('</head>');
    str.write('<body>');
    str.write(data);
    str.write('</body></html>');
    return str.toString();
  }

  String applySymbolFont() {
    String strReturn = "";
    // Implement your symbol font logic here
    strReturn = "@font-face {font-family:\"symbol\";" +
        "src: url(\"file:///android_asset/fonts/symbol.ttf\");}\n";
    strReturn = strReturn +
        "@font-face {font-family:\"Renfrew\";" +
        "src:url(\"file:///android_asset/fonts/RENFREWN.ttf\");}\n";
    strReturn = strReturn +
        "@font-face {font-family:\"Rupee Foradian\";" +
        "src: url(\"file:///android_asset/fonts/Rupee_Foradian_0.ttf\");}";
    return strReturn;
  }

  String getMathJaxData(String delimiter) {
    StringBuffer str = StringBuffer();
    str.write('<script type="text/x-mathjax-config">\n');
    str.write('MathJax.Hub.Config({\n');
    str.write(
        'tex2jax: {inlineMath: [["$delimiter","$delimiter"],["\\\\(","\\\\)"]]},\n');
    str.write('webFont: "STIX-Web",\n');
    str.write('imageFont: null,\n');
    str.write('MathMenu: { showRenderer: false },\n');
    str.write('showMathMenu: false\n');
    str.write('});\n');
    str.write('</script>\n');
    str.write(
        '<script type="text/javascript" src="file:///android_asset/MathJax/MathJax.js?config=TeX-AMS_HTML-full"></script>\n');
    return str.toString();
  }

  initVideoController() {



 if(i<=0 ||  !(_internalVideoUrl.equalsIgnoreCase( _bloc.state.playableUrl))) {

   AVFileUrlOnline = _bloc.state.avFileUrlOnline;
   late String videoUrl;
   late bool? isHasToken;
   late String authUrl;
   List<VNotesModel>? vNoteList = [];

   videoUrl = _bloc.state.playableUrl ?? "";
   isHasToken = _bloc.state.isHasToken;
   authUrl = _bloc.state.authUrl ?? "";
   vNoteList = _bloc.state.vNoteList;
   _internalVideoUrl =videoUrl;
    if(videoUrl.isNotEmpty)
      {
        ++i;
      }

   AppLogger.log("_videoPlayerController  url : ${videoUrl}");


   _videoPlayerController = VideoPlayerController.networkUrl(
     Uri.parse(videoUrl),
     isHasToken: isHasToken,
     authUrl: authUrl,
   )
     ..addListener(_onVideoPlayerChanged)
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
           showRevision: true,
           showFullScreenButton: true,
           vNoteList: vNoteList ?? []
       );
       setState(() {
         _videoPlayerController?.seekTo(Duration(milliseconds: int.tryParse(
             arg?["videoPosition"].toString() ?? "1000") ?? 3000));
         _videoPlayerController?.play();
         _videoPlayerController?.setLooping(false);
       });
     }, onError: (e) {
       AppLogger.log("error--->${e.toString()}");
     });
 }
  }

 void _onVideoPlayerChanged()
 {

   if (_videoPlayerController?.value.isCompleted == true && !_isVideoCompleted) {
     AppLogger.log("_onVideoPlayerChanged is completed ");
     _bloc.setVideoCompleteData(_videoPlayerController?.value, arg?["chapterCode"] as String?);
     _isVideoCompleted = true;
   }
 }
  @override
  void testClick(ProductContentDetailModel? model, bool isTest) {
    goToTestWelcomeScreen();
  }

  goToTestWelcomeScreen() {}

  @override
  void revisionAddClick(bool isRemoveInRevision) {
    AppMessage.showAddRevisionListDialog(context, isRemoveInRevision);
  }

  @override
  void revisionRemoveClick(bool isRemoveInRevision) {
    AppLogger.log("revisionRemoveClick");
    showRemoveAlert(isRemoveInRevision);
  }

  showRemoveAlert(bool isRemoveInRevision) {
    AppMessage.showAlertDialog(
      context,
      title: "Remove",
      content: 'Are you sure you want to  remove this from the Revision List?',
      positiveButtonText: 'YES',
      negativeButtonText: "NO",
      onPositivePressed: () {
        handleRemoveItem(isRemoveInRevision);
      },
    );
  }

  handleRemoveItem(bool isRemoveInRevision) async {
    await _bloc.deleteRevisionListItem(isRemoveInRevision);
  }

  void handleSyncActionBar() {
    if (isConnectionAvailable) {
      showLoader(context);
      homeBloc.handleSyncActionBar().then((value) {
        hideLoader(context);
        if (value) {
          goToSynchronizePage();
        }
      });
    } else {
      AppMessage.errorMessage("Internet connection unavailable.");
    }
  }

  void goToSynchronizePage() {
    Navigator.of(context).pushNamed(Routes.synchronizeScreen);
  }

  @override
  void addVNoteClick(VNotesModel vNote,List<VNotesModel> vNoteList) {
    showVNoteDialog(vNote,vNoteList);
  }

  showVNoteDialog(VNotesModel vNote,List<VNotesModel> vNoteList)
  {
    AppMessage.showVNoteDialog(
      context:context,
      vNote: vNote,
        vNoteList:vNoteList,
        onNegativePressed:()
        {
          handleCancelNotes(vNote,vNoteList);
        },
        onPositivePressed:(isUpdate,note)
        {
          if(isUpdate)
            {
              AppLogger.log("handleAddNotes update");
              handleUpdateNotes(vNote,vNoteList,note);
            }
          else
            {
              AppLogger.log("handleAddNotes called");
              handleAddNotes(vNote,vNoteList,note);
            }

        }
    );
  }
  Future<void> handleCancelNotes(VNotesModel vNote,List<VNotesModel> vNoteList)
  async{
    await  _bloc.handleVNoteItem(vNoteList, vNote, false, "");
  }

   Future<void> handleAddNotes(VNotesModel vNote,List<VNotesModel> vNoteList,String note) async{

     vNote.createdDate=formateDMYH.format(DateTime.now());
     vNote.noteText=note;
     vNoteList.add(vNote);
     vNote.mode="add";
     if (connectivityResult != ConnectivityResult.none) {
       vNote.isSynced= true;
     }
     AppLogger.log("handleVNoteItem add called");
     await  _bloc.handleVNoteItem(vNoteList, vNote, true, "add");

     }

  Future<void>  handleUpdateNotes(VNotesModel vNote,List<VNotesModel> vNoteList,String note)
  async {
    vNote.createdDate=formateDMYH.format(DateTime.now())   ;
    vNote.noteText=note;
for( var vNoteItem in vNoteList)
  {
    vNoteItem.createdDate=vNote.createdDate;
    vNote.mode="upd";
    AppLogger.log("handleVNoteItem update called");

    await  _bloc.handleVNoteItem(vNoteList, vNote, true, "upd");

  }
  }

}

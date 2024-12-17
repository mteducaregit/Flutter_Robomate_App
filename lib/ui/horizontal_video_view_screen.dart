import 'package:connectivity_plus/connectivity_plus.dart';
import 'package:flutter/services.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:intl/intl.dart';
import 'package:robomate/models/VNoteModel.dart';
import 'package:robomate/models/revision_model.dart';
import 'package:robomate/utils/session_manager.dart';
import 'package:sprintf/sprintf.dart';
import 'package:video_player/video_player.dart';

import '../../helpers/app_common.dart';
import '../bloc/subject_details/video_play_bloc.dart';
import '../chewie_lib/src/chewie_player.dart';
import '../helpers/app_message.dart';
import '../klt/util/rate_dialog.dart';
import '../utils/listener/video_click_listener.dart';
import '../utils/mt_constants.dart';

class HorizontalVideoViewScreen extends BasePage {
  RevisionModel? revisionItem;
  String? fileUrl;
  bool? hasToken;
  HorizontalVideoViewScreen(this.fileUrl, this.hasToken, this.revisionItem,
      {Key? key})
      : super(key: key);

  @override
  State<HorizontalVideoViewScreen> createState() =>
      _HorizontalVideoViewScreenState();
}

class _HorizontalVideoViewScreenState
    extends BaseState<HorizontalVideoViewScreen>
    with SingleTickerProviderStateMixin
    implements VideoClickListener {
  late VideoPlayBloc _bloc;

  final connectivityResult = Connectivity().checkConnectivity();

  final DateFormat formateDMYH = DateFormat('dd MMM yyyy HH:mm:ss');

  VideoPlayerController? _videoPlayerController;
  ChewieController? _chewieController;
  bool _isVideoCompleted = false; // Add this flag

  String? AVFileUrlOnline;
  String? avFileUrlOffline;
  String? playableUrl;
  String? productContentCode;
  String? moduleCode;

  @override
  void initState() {
    SystemChrome.setPreferredOrientations([DeviceOrientation.landscapeLeft]);
    SystemChrome.setEnabledSystemUIMode(SystemUiMode.edgeToEdge);
    _bloc = context.read<VideoPlayBloc>();
    initVideoController();
    super.initState();
  }

  @override
  void dispose() {
    SystemChrome.setEnabledSystemUIMode(SystemUiMode.manual);
    _videoPlayerController?.removeListener(_onVideoPlayerChanged);
    _videoPlayerController?.dispose();
    _chewieController?.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return _chewieController != null
        ? Chewie(
            controller: _chewieController!,
            listener: this,
          )
        : Container(
            color: Colors.black,
          );
  }

  void _onVideoPlayerChanged() {
    if (_videoPlayerController?.value.isCompleted == true &&
        !_isVideoCompleted) {
      AppLogger.log("_onVideoPlayerChanged is completed ");
      _bloc.setVideoCompleteData(
          _videoPlayerController?.value, widget.revisionItem?.chapterCode);
      if (_bloc.state.viewText == "1") {
        handleRateVideo();
      }
    }
    _isVideoCompleted = true;
  }

  @override
  void revisionAddClick(bool isAddedInRevision) {}

  @override
  void revisionRemoveClick(bool isRemoveInRevision) {}
  initVideoController() {
    List<VNotesModel>? vNoteList = widget.revisionItem?.vNoteList;

    String authUrl =
        "${pref.appConfiguration?.config?.apiRootUrl ?? MtConstants.baseUrl}${sprintf("ams/getkey?KID=%1\$s", [
          widget.revisionItem?.productContentCode ?? ""
        ])}";

    productContentCode = widget.revisionItem?.productContentCode;
    moduleCode = widget.revisionItem?.moduleCode;

    _videoPlayerController = VideoPlayerController.networkUrl(
      Uri.parse(widget.fileUrl ?? ""),
      isHasToken: widget.hasToken,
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
            fullScreenByDefault: true,
            showControls: true,
            showVNote: true,
            showRevision: false,
            showFullScreenButton: true,
            vNoteList: vNoteList ?? []);
        setState(() {
          _videoPlayerController?.seekTo(Duration(
              milliseconds:
                  widget.revisionItem?.videoPlayedResumePosition?.toInt() ??
                      1000));
          _videoPlayerController?.play();
          _videoPlayerController?.setLooping(false);
        });
      }, onError: (e) {
        AppLogger.log("error--->${e.toString()}");
      });
  }

  @override
  void addVNoteClick(VNotesModel vNote, List<VNotesModel> vNoteList) {
    showVNoteDialog(vNote, vNoteList);
  }

  showVNoteDialog(VNotesModel vNote, List<VNotesModel> vNoteList) {
    AppMessage.showVNoteDialog(
        context: context,
        vNote: vNote,
        vNoteList: vNoteList,
        onNegativePressed: () {
          handleCancelNotes(vNote, vNoteList);
        },
        onPositivePressed: (isUpdate, note) {
          if (isUpdate) {
            AppLogger.log("handleAddNotes update");
            handleUpdateNotes(vNote, vNoteList, note);
          } else {
            AppLogger.log("handleAddNotes called");
            handleAddNotes(vNote, vNoteList, note);
          }
          return null;
        });
  }

  Future<void> handleCancelNotes(
      VNotesModel vNote, List<VNotesModel> vNoteList) async {
    await _bloc.handleVNoteItem(vNoteList, vNote, false, "");
  }

  Future<void> handleAddNotes(
      VNotesModel vNote, List<VNotesModel> vNoteList, String note) async {
    vNote.createdDate = formateDMYH.format(DateTime.now());
    vNote.noteText = note;
    vNoteList.add(vNote);
    vNote.mode = "add";
    if (connectivityResult != ConnectivityResult.none) {
      vNote.isSynced = true;
    }
    AppLogger.log("handleVNoteItem add called");
    await _bloc.handleVNoteItem(vNoteList, vNote, true, "add");
  }

  Future<void> handleUpdateNotes(
      VNotesModel vNote, List<VNotesModel> vNoteList, String note) async {
    vNote.createdDate = formateDMYH.format(DateTime.now());
    vNote.noteText = note;
    for (var vNoteItem in vNoteList) {
      vNoteItem.createdDate = vNote.createdDate;
      vNote.mode = "upd";
      AppLogger.log("handleVNoteItem update called");

      await _bloc.handleVNoteItem(vNoteList, vNote, true, "upd");
    }
  }

  void handleRateVideo() {
    AppMessage.showRatingDialog(
        context: context,
        shouldShow: true,
        selectedType: RateIconSelection.notSelected,
        onIconClick: (RateIconSelection select) {
          final rating = switch (select) {
            RateIconSelection.notSelected => '0',
            RateIconSelection.didNotHelpMe => '1',
            RateIconSelection.canBeBetter => '2',
            RateIconSelection.good => '3',
            RateIconSelection.veryGood => '4',
            RateIconSelection.lovingIt => '5',
          };
          _bloc.updateRatingInStudentContentActivitySummaryDetails(rating);
          return null;
        });
  }

  @override
  void fullScreen(bool setFullScreen) {
    if (setFullScreen == false) {
      Navigator.pop(context);
    }
  }
}

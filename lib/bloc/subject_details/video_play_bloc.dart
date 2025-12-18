import 'dart:convert';
import 'dart:io';

import 'package:connectivity_plus/connectivity_plus.dart';
import 'package:dio/dio.dart';
import 'package:dio/src/response.dart';
import 'package:flutter/services.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:intl/intl.dart';
import 'package:path/path.dart';
import 'package:path_provider/path_provider.dart';
import 'package:mtcomman/models/VNoteModel.dart';
import 'package:mtcomman/models/gamification_model.dart';
import 'package:mtcomman/network/endpoints.dart';
import 'package:robomate/repository/home_repo.dart';
import 'package:mtcomman/utils/course_db_table_column.dart';
import 'package:sprintf/sprintf.dart';
import 'package:sqflite/sqflite.dart';
import 'package:robomate_video_player/robomate_video_player.dart';
import 'package:video_thumbnail/video_thumbnail.dart';
import 'package:mtcomman/helpers/app_common.dart';
import 'package:mtcomman/helpers/app_message.dart';
import 'package:mtcomman/helpers/db_helper/course_db_helper.dart';
import 'package:mtcomman/models/product_content_details_model.dart';
import 'package:mtcomman/models/revision_model.dart';
import 'package:mtcomman/models/test_model.dart';
import 'package:mtcomman/models/user_activity_content_details_model.dart';
import '../../cache/VideoFileCache.dart';
import '../../ui/workmanager/work_manager_service.dart';
import 'package:mtcomman/utils/base64_util.dart';
import 'package:mtcomman/utils/keys.dart';
import 'package:mtcomman/utils/mt_constants.dart';
import 'package:mtcomman/utils/session_manager.dart';
import 'package:mtcomman/utils/utils.dart';
import 'package:mtcomman/bloc/base_bloc.dart';

enum VideoPlayStatus {
  invalid,
  valid,
}

// State
class VideoPlayState {
  VideoPlayStatus status;
  List<String>? contentTypeCode;
  List<List<ProductContentDetailModel>>? avTotalLectureContent = [];
  List<ProductContentDetailModel>? avLecture = [];
  List<ProductContentDetailModel>? avLectureTest = [];
  bool? isLoading = true;
  bool? testIsLock = false;
  bool? testSolutionIsLock = false;
  bool? isHtmlContentAvl = false;
  String? htmlUrl;
  bool? viewHTMLContainer = false;

  String? avFileUrlOnline;
  String? playableUrl;
  String? avFileUrlOffline;
  bool isHasToken = false;
  String? subtitleUrl;
  String? authUrl;
  bool isAddedInRevision = false;
  int? viewText;
  List<VNotesModel>? vNoteList;
  int? videoPosition = 0;

  bool? showSampleRate = true;
  String? overAllRating;

  bool? pauseVideo = false;
  VideoPlayState(
      {this.status = VideoPlayStatus.invalid,
      this.contentTypeCode,
      this.avTotalLectureContent = const [],
      this.isLoading = true,
      this.avLecture = const [],
      this.avLectureTest = const [],
      this.testIsLock,
      this.testSolutionIsLock,
      this.htmlUrl,
      this.isHtmlContentAvl,
      this.viewHTMLContainer,
      this.avFileUrlOnline,
      this.playableUrl,
      this.videoPosition,
      this.pauseVideo,
      this.avFileUrlOffline,
      this.isHasToken = false,
      this.subtitleUrl,
      this.authUrl,
      this.isAddedInRevision = false,
      this.viewText,
      this.vNoteList,
      this.showSampleRate,
      this.overAllRating});

  VideoPlayState copyWith(
      {VideoPlayStatus? status,
      List<String>? contentTypeCode,
      List<List<ProductContentDetailModel>>? avTotalLectureContent,
      bool? isLoading,
      List<ProductContentDetailModel>? avLecture,
      List<ProductContentDetailModel>? avLectureTest,
      bool? testIsLock,
      bool? testSolutionIsLock,
      String? htmlUrl,
      bool? isHtmlContentAvl,
      String? avFileUrlOnline,
      String? playableUrl,
      int? videoPosition,
      String? avFileUrlOffline,
      bool? isHasToken,
      bool? viewHTMLContainer,
      String? subtitleUrl,
      String? authUrl,
      bool? isAddedInRevision,
      int? viewText,
      List<VNotesModel>? vNoteList,
      bool? showSampleRate,
      String? overAllRating,
      bool? pauseVideo}) {
    return VideoPlayState(
        status: status ?? this.status,
        contentTypeCode: contentTypeCode ?? this.contentTypeCode,
        avTotalLectureContent:
            avTotalLectureContent ?? this.avTotalLectureContent,
        isLoading: isLoading ?? this.isLoading,
        avLecture: avLecture ?? this.avLecture,
        avLectureTest: avLectureTest ?? this.avLectureTest,
        testIsLock: testIsLock ?? this.testIsLock,
        testSolutionIsLock: testSolutionIsLock ?? this.testSolutionIsLock,
        htmlUrl: htmlUrl ?? this.htmlUrl,
        isHtmlContentAvl: isHtmlContentAvl ?? this.isHtmlContentAvl,
        viewHTMLContainer: viewHTMLContainer ?? this.viewHTMLContainer,
        avFileUrlOnline: avFileUrlOnline ?? this.avFileUrlOnline,
        playableUrl: playableUrl ?? this.playableUrl,
        videoPosition: videoPosition ?? this.videoPosition,
        avFileUrlOffline: avFileUrlOffline ?? this.avFileUrlOffline,
        isHasToken: isHasToken ?? this.isHasToken,
        subtitleUrl: subtitleUrl ?? this.subtitleUrl,
        authUrl: authUrl ?? this.authUrl,
        isAddedInRevision: isAddedInRevision ?? this.isAddedInRevision,
        viewText: viewText ?? this.viewText,
        vNoteList: vNoteList ?? this.vNoteList,
        showSampleRate: showSampleRate ?? this.showSampleRate,
        overAllRating: overAllRating ?? this.overAllRating,
        pauseVideo: pauseVideo ?? this.pauseVideo);
  }

  @override
  String toString() {
    return 'VideoPlayState { status: $status }';
  }
}

class VideoPlayBloc extends BaseCubit<VideoPlayState> {
  VideoPlayBloc() : super(initialValue: VideoPlayState());

  final HomeRepository _homeRepository = HomeRepository();
  final DateFormat formatter = DateFormat('yyyy-MM-dd');
  final DateFormat YYYYMMDDHHMMSSformatter = DateFormat('yyyy-MM-dd HH:mm:ss');

  String assetName = "";
  String? assetId;
  String? locatorName;

  List<ProductContentDetailModel>? _avLecture;
  String? productContentCodeAV;
  var platform = const MethodChannel("example.robomate/channel");
  var folderLocation;

  var mAVFileUrlOnline;

  final connectivityResult = Connectivity().checkConnectivity();
  var isOnline = true;

  final _videoFileCache = VideoFileCache();
  Future<bool> getCachedVideoPlayState(String moduleCode) async{
    final cachedVideoPlayState = await _videoFileCache.getVideoPlayState(moduleCode);
    if (cachedVideoPlayState != null) {
      emit(cachedVideoPlayState);
      commit(cachedVideoPlayState);
      return true;
    }else {
      return false;
    }
  }
  updateCacheVideoState() async {
    try {
      await _videoFileCache.saveVideoPlayState(SessionManager.instance.selectedChapterModule!.moduleCode!,state);
    } catch (e) {
      print(e);
    }
  }

  Future<String?> getProductDatabasePath() async {
    try {
      String? externalDir = await getDatabasesPath();
      if (Platform.isIOS) {
        externalDir = (await getApplicationSupportDirectory()).path;
      }
      String directory =
          "$externalDir${Platform.pathSeparator}${SessionManager.instance.selectedProduct.productCode}";
      return directory;
    } catch (e) {
      return null;
    }
  }

  Future<bool> getContentList(
      {required String modelCode,
      required String contentTypeCode,
      required String userCode}) async {
    try {
      CourseDBHelper.dbPath = await getProductDatabasePath() ?? '';
      CourseDBHelper.dbName =
          '${SessionManager.instance.selectedProduct.productCode}.db';
      List<ProductContentDetailModel> avLectureTest = [];
      await CourseDBHelper.getContentList(modelCode, contentTypeCode, userCode)
          .then((value) {
        avLectureTest = value;
      });
      commit(state.copyWith(
          status: VideoPlayStatus.valid,
          isLoading: false,
          avLectureTest: avLectureTest));

      return true;
    } catch (e) {
      return false;
    }
  }

  Future<bool> getContentTypeCode({
    required String modelCode,
  }) async {
    bool isHtmlContentAvl = false;
    try {
      CourseDBHelper.dbPath = await getProductDatabasePath() ?? '';
      CourseDBHelper.dbName =
          '${SessionManager.instance.selectedProduct.productCode}.db';
      List<String> contentTypeCode = [];
      await CourseDBHelper.getContentTypeCode(
        modelCode,
      ).then((value) {
        contentTypeCode = value;
      });
      List<ProductContentDetailModel> avLecture = [];
      List<ProductContentDetailModel> avLectureTest = [];
      List<List<ProductContentDetailModel>> avTotalLectureContent = [];

      List<VNotesModel>? vNoteList = [];
      String? htmlUrl;
      for (var mContentTypeCode in contentTypeCode) {
        if (mContentTypeCode
            .equalsIgnoreCase(MtConstants.contentTypeCodeHTML)) {
          avLecture = await CourseDBHelper.getContentList(
              modelCode,
              mContentTypeCode,
              SessionManager.instance.userModel.userCode ?? "");
          var strHTML = await CourseDBHelper.getHtmlData(
              avLecture.elementAtOrNull(0)?.productContentCode ?? "");
          if (strHTML.isNotEmpty) {
            avLecture.elementAtOrNull(0)?.productContentCode = strHTML;
            isHtmlContentAvl = true;
          }

          if (isHtmlContentAvl) {
            htmlUrl = avLecture.elementAtOrNull(0)?.productContentCode;
          } else {
            htmlUrl = avLecture.elementAtOrNull(0)?.productContentCode;
          }
          avTotalLectureContent.add(avLecture);
          break;
        } else if (mContentTypeCode
            .equalsIgnoreCase(MtConstants.contentTypeCodeTestExternal)) {
          isOnline = true;
          avLectureTest = await CourseDBHelper.getContentList(
              modelCode,
              mContentTypeCode,
              SessionManager.instance.userModel.userCode ?? "");
          break;
        } else {
          if (mContentTypeCode
                  .equalsIgnoreCase(MtConstants.contentTypeCodeAVLec) ||
              mContentTypeCode
                  .equalsIgnoreCase(MtConstants.contentTypeCodeExternalLink) ||
              mContentTypeCode
                  .equalsIgnoreCase(MtConstants.contentTypeCodeYoutubeLink)) {
            isOnline = true;
            avLecture = await CourseDBHelper.getContentList(
                modelCode,
                mContentTypeCode,
                SessionManager.instance.userModel.userCode ?? "");

            avTotalLectureContent.add(avLecture);
          } else {
            isOnline = true;
            avLectureTest = await CourseDBHelper.getContentList(
                modelCode,
                mContentTypeCode,
                SessionManager.instance.userModel.userCode ?? "");
          }
        }
      }
      if (!isHtmlContentAvl) {
        avTotalLectureContent.add(avLectureTest);
      }

      if (avTotalLectureContent.length == 1) {
        var tempAvLecture = avTotalLectureContent.elementAt(0);
        if (tempAvLecture
                ?.elementAtOrNull(0)
                ?.contentTypeCode
                ?.equalsIgnoreCase(MtConstants.contentTypeCodeHTML) ==
            true) {
          commit(state.copyWith(viewHTMLContainer: true));
        } else if (tempAvLecture
                ?.elementAtOrNull(0)
                ?.contentTypeCode
                ?.equalsIgnoreCase(MtConstants.contentTypeCodeTestExternal) ==
            true) {
          commit(state.copyWith(viewHTMLContainer: false));
          if (!isEmpty(tempAvLecture.elementAtOrNull(0)?.testCode)) {
            goToTestWelcomeScreen(tempAvLecture);
          } else {
            AppMessage.errorMessage("Testnot available");
          }
        }
      }

      var tempAvLecture = avTotalLectureContent.elementAt(0);
      var tempAvLectureTest = avTotalLectureContent.elementAt(1);

      _avLecture = avLecture;

      int? viewText = 0;
      viewText =
          int.tryParse(avLecture.firstOrNull?.contentAccessCount ?? "0") ?? 0;

      productContentCodeAV = avLecture.firstOrNull?.productContentCode;
      vNoteList = avLecture.firstOrNull?.vNoteList;
      bool showSampleRate = isEmpty(avLecture.firstOrNull?.myRating);

      commit(state.copyWith(
          status: VideoPlayStatus.valid,
          contentTypeCode: contentTypeCode,
          avTotalLectureContent: avTotalLectureContent,
          isLoading: false,
          isHtmlContentAvl: isHtmlContentAvl,
          htmlUrl: htmlUrl,
          avLecture: tempAvLecture,
          showSampleRate: showSampleRate,
          avLectureTest: tempAvLectureTest,
          viewText: viewText,
          isAddedInRevision: avLecture.firstOrNull?.isRevisionAdded ?? false,
          vNoteList: vNoteList));
      return true;
    } catch (e) {
      AppMessage.errorMessage("$e");
      return false;
    }
  }

  Future<bool> playOnlineVideo({BuildContext? context}) async {
    try {
      folderLocation = pref.sdcardLocation;
      if (context?.deviceType() == ScreenType.tablet) {
        commit(state.copyWith(pauseVideo: true));
      }
      String authUrl =
          "${pref.appConfiguration?.config?.apiRootUrl ?? MtConstants.baseUrl}${sprintf("ams/getkey?KID=%1\$s", [
            productContentCodeAV
          ])}";

      if (_avLecture?.first.contentTypeCode
              .toString()
              .equalsIgnoreCase(MtConstants.contentTypeCodeExternalLink) ??
          false) {
        if (connectivityResult == ConnectivityResult.none) {
          //player show error
          AppMessage.errorMessage("Internet connection unavailable.");
        } else {
          try {
            await _homeRepository.getVideoFlag().then((value) async {
              bool isPythonFlag = value.data["VideoPalyerAPIFlag"]
                  .toString()
                  .contains("python");
              if (isPythonFlag) {
                await _homeRepository
                    .getAccessContentUrl(
                        _avLecture?.first.productContentFileUrl ?? "",
                        productContentCodeAV ?? "")
                    .then((value) async {
                  var datas = await decodeResponse(value);

                   mAVFileUrlOnline = datas?["ContentUrl"];
                  var mPlayableURL = datas?["ContentUrl"];
                  var mIsHasToken = datas?["hasToken"];
                  var SubtitleUrl = datas?["SubtitleUrl"];

                  commit(state.copyWith(
                      avFileUrlOnline: mAVFileUrlOnline,
                      playableUrl: mPlayableURL,
                      isHasToken: mIsHasToken,
                      subtitleUrl: SubtitleUrl,
                      authUrl: authUrl,
                      pauseVideo: false));
                });
              } else {
                await generateUrlWithAssetName(
                    _avLecture?.first.productContentFileUrl ?? "",
                    productContentCodeAV ?? "");
              }
            });
          } catch (e) {
            AppMessage.errorMessage("Unknown Error");
          }
        }
      } else {
        // offline video play
        // write a logic  here  fetch data from  downloaded video
        if (false) {
        } else {
          if (connectivityResult == ConnectivityResult.none) {
            //player show error

            AppMessage.errorMessage("Internet connection unavailable.");
          } else {
            try {
              await _homeRepository.getVideoFlag().then((value) async {
                bool isPythonFlag = value.data["VideoPalyerAPIFlag"]
                    .toString()
                    .contains("python");
                if (isPythonFlag) {
                  await _homeRepository
                      .getAccessContentUrl(
                          _avLecture?.first.productContentFileUrl ?? "",
                          productContentCodeAV ?? "")
                      .then((value) async {
                    var datas = await decodeResponse(value);
                    var mAVFileUrlOnline = datas?["ContentUrl"];
                    var mPlayableURL = datas?["ContentUrl"];
                    var mIsHasToken = datas?["hasToken"];
                    var SubtitleUrl = datas?["SubtitleUrl"];
                    commit(state.copyWith(
                        avFileUrlOnline: mAVFileUrlOnline,
                        playableUrl: mPlayableURL,
                        isHasToken: mIsHasToken,
                        subtitleUrl: SubtitleUrl,
                        authUrl: authUrl));
                  });
                } else {
                  await generateUrlWithAssetName(
                      _avLecture?.first.productContentFileUrl ?? "",
                      productContentCodeAV ?? "");
                }
              });
            } catch (e) {
              // AppMessage.errorMessage("${Response}");
            }
          }
        }
      }

      return true;
    } catch (e) {
      AppMessage.errorMessage("$e");
      return false;
    }
  }

  Future<int> fetchVideoPauseDuration() async {
    int videoPosition = 0;

    try {
      CourseDBHelper.dbPath = await getProductDatabasePath() ?? '';
      CourseDBHelper.dbName =
          '${SessionManager.instance.selectedProduct.productCode}.db';
      await CourseDBHelper.getVideoPauseDuration(
        productContentCode: productContentCodeAV,
      ).then((value) {
        videoPosition = value;
      });
    } catch (e) {}
    commit(state.copyWith(
      videoPosition: videoPosition,
    ));
    return videoPosition;
  }

  Future<Map<String, dynamic>?> decodeResponse(Response response) async {
    var encVal = response.headers["ENC"] != null ? true : false;
    if (encVal) {
      if (response.data.containsKey("ApiData")) {
        try {
          String strEncResponse = response.data["ApiData"];
          String key = Keys.adminTempKey; // Retrieve key from resources
          String? strIV;
          if (pref.userModel?.userCode == null ||
              (pref.userModel?.userCode?.length ?? 0) < 16) {
            strIV = key;
          } else {
            strIV = pref.userModel?.userCode?.substring(0, 16);
          }

          var strDecResponse = await Base64Utils.callDartEncryption(
              strEncResponse, strIV ?? "", key);
          Map<String, dynamic> objDec = json.decode(strDecResponse ?? "");
          return objDec;
        } catch (e) {
          return null;
        }
      }
      return null;
    }
    return null;
  }

  Future<String?> getDestinationFile(String imageName) async {
   var  tempImageName = '$imageName.png';
    Directory? appFilesDir = await getExternalStorageDirectory();
    if (appFilesDir != null) {
      Directory plThumbnailDir = Directory('${appFilesDir.path}/PlThumbnail');
      if (!await plThumbnailDir.exists()) {
        await plThumbnailDir.create(recursive: true);
        try {
          File nomediaFile = File('${plThumbnailDir.path}/.nomedia');
          await nomediaFile.create();
        } catch (e) {
          print(
              'Can\'t create ".nomedia" file in application external cache directory');
          return null;
        }
      }
      return '${plThumbnailDir.path}/$tempImageName';
    } else {
      return null;
    }
  }

  Future<bool> getCreatedThumbnailPath(
      String revisionName, isRemoveInRevision) async {
    var ui8List;
    var path;
    final connectivityResult = Connectivity().checkConnectivity();

    try {
      if (SessionManager.instance.selectedProduct.isOnline == true) {
        if (connectivityResult != ConnectivityResult.none) {
          //  ui8List = await callNativeThumFromVideo(mAVFileUrlOnline ?? "");
          ui8List = await VideoThumbnail.thumbnailFile(
              video:  state. avFileUrlOnline  ?? "", imageFormat: ImageFormat.PNG);
        }
      } else {
        if (false) {
          // todo: write a sdcard function here.
          var relativeUrl = mAVFileUrlOnline?.replaceAll("\\.mp4", "\\.jpg");
          var mFolderLocation = folderLocation;
        } else {
          try {
            ui8List = await VideoThumbnail.thumbnailFile(
                video:  state. avFileUrlOnline  ?? "",
                imageFormat: ImageFormat.PNG);
          } catch (e) {
            print(e);
          }
          //await callNativeThumFromVideo(mAVFileUrlOnline ?? "");
        }
      }
      if (ui8List != null) {
        path = await getDestinationFile(productContentCodeAV ?? "");
        await Utils.copyStringToDestination(ui8List, path);
      }

      RevisionModel revisionModel = RevisionModel();
      revisionModel.productContentCode = productContentCodeAV;
      revisionModel.revisionName = revisionName;
      revisionModel.subjectCode =
          SessionManager.instance.selectedSubject?.subjectCode;
      revisionModel.moduleCode = _avLecture?.elementAtOrNull(0)?.moduleCode;
      revisionModel.thumbPath = path;
      await insertRevisionColumnInCourseDB();
      CourseDBHelper.dbPath = await getProductDatabasePath() ?? '';
      CourseDBHelper.dbName =
          '${SessionManager.instance.selectedProduct.productCode}.db';

      var isSuccess = await CourseDBHelper.manipulateRevisionDetails(
          revisionModel, SessionManager.instance.userModel.userCode ?? "");

      if (isSuccess) {
        AppMessage.successMessage("Saved Successfully.");
      } else {
        AppMessage.errorMessage("Unable to save revision list. Try Again.");
      }

      commit(state.copyWith(isAddedInRevision: !isRemoveInRevision));
      return true;
    } catch (e) {
      print(e);
      return true;
    }
  }

  Future<void> insertRevisionColumnInCourseDB() async {
    CourseDBHelper.dbPath = await getProductDatabasePath() ?? '';
    CourseDBHelper.dbName =
        '${SessionManager.instance.selectedProduct.productCode}.db';

    var query =
        "create table if not exists ${CourseDBTableColumn.tableRevision}(${CourseDBTableColumn.columnRevisionProductContentCode} TEXT ,${CourseDBTableColumn.columnRevisionName} TEXT ,${CourseDBTableColumn.columnRevisionUserCode} TEXT ,${CourseDBTableColumn.columnRevisionSubjectCode} TEXT ,${CourseDBTableColumn.columnRevisionThumbPath} TEXT ,${CourseDBTableColumn.columnRevisionSequence} INTEGER  DEFAULT 0 )";
    CourseDBHelper.insertTableIfNotAvailableInTable(query);
  }

  Future<void> searchVideoInRevisionList() async {
    CourseDBHelper.dbPath = await getProductDatabasePath() ?? '';
    CourseDBHelper.dbName =
        '${SessionManager.instance.selectedProduct.productCode}.db';
    var data = false;
    data = await CourseDBHelper.searchDataInRevisionList(
        productContentCodeAV ?? "");

    commit(
        state.copyWith(status: VideoPlayStatus.valid, isAddedInRevision: data));
  }

  Future<void> deleteRevisionListItem(bool isRemoveInRevision) async {
    CourseDBHelper.dbPath = await getProductDatabasePath() ?? '';
    CourseDBHelper.dbName =
        '${SessionManager.instance.selectedProduct.productCode}.db';
    await CourseDBHelper.deleteRevisionListItem(productContentCodeAV ?? "",
        SessionManager.instance.userModel.userCode ?? "");

    commit(state.copyWith(isAddedInRevision: !isRemoveInRevision));
  }

  Future<String?> callNativeThumFromVideo(String videoPat) async {
    try {
      var arguments = {'videoPath': videoPat};
      var v = await platform.invokeMethod("nativeThumFromVideo", arguments);
      // {"response": response, "strIV": strIV, "key": key}
      return v;
    } catch (e) {}
    return null;
  }

  Future<void> updateVideoPauseStatus({int? videoTimePosition}) async {
    CourseDBHelper.dbPath = await getProductDatabasePath() ?? '';
    CourseDBHelper.dbName =
        '${SessionManager.instance.selectedProduct.productCode}.db';
    await CourseDBHelper.updateVideoPauseStatus(
        productContentCode: productContentCodeAV ?? "",
        time: videoTimePosition ?? 1000);
  }

  Future<void> setVideoCompleteData(
      VideoPlayerValue? value, String? chapterCode) async {
    CourseDBHelper.dbPath = await getProductDatabasePath() ?? '';
    CourseDBHelper.dbName =
        '${SessionManager.instance.selectedProduct.productCode}.db';

    double total;
    total = ((value?.position.inMilliseconds ?? 0) *
        100 /
        (value?.duration.inMilliseconds ?? 1));
    var currentDurationInSecond =
        ((value?.duration.inMilliseconds ?? 0) / 1000).round();

    if (currentDurationInSecond > 5) {
      UserActivityContentDetailModel userActivity =
          UserActivityContentDetailModel();

      userActivity.userCode = SessionManager.instance.userModel.userCode;
      userActivity.userActivityIndividualID = Utils.getUniqueID(
          SessionManager.instance.userModel.userCode ?? "", "ACT-CONTENT-I-ID");
      userActivity.accessDate = formatter.format(DateTime.now());

      String batchCode =
          SessionManager.instance.listBatchModel.first.batchCode ?? "0";
      String centerCode =
          SessionManager.instance.listBatchModel.first.centerCode ?? "0";
      String batchCodeFromDB = pref.userLectureBatchCode ?? "";

      if (batchCodeFromDB.isNotEmpty) {
        batchCode = batchCodeFromDB;
      }
      userActivity.centerCode = centerCode;
      userActivity.batchCode = batchCode;
      userActivity.accessDuration = currentDurationInSecond.toString();
      userActivity.productContentCode = _avLecture?.first.productContentCode;
      userActivity.productCode =
          SessionManager.instance.selectedProduct.productCode;

      int? accessCount = await CourseDBHelper.getStudentActivityAccessCount(
          productContentCode: _avLecture?.first.productContentCode ?? "",
          userCode: SessionManager.instance.userModel.userCode ?? "",
          batchCode: batchCode ?? "",
          centerCode: centerCode ?? "");
      updateVideoPauseStatus(videoTimePosition: 0);
      AppLogger.log("setVideoCompleteData total : $total");

      await CourseDBHelper.insertStudentContentActivityIndividualDetails(
          userActivity, 0);

      if (total > 90) {
        accessCount = accessCount + 1;

        await CourseDBHelper.manipulateStudentContentActivitySummaryDetails(
            userActivity, accessCount.toString(), "");
      } else {
        AppLogger.log("setVideoCompleteData total : $total");

        if (accessCount == 0) {
          userActivity.accessDuration = "";
        } else {
          accessCount = accessCount + 1;
          await CourseDBHelper.manipulateStudentContentActivitySummaryDetails(
              userActivity, accessCount.toString(), "");
        }
      }
      int viewText = accessCount;
      if (connectivityResult != ConnectivityResult.none) {
        if (SessionManager.instance.userModel.userCode?.isNotEmpty == true) {
          WorkManagerService.instance.handleActionUploadUserActivity(
            productContentCode: _avLecture?.first.productContentCode ?? "",
            productCode: SessionManager.instance.selectedProduct.productCode,
            userCode: SessionManager.instance.userModel.userCode,
          );
        }
      }

      int? totalDurationInSecond = value?.duration.inSeconds;
      await uploadGamificationData(
          productContentCode: _avLecture?.first.productContentCode,
          moduleCode: _avLecture?.first.moduleCode,
          chapterCode: chapterCode,
          eventName: "Video",
          rating: 0,
          eventTotalTime: totalDurationInSecond,
          eventTimeSpent: 0,
          testScore: "0",
          isShowAnimation: false);
      commit(state.copyWith(viewText: viewText));
    }
  }

  uploadGamificationData(
      {String? productContentCode,
      String? moduleCode,
      String? chapterCode,
      String? eventName,
      int? rating,
      int? eventTotalTime,
      int? eventTimeSpent,
      String? testScore,
      bool? isShowAnimation}) {
    GamificationModel gamification = GamificationModel();
    String? subjectCode = SessionManager.instance.selectedSubject?.subjectCode;

    gamification.userCode = SessionManager.instance.userModel.userCode;
    gamification.productCode =
        SessionManager.instance.selectedProduct.productCode;

    gamification.subjectCode = subjectCode;
    gamification.chapterCode = chapterCode;
    gamification.moduleCode = moduleCode;
    gamification.productContentCode = productContentCode;
    gamification.sessionID = pref.gamificationSession;
    gamification.eventName = eventName;

    int event_seq = pref.gamificationEventSeq ?? 0;

    gamification.eventSeq = event_seq;
    gamification.createdDateTime =
        YYYYMMDDHHMMSSformatter.format(DateTime.now());
    gamification.testScore = testScore;
    gamification.rating = rating;
    gamification.sessionTimeSpent = 0;
    gamification.eventTotalTime = eventTotalTime;
    gamification.eventTimeSpent = eventTimeSpent;
    gamification.isSynced = true;

    WorkManagerService.instance.handleActionGamification(gamification);
  }

  Future<void> handleVNoteItem(List<VNotesModel> vNoteList, VNotesModel vNote,
      bool isChanged, String mode) async {
    vNote.productContentCode = productContentCodeAV;

    if (isChanged) {
      CourseDBHelper.dbPath = await getProductDatabasePath() ?? '';
      CourseDBHelper.dbName =
          '${SessionManager.instance.selectedProduct.productCode}.db';

      bool isDataAdded =
          await CourseDBHelper.manipulateStudentVNoteActivityData(
              vNote: vNote,
              userCode: SessionManager.instance.userModel.userCode ?? "",
              mode: mode);

      if (isDataAdded) {
        if (connectivityResult != ConnectivityResult.none) {
          await WorkManagerService.instance.handleActionVNoteUpload(
            courseCode: SessionManager.instance.selectedProduct.courseCode,
            productCode: productContentCodeAV,
            userCode: SessionManager.instance.userModel.userCode,
          );
        }
      }
    }
  }

  void clear() {
    commit(state.copyWith(
        status: VideoPlayStatus.invalid,
        isLoading: true,
        contentTypeCode: [],
        avTotalLectureContent: [],
        avLecture: [],
        avLectureTest: [],
        testIsLock: true,
        authUrl: '',
        playableUrl: '',
        testSolutionIsLock: true,
        isAddedInRevision: false,
        vNoteList: []));
  }

  Future<void> updateRatingInStudentContentActivitySummaryDetails(
      String rating) async {
    await CourseDBHelper.updateRatingInStudentContentActivitySummaryDetails(
        userCode: SessionManager.instance.userModel.userCode ?? "",
        productCode: SessionManager.instance.selectedProduct.productCode ?? "",
        productContentCode: productContentCodeAV ?? "",
        rating: rating);
    try {
      await _homeRepository
          .sendUserContentRatingDetails(
              userCode: SessionManager.instance.userModel.userCode,
              productContentCode: productContentCodeAV,
              rating: rating)
          .then((value) async {
        await CourseDBHelper.updateSyncStatus(
            CourseDBTableColumn.tableStudentConActSumDetails,
            CourseDBTableColumn
                .columnStudContActSummaryDetailsProductContentCode,
            productContentCodeAV ?? "",
            CourseDBTableColumn.columnStudentConActIndDetailsIsSync);
        await getUserContentRatingDetailsWithProductContentCode(
            productContentCodeAV);
      });
    } catch (e) {
      await getUserContentRatingDetailsWithProductContentCode(
          productContentCodeAV);
    }
  }

  Future<void> getUserContentRatingDetailsWithProductContentCode(
      String? productContentCodeAV) async {
    try {
      await _homeRepository
          .getUserContentRatingDetailsWithProductContentCode(
              productContentCodeAV)
          .then((value) async {
        var response = value.data.toString();

        if (response.isNotEmpty &&
            response.length > 2 &&
            response.contains("\"")) {
          response = response.substring(1, response.length - 1);
        }

        List<String> str = [];
        str.add(productContentCodeAV ?? "");
        str.add(response);

        await CourseDBHelper.insertContentRatingDetails(str);

        commit(state.copyWith(
            status: VideoPlayStatus.valid,
            showSampleRate: false,
            overAllRating: response));
      });
    } catch (e) {
      AppLogger.log(
          "error in getUserContentRatingDetailsWithProductContentCode  : ${e}");
    }
  }

  Future<void> generateUrlWithAssetName(
      String path, String productContentCode) async {
    try {
      await _homeRepository
          .getMKIOAssetName(path, productContentCode)
          .then((value) async {
        assetName = value.data["AssetName"];
        assetId = assetName.substring(assetName.length - 5);
        locatorName = "${assetId}_stream_locator";

        await getStreamLocator(assetName);
      });
    } catch (e) {
      AppMessage.errorMessage("Unknown Error");
    }
  }

  Future<void> getStreamLocator(String assetName) async {
    try {
      await _homeRepository.getStreamLocator(assetName).then((value) async {
        List<dynamic> streamingLocators = value.data['streamingLocators'];

        if (streamingLocators.length > 0) {
          await getRetrieveTracksForISMInternal(assetName);
        } else {
          await getRetrieveTracksForISM(assetName);
        }
      });
    } catch (e) {
      AppMessage.errorMessage("Unknown Error");
    }
  }

  Future<void> getRetrieveTracksForISMInternal(String assetName) async {
    try {
      await _homeRepository
          .getRetrieveTracksForISM(assetName)
          .then((value) async {
// Accessing 'spec' object
        Map<String, dynamic> specObject = value.data['spec'];

// Parsing 'files'
        List<dynamic> filesArray = specObject['files'];
        List<String> filesNames = [];
        for (var fileObject in filesArray) {
          String fileName = fileObject['name'];
          int fileSize = fileObject['size'];
          filesNames.add(fileName);
        }

        bool hasismfile = false;
        String filename = '';

        for (int i = 0; i < filesNames.length - 1; i++) {
          filename = filesNames[i];
          if (filename.contains('.ism')) {
            hasismfile = true;
            break;
          }
        }
        await getMP4URLFromStreamLocator(assetName, locatorName, hasismfile);
      });
    } catch (e) {
      AppMessage.errorMessage("Unknown Error");
    }
  }

  Future<void> getRetrieveTracksForISM(String assetName) async {
    try {
      await _homeRepository
          .getRetrieveTracksForISM(assetName)
          .then((value) async {
// Accessing 'spec' object
        Map<String, dynamic> specObject = value.data['spec'];

// Parsing 'files'
        List<dynamic> filesArray = specObject['files'];
        List<String> filesNames = [];
        for (var fileObject in filesArray) {
          String fileName = fileObject['name'];
          int fileSize = fileObject['size'];
          filesNames.add(fileName);
        }

        bool hasismfile = false;
        String filename = '';

        for (int i = 0; i < filesNames.length - 1; i++) {
          filename = filesNames[i];
          if (filename.contains('.ism')) {
            hasismfile = true;
            break;
          }
        }

        await createLocator(assetName, locatorName, hasismfile);
        //    await getMP4URLFromStreamLocator(assetName, locatorName, hasismfile);
      });
    } catch (e) {
      AppMessage.errorMessage("Unknown Error");
    }
  }

  Future<void> getMP4URLFromStreamLocator(
      String assetName, String? locatorName, bool hasISMFile) async {
    try {
      await _homeRepository
          .getMP4URLFromStreamLocator(locatorName)
          .then((value) async {
        String path = "";

        if (hasISMFile == true) {
          List<dynamic> streamingPathsArray = value.data['streamingPaths'];
          if (streamingPathsArray.isNotEmpty) {
            for (var streamingPathObject in streamingPathsArray) {
              if (streamingPathObject['streamingProtocol'] == "Hls") {
                List<dynamic> pathsArray = streamingPathObject['paths'];
                for (var pathItem in pathsArray) {
                  path = pathItem as String; // Assuming path is a String
                }
              }
            }
          } else {
            List<dynamic> downloadPathsArray = value.data['downloadPaths'];
            path = downloadPathsArray[0] as String; // Assuming path is a String
          }
        } else {
          List<dynamic> downloadPathsArray = value.data['downloadPaths'];
          path = downloadPathsArray[0] as String; // Assuming path is a String
        }

        if (isEmpty(path)) {
          await createLocator(assetName, locatorName, false);
        } else {
          var finalUrl = Endpoints.MKIOVideoUrl + path;

          mAVFileUrlOnline = finalUrl;
          var mPlayableURL = finalUrl;
          var authUrl = "";
          var mIsHasToken = true;
          var SubtitleUrl = "";

          commit(state.copyWith(
              avFileUrlOnline: mAVFileUrlOnline,
              playableUrl: mPlayableURL,
              isHasToken: mIsHasToken,
              subtitleUrl: SubtitleUrl,
              authUrl: authUrl));
        }
      });
    } catch (e) {
      AppMessage.errorMessage("Unknown Error");
    }
  }

  Future<void> createLocator(
      String assetName, String? locatorName, bool hasISMFile) async {
    try {
      await _homeRepository
          .createLocator(assetName, locatorName, hasISMFile)
          .then((value) async {
        var locatorName = value.data["name"];
        await getMP4URLFromStreamLocator(assetName, locatorName, hasISMFile);
      });
    } catch (e) {
      AppMessage.errorMessage("Unknown Error");
    }
  }
  Future<TestModel?> getTestCodeWiseTestList(
      ProductContentDetailModel? model, bool isTest) async {
    try {
      CourseDBHelper.dbPath = await getProductDatabasePath() ?? '';
      CourseDBHelper.dbName =
      '${SessionManager.instance.selectedProduct.productCode}.db';

      TestModel? test =
      await CourseDBHelper.getTestCodeWiseTestList(model?.testCode ?? "");
      return test;
    } catch (e) {
      return null;
    }
  }
// todo:Linn  navigate to testWelcomeScreen
  void goToTestWelcomeScreen(List<ProductContentDetailModel> tempAvLecture) {}
}

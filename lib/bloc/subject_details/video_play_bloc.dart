import 'dart:convert';
import 'dart:io';
import 'dart:typed_data';

import 'package:connectivity_plus/connectivity_plus.dart';
import 'package:dio/src/response.dart';
import 'package:flutter/services.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:json_string/json_string.dart';
import 'package:path_provider/path_provider.dart';
import 'package:robomate/repository/home_repo.dart';
import 'package:sprintf/sprintf.dart';
import 'package:sqflite/sqflite.dart';

import '../../helpers/app_common.dart';
import '../../helpers/app_message.dart';
import '../../helpers/db_helper/course_db_helper.dart';
import '../../models/product_content_details_model.dart';
import '../../repository/auth_repo.dart';
import '../../storage/app_shared_pref.dart';
import '../../utils/encryption_manager.dart';
import '../../utils/enums/sub_scription_type.dart';
import '../../utils/session_manager.dart';
import '../base_bloc.dart';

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

  String? avFileUrlOnline;
  String? playableUrl;
  String? avFileUrlOffline;
  bool isHasToken = false;
  String? subtitleUrl;
  String? authUrl;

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
      this.avFileUrlOnline,
      this.playableUrl,
      this.avFileUrlOffline,
      this.isHasToken = false,
      this.subtitleUrl,
      this.authUrl});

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
      String? avFileUrlOffline,
      bool? isHasToken,
      String? subtitleUrl,
      String? authUrl}) {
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
        avFileUrlOnline: avFileUrlOnline ?? this.avFileUrlOnline,
        playableUrl: playableUrl ?? this.playableUrl,
        avFileUrlOffline: avFileUrlOffline ?? this.avFileUrlOffline,
        isHasToken: isHasToken ?? this.isHasToken,
        subtitleUrl: subtitleUrl ?? this.subtitleUrl,
        authUrl: authUrl ?? this.authUrl);
  }

  @override
  String toString() {
    return '''VideoPlayState { status: $status }''';
  }
}

class VideoPlayBloc extends BaseCubit<VideoPlayState> {
  VideoPlayBloc() : super(initialValue: VideoPlayState());

  final HomeRepository _homeRepository = HomeRepository();

  List<ProductContentDetailModel>? _avLecture;
  String? productContentCodeAV;
  var platform = const MethodChannel("example.robomate/channel");

  final connectivityResult = Connectivity().checkConnectivity();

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
      AppLogger.log(e.toString());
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
      AppLogger.log("$e");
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
      String? htmlUrl;
      for (var mContentTypeCode in contentTypeCode) {
        if (mContentTypeCode.equalsIgnoreCase("11")) {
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
          AppLogger.log("avLecture : ${avLecture.first.contentTypeCode}");
          break;
        } else if (mContentTypeCode.equalsIgnoreCase("12")) {
          avLectureTest = await CourseDBHelper.getContentList(
              modelCode,
              mContentTypeCode,
              SessionManager.instance.userModel.userCode ?? "");
          AppLogger.log(
              "avLectureTest : ${avLectureTest.first.contentTypeCode}");
          break;
        } else {
          if (mContentTypeCode.equalsIgnoreCase("01") ||
              mContentTypeCode.equalsIgnoreCase("09") ||
              mContentTypeCode.equalsIgnoreCase("10")) {
            avLecture = await CourseDBHelper.getContentList(
                modelCode,
                mContentTypeCode,
                SessionManager.instance.userModel.userCode ?? "");
            AppLogger.log("avLecture : ${avLecture.first.contentTypeCode}");
            avTotalLectureContent.add(avLecture);
          } else {
            avLectureTest = await CourseDBHelper.getContentList(
                modelCode,
                mContentTypeCode,
                SessionManager.instance.userModel.userCode ?? "");
            AppLogger.log(
                "avLectureTest : ${avLectureTest.first.contentTypeCode}");
          }
        }
      }
      if (!isHtmlContentAvl) {
        avTotalLectureContent.add(avLectureTest);
      }
      var tempAvLecture = avTotalLectureContent.elementAt(0);
      var tempAvLectureTest = avTotalLectureContent.elementAt(1);

      _avLecture = avLecture;
      productContentCodeAV = avLecture.firstOrNull?.productContentCode;
      commit(state.copyWith(
          status: VideoPlayStatus.valid,
          contentTypeCode: contentTypeCode,
          avTotalLectureContent: avTotalLectureContent,
          isLoading: false,
          isHtmlContentAvl: isHtmlContentAvl,
          htmlUrl: htmlUrl,
          avLecture: tempAvLecture,
          avLectureTest: tempAvLectureTest));
      AppLogger.log("isLoading is false");
      return true;
    } catch (e) {
      AppLogger.log("$e");
      AppMessage.errorMessage("$e");
      return false;
    }
  }

  Future<bool> playOnlineVideo() async {
    try {
      String authUrl =
          "${pref.appConfiguration?.config?.apiRootUrl ?? "https://roboapi.robomateplus.in/"}${sprintf("ams/getkey?KID=%1\$s", [
            productContentCodeAV
          ])}";

      if (_avLecture?.first.contentTypeCode.toString().equalsIgnoreCase("09") ??
          false) {
        if (connectivityResult == ConnectivityResult.none) {
          //player show error

          AppMessage.errorMessage("Internet connection unavailable.");
        } else {
          await _homeRepository
              .getAccessContentUrl(
                  _avLecture?.first.productContentFileUrl ?? "",
                  productContentCodeAV ?? "")
              .then((value) {
            var mAVFileUrlOnline = value.data["ContentUrl"];
            var mPlayableURL = value.data["ContentUrl"];
            var mIsHasToken = value.data["hasToken"];
            var SubtitleUrl = value.data["SubtitleUrl"];
            AppLogger.log("mPlayableURL 1  ${mPlayableURL}");

            commit(state.copyWith(
                avFileUrlOnline: mAVFileUrlOnline,
                playableUrl: mPlayableURL,
                isHasToken: mIsHasToken,
                subtitleUrl: SubtitleUrl,
                authUrl: authUrl));
          });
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

              AppLogger.log("mPlayableURL 2  ${mPlayableURL}");
              commit(state.copyWith(
                  avFileUrlOnline: mAVFileUrlOnline,
                  playableUrl: mPlayableURL,
                  isHasToken: mIsHasToken,
                  subtitleUrl: SubtitleUrl,
                  authUrl: authUrl));
            });
          }
        }
      }

      return true;
    } catch (e) {
      AppMessage.errorMessage("$e");
      return false;
    }
  }

  Future<Map<String, dynamic>?> decodeResponse(Response response) async {
    var encVal = response.headers["ENC"] != null ? true : false;
    if (encVal) {
      if (response.data.containsKey("ApiData")) {
        try {
          String strEncResponse = response.data["ApiData"];
          // Uint8List byteResponse = base64.decode(strEncResponse);
          String key = "er48nsjPH7G593mj"; // Retrieve key from resources
          String? strIV;
          if (pref.userModel?.userCode == null ||
              (pref.userModel?.userCode?.length ?? 0) < 16) {
            strIV = key;
          } else {
            strIV = pref.userModel?.userCode?.substring(0, 16);
          }
          AppLogger.log("strIV--> $strIV");
          AppLogger.log("strEncResponse--> $strEncResponse");
          AppLogger.log("key--> $key");

          var strDecResponse =
              await callNativeEncryption(strEncResponse, strIV ?? "", key);
          AppLogger.log("strDec--> $strDecResponse");
          /*  final jsonString = JsonString(strDecResponse ?? "");
          AppLogger.log("jsonString--> $jsonString");*/

          Map<String, dynamic> objDec = json.decode(strDecResponse ?? "");
          AppLogger.log("objDec--> $strDecResponse");
          return objDec;
        } catch (e) {
          AppLogger.log("$e");
          return null;
        }
      }
      return null;
    }
    return null;
  }

  Future<String?> callNativeEncryption(
      String response, String strIV, String key) async {
    try {
      var arguments = {'response': response, 'strIV': strIV, 'key': key};
      var v = await platform.invokeMethod("nativeEncryption", arguments);
      // {"response": response, "strIV": strIV, "key": key}
      return v;
    } catch (e) {
      print('Error calling native method: $e');
    }
    return null;
  }
}

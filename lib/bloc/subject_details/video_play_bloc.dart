import 'dart:io';

import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:path_provider/path_provider.dart';
import 'package:sqflite/sqflite.dart';

import '../../helpers/app_common.dart';
import '../../helpers/app_message.dart';
import '../../helpers/db_helper/course_db_helper.dart';
import '../../models/product_content_details_model.dart';
import '../../repository/auth_repo.dart';
import '../../storage/app_shared_pref.dart';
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
      this.isHtmlContentAvl});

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
      bool? isHtmlContentAvl}) {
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
        isHtmlContentAvl: isHtmlContentAvl ?? this.isHtmlContentAvl);
  }

  @override
  String toString() {
    return '''VideoPlayState { status: $status }''';
  }
}

class VideoPlayBloc extends BaseCubit<VideoPlayState> {
  VideoPlayBloc() : super(initialValue: VideoPlayState());

  final AuthRepository _authRepository = AuthRepository();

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

  Future<void> getContentTypeCode({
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

      commit(state.copyWith(
          status: VideoPlayStatus.valid,
          contentTypeCode: contentTypeCode,
          avTotalLectureContent: avTotalLectureContent,
          isLoading: false,
          isHtmlContentAvl: isHtmlContentAvl,
          htmlUrl: htmlUrl,
          avLecture: tempAvLecture,
          avLectureTest: tempAvLectureTest));
    } catch (e) {
      AppLogger.log("$e");
    }
  }
}

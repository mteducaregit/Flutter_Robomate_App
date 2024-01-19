import 'dart:convert';

import 'package:flutter/services.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:robomate/helpers/app_common.dart';
import 'package:robomate/models/banner_model.dart';
import 'package:robomate/models/course_model.dart';
import 'package:robomate/models/demo_video_model.dart';
import 'package:robomate/models/live_stats_model.dart';
import 'package:robomate/repository/home_repo.dart';
import 'package:robomate/utils/session_manager.dart';

import '../helpers/app_message.dart';
import '../helpers/db_helper.dart';
import '../models/product_model.dart';
import '../utils/session_manager.dart';
import 'base_bloc.dart';

enum HomeStatus {
  invalid,
  valid,
}

// State
class HomeState {
  HomeStatus status;
  final List<Tbcnt> tbcntList;
  final List<Tblst> tblistList;
  int selectedTbListIndex = 0;
  int liveStatusBlinkCurrentIndex = 0;
  int radorCurrentIndex = 0;
  String? courseCode = '';
  String? productCode = '';
  HomeState(
      {this.status = HomeStatus.invalid,
      this.tbcntList = const [],
      this.tblistList = const [],
      this.selectedTbListIndex = 0,
      this.liveStatusBlinkCurrentIndex = 0,
      this.radorCurrentIndex = 0,
      this.courseCode = '',
      this.productCode = ''});

  HomeState copyWith(
      {HomeStatus? status,
      List<Tbcnt>? tbcntList,
      List<Tblst>? tblistList,
      int? selectedTbListIndex,
      int? liveStatusBlinkCurrentIndex,
      int? radorCurrentIndex,
      String? courseCode,
      String? productCode}) {
    return HomeState(
      status: status ?? this.status,
      tbcntList: tbcntList ?? this.tbcntList,
      tblistList: tblistList ?? this.tblistList,
      selectedTbListIndex: selectedTbListIndex ?? this.selectedTbListIndex,
      liveStatusBlinkCurrentIndex:
          liveStatusBlinkCurrentIndex ?? this.liveStatusBlinkCurrentIndex,
      radorCurrentIndex: radorCurrentIndex ?? this.radorCurrentIndex,
      courseCode: courseCode ?? this.courseCode,
      productCode: productCode ?? this.productCode,
    );
  }

  @override
  String toString() {
    return '''HomeState { status: $status }''';
  }
}

class HomeBloc extends BaseCubit<HomeState> {
  HomeBloc() : super(initialValue: HomeState());
  final HomeRepository _homeRepository = HomeRepository();
  LiveStatsModel? liveStatsData;
  bool isLiveDataReceive = false;
  List<String> rador = [
    'assets/images/radors/radar_01.png',
    'assets/images/radors/radar_02.png',
    'assets/images/radors/radar_03.png',
    'assets/images/radors/radar_04.png',
    'assets/images/radors/radar_05.png',
    'assets/images/radors/radar_06.png',
    'assets/images/radors/radar_07.png',
    'assets/images/radors/radar_08.png',
    'assets/images/radors/radar_09.png',
    'assets/images/radors/radar_10.png',
    'assets/images/radors/radar_11.png',
    'assets/images/radors/radar_12.png',
    'assets/images/radors/radar_13.png',
    'assets/images/radors/radar_14.png',
  ];

  List<String> liveStateBlink = [
    'assets/images/livestate/live_state_blink_01.webp',
    'assets/images/livestate/live_state_blink_02.webp',
    'assets/images/livestate/live_state_blink_03.webp',
    'assets/images/livestate/live_state_blink_04.webp'
  ];

  Future<BannerModelResponse?> getProductBanner(String? productCode) async {
    try {
      return await _homeRepository
          .getProductBanner(productCode)
          .then((response) {
        return BannerModelResponse.fromJson(response.data);
      });
    } catch (e) {
      rethrow;
    }
  }

  Future getAllLMSCourseList() async {
    try {
      await _homeRepository.getAllLMSCourseList().then((response) {
        final categoryResponse = CourseCategoryResponse.fromJson(response.data);
        print(categoryResponse);
      });
    } catch (e) {
      AppMessage.errorMessage(e.toString());
      rethrow;
    }
  }

  Future getLiveStats() async {
    try {
      return await _homeRepository.getLiveStats().then((response) {
        final datas = LiveStatsModel.fromJson(response.data);
        AppLogger.log("LiveStatsModel data : ${datas.toJson()}");
        liveStatsData = datas;
        isLiveDataReceive = true;
        commit(state.copyWith(status: HomeStatus.valid));
        return true;
      });
    } catch (e) {
      liveStatsData?.statData?.clear();
      rethrow;
    }
  }

  Future<bool> logout() async {
    try {
      return await _homeRepository.logout().then((response) {
        deleteDemoYoutubeVideo();
        pref.isLoggedIn = false;
        pref.userModel = null;
        return true;
      });
    } catch (e) {
      AppMessage.errorMessage(e.toString());
      rethrow;
    }
  }

  getYoutubeTbcntList(int index) async {
    var code = state.tblistList.elementAtOrNull(index)?.code;
    AppLogger.log("getYoutubeTbcntList code:  $code");
    var tbcnt = await DBHelper.getYoutubeTbcntList(code!);
    AppLogger.log("getYoutubeTbcntList:  ${state.tbcntList}");
    commit(state.copyWith(
        status: HomeStatus.valid,
        tbcntList: tbcnt,
        selectedTbListIndex: index));
    AppLogger.log("getYoutubeTbcntList index :${index}");
  }

  getYoutubeTblstList() async {
    var tblst = await DBHelper.getYoutubeTblstList();
    commit(state.copyWith(status: HomeStatus.valid, tblistList: tblst));
    await getYoutubeTbcntList(0);
    AppLogger.log("getYoutubeTblstList:  ${state.tblistList}");
  }

  deleteDemoYoutubeVideo() async {
    await DBHelper.deleteDemoYoutubeVideos();
  }

  Future<BannerModelResponse> loadBannerFromLocal() async {
    String data = await rootBundle.loadString('assets/banner_message.json');
    return BannerModelResponse.fromJson(jsonDecode(data));
  }

  initialiseData() async {
    SessionManager.instance.userModel = pref.userModel!;
    if (SessionManager.instance.userModel.userCode != null) {
      loadDataFromDB(SessionManager.instance.userModel.userCode!);
    }
  }

  //load data from DB
  loadDataFromDB(String userCode) async {
    final listProductModel = await DBHelper.getUserProductDetails(userCode);
    final listBatchModel = await DBHelper.getUserBatchDetails(userCode);
    SessionManager.instance.listProductModel = listProductModel;
    SessionManager.instance.listBatchModel = listBatchModel;
  }

  radorImageChange() {
    var curretRadorIndex = ((state.radorCurrentIndex + 1) % rador.length);
    commit(state.copyWith(
        status: HomeStatus.valid, radorCurrentIndex: curretRadorIndex));
  }

  liveStatsBlinkChange() {
    var curretliveStatsBlinkIndex =
        ((state.liveStatusBlinkCurrentIndex + 1) % liveStateBlink.length);
    commit(state.copyWith(
        status: HomeStatus.valid,
        liveStatusBlinkCurrentIndex: curretliveStatsBlinkIndex));
  }
}

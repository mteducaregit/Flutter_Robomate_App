import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:robomate/helpers/app_common.dart';
import 'package:robomate/models/demo_video_model.dart';
import 'package:robomate/repository/home_repo.dart';

import '../helpers/app_message.dart';
import '../helpers/db_helper.dart';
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

  HomeState({
    this.status = HomeStatus.invalid,
    this.tbcntList = const [],
    this.tblistList = const [],
    this.selectedTbListIndex = 0,
  });

  HomeState copyWith(
      {HomeStatus? status,
      List<Tbcnt>? tbcntList,
      List<Tblst>? tblistList,
      int? selectedTbListIndex}) {
    return HomeState(
      status: status ?? this.status,
      tbcntList: tbcntList ?? this.tbcntList,
      tblistList: tblistList ?? this.tblistList,
      selectedTbListIndex: selectedTbListIndex ?? this.selectedTbListIndex,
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

  Future getProductBanner(String? productCode) async {
    try {
      return await _homeRepository.getProductBanner(productCode).then((response) {
        return true;
      });
    } catch (e) {
      rethrow;
    }
  }

  Future<bool> logout() async {
    try {
      return await _homeRepository.logout().then((response) {
        deleteDemoYoutubeVideo();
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
}

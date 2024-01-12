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

  HomeState({
    this.status = HomeStatus.invalid,
  });

  HomeState copyWith({
    HomeStatus? status,
  }) {
    return HomeState(
      status: status ?? this.status,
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
  List<Tbcnt> tbcntList = [];
  List<Tblst> tblistList = [];
  int selectedTbListIndex = 0;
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
    var code = tblistList.elementAtOrNull(index)?.code;
    AppLogger.log("getYoutubeTbcntList code:  $code");
    tbcntList.clear();
    var tbcnt = await DBHelper.getYoutubeTbcntList(code!);
    selectedTbListIndex = index;
    tbcntList.addAll(tbcnt);
    AppLogger.log("getYoutubeTbcntList:  $tbcntList");
    commit(state.copyWith(status: HomeStatus.valid));
  }

  getYoutubeTblstList() async {
    tblistList.clear();
    var tblst = await DBHelper.getYoutubeTblstList();
    tblistList.addAll(tblst);
    await getYoutubeTbcntList(0);
    AppLogger.log("getYoutubeTblstList:  $tblistList");
    commit(state.copyWith(status: HomeStatus.valid));
  }

  deleteDemoYoutubeVideo() async {
    await DBHelper.deleteDemoYoutubeVideos();
  }
}

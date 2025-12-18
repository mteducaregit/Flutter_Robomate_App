import 'package:mtcomman/helpers/app_common.dart';

import 'package:mtcomman/models/demo_video_model.dart';
import 'package:mtcomman/bloc/base_bloc.dart';

enum YoutubeStatus {
  invalid,
  valid,
}

// State
class YoutubeState {
  YoutubeStatus status;

  YoutubeState({
    this.status = YoutubeStatus.invalid,
  });

  YoutubeState copyWith({
    YoutubeStatus? status,
  }) {
    return YoutubeState(
      status: status ?? this.status,
    );
  }

  @override
  String toString() {
    return '''YoutubeState { status: $status }''';
  }
}

class YoutubeBloc extends BaseCubit<YoutubeState> {
  YoutubeBloc() : super(initialValue: YoutubeState());
  List<Tbcnt> tbcntList = [];
  int selectedVideoIndex = 0;
  bool isFullScreen = false;
  saveDataInTbcnt(List<Tbcnt> tbcntLists) {
    tbcntList.clear();
    tbcntList.addAll(tbcntLists);
    commit(state.copyWith(status: YoutubeStatus.valid));
  }

  selectYoutubeVideoItem(int index) {
    selectedVideoIndex = index;
    commit(state.copyWith(status: YoutubeStatus.valid));
  }

  changeVideoScreenSize(bool value) {
    isFullScreen = value;
    commit(state.copyWith(status: YoutubeStatus.valid));
  }
}

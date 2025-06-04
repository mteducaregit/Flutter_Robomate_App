import 'package:flutter_bloc/flutter_bloc.dart';

import 'chapterListPro_one_time_event.dart';
import 'chapterListPro_one_time_state.dart';

class ChapterlistproOneTimeBloc
    extends Bloc<ChapterlistproOneTimeEvent, ChapterlistproOneTimeState> {
  ChapterlistproOneTimeBloc() : super(ChapterlistproOneTimeInitial()) {
    on<ChapterlistproOneTimeEvent>((event, emit) {
      switch (event) {
        case ChapterlistproOneTimeShowLoaderEvent():
          emit(ChapterlistproOneTimeShowLoader());
          break;
        case ChapterlistproOneTimeHideLoaderEvent():
          emit(ChapterlistproOneTimeHideLoader());
          break;
        case ChapterlistproOneTimeNavigateEvent():
          emit(ChapterlistproOneTimeNavigate(
            route: event.route,
            arguments: event.arguments,
          ));
          break;
        case ChapterlistproOneTimeErrorEvent():
          emit(
              ChapterlistproOneTimeShowError(errorMessage: event.errorMessage));
          break;
        case ChapterlistproOneTimeSuccessEvent():
          emit(ChapterlistproOneTimeShowSuccess(message: event.message));
          break;
      }
    });
  }
}

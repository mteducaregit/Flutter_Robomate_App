import 'package:flutter_bloc/flutter_bloc.dart';

import 'board_one_time_event.dart';
import 'board_one_time_state.dart';

class BoardOneTimeBloc extends Bloc<BoardOneTimeEvent, BoardOneTimeState> {
  BoardOneTimeBloc() : super(BoardOneTimeInitial()) {
    on<BoardOneTimeEvent>((event, emit) {
      switch (event) {
        case BoardOneTimeShowLoaderEvent():
          emit(BoardOneTimeShowLoader());
          break;
        case BoardOneTimeHideLoaderEvent():
          emit(BoardOneTimeHideLoader());
          break;
        case BoardOneTimeNavigateEvent():
          emit(BoardOneTimeNavigate(
            route: event.route,
            arguments: event.arguments,
          ));
          break;
        case BoardOneTimeErrorEvent():
          emit(BoardOneTimeShowError(errorMessage: event.errorMessage));
          break;
        case BoardOneTimeSuccessEvent():
          emit(BoardOneTimeShowSuccess(message: event.message));
          break;
      }
    });
  }
}

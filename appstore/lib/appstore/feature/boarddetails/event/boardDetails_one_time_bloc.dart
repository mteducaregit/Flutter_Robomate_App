import 'package:flutter_bloc/flutter_bloc.dart';


import 'boardDetails_one_time_event.dart';
import 'boardDetails_one_time_state.dart';

class BoardDetailsOneTimeBloc extends Bloc<BoardDetailsOneTimeEvent, BoardDetailsOneTimeState> {
  BoardDetailsOneTimeBloc() : super(BoardDetailsOneTimeInitial()) {
    on<BoardDetailsOneTimeEvent>((event, emit) {
      switch (event) {
        case BoardDetailsOneTimeShowLoaderEvent():
          emit(BoardDetailsOneTimeShowLoader());
          break;
        case BoardDetailsOneTimeHideLoaderEvent():
          emit(BoardDetailsOneTimeHideLoader());
          break;
        case BoardDetailsOneTimeNavigateEvent():
          emit(BoardDetailsOneTimeNavigate(
            route: event.route,
            arguments: event.arguments,
          ));
          break;
        case BoardDetailsOneTimeErrorEvent():
          emit(BoardDetailsOneTimeShowError(errorMessage: event.errorMessage));
          break;
        case BoardDetailsOneTimeSuccessEvent():
          emit(BoardDetailsOneTimeShowSuccess(message: event.message));
          break;
      }
    });
  }
}
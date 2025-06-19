import 'package:flutter_bloc/flutter_bloc.dart';

import 'getUpdateUserDetails_one_time_event.dart';
import 'getUpdateUserDetails_one_time_state.dart';

class GetUpdateUserDetailsOneTimeBloc extends Bloc<
    GetUpdateUserDetailsOneTimeEvent, GetUpdateUserDetailsOneTimeState> {
  GetUpdateUserDetailsOneTimeBloc()
      : super(GetUpdateUserDetailsOneTimeInitial()) {
    on<GetUpdateUserDetailsOneTimeEvent>((event, emit) {
      switch (event) {
        case GetUpdateUserDetailsOneTimeShowLoaderEvent():
          emit(GetUpdateUserDetailsOneTimeShowLoader());
          break;
        case GetUpdateUserDetailsOneTimeHideLoaderEvent():
          emit(GetUpdateUserDetailsOneTimeHideLoader());
          break;
        case GetUpdateUserDetailsOneTimeErrorEvent():
          emit(GetUpdateUserDetailsOneTimeShowError(
              errorMessage: event.errorMessage));
          break;
        case GetUpdateUserDetailsOneTimeSuccessEvent():
          emit(GetUpdateUserDetailsOneTimeShowSuccess(message: event.message));
          break;
      }
    });
  }
}

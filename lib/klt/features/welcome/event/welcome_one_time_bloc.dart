import 'package:bloc/bloc.dart';
import 'package:mtcomman/helpers/app_common.dart';

import '../../questions/model/questions_model.dart';

part 'welcome_one_time_event.dart';
part 'welcome_one_time_state.dart';

class WelcomeOneTimeBloc
    extends Bloc<WelcomeOneTimeEvent, WelcomeOneTimeState> {
  WelcomeOneTimeBloc() : super(WelcomeOneTimeInitial()) {
    on<WelcomeOneTimeEvent>((event, emit) {
      switch (event) {
        case WelcomeOneTimePassQuestionsEvent():
          emit(WelcomeOneTimePassQuestions(data: event.model));
          break;
        case WelcomeOneTimeNavigateEvent():
          emit(WelcomeOneTimeNavigate(
              route: event.route, arguments: event.arguments));
          break;
        case WelcomeOneTimeSnackBarEvent():
          emit(WelcomeOneTimeSnackBar(message: event.message));
          break;
        case WelcomeOneTimeLoadingEvent():
          emit(WelcomeOneTimeLoadingDialog(shouldShow: event.shouldShow));
          break;
        case WelcomeOneTimeNotAvailableEvent():
          emit(WelcomeOneTimeNotAvailableDialog(shouldShow: event.shouldShow));
          break;
        case WelcomeOneTimeWillUpdateEvent():
          emit(WelcomeOneTimeWillUpdateDialog(shouldShow: event.shouldShow));
          break;
      }
    });
  }
}

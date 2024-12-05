import 'package:bloc/bloc.dart';
import 'package:robomate/helpers/app_common.dart';

import '../../dynamic_question/model/dynamic_questions_model.dart';
import '../../questions/model/questions_model.dart';

part 'dynamic_welcome_one_time_event.dart';
part 'dynamic_welcome_one_time_state.dart';

class DynamicWelcomeOneTimeBloc
    extends Bloc<DynamicWelcomeOneTimeEvent, DynamicWelcomeOneTimeState> {
  DynamicWelcomeOneTimeBloc() : super(DynamicWelcomeOneTimeInitial()) {
    on<DynamicWelcomeOneTimeEvent>((event, emit) {
      switch (event) {
        case DynamicWelcomeOneTimePassQuestionsEvent():
          emit(DynamicWelcomeOneTimePassQuestions(data: event.model,onlineAssignmentId: event.onlineAssignmentId));
          break;
        case DynamicWelcomeOneTimeNavigateEvent():
          emit(DynamicWelcomeOneTimeNavigate(
              route: event.route, arguments: event.arguments));
          break;
        case DynamicWelcomeOneTimeSnackBarEvent():
          emit(DynamicWelcomeOneTimeSnackBar(message: event.message));
          break;
        case DynamicWelcomeOneTimeLoadingEvent():
          emit(DynamicWelcomeOneTimeLoadingDialog(shouldShow: event.shouldShow));
          break;
        case DynamicWelcomeOneTimeNotAvailableEvent():
          emit(DynamicWelcomeOneTimeNotAvailableDialog(shouldShow: event.shouldShow));
          break;
        case DynamicWelcomeOneTimeShowUpdaterAlertEvent():
          emit(DynamicWelcomeOneTimeTestUpdateAlertDialog(shouldShow: event.shouldShow));
        case DynamicWelcomeOneTimeWillUpdateEvent():
          emit(DynamicWelcomeOneTimeWillUpdateDialog(shouldShow: event.shouldShow));
          break;
      }
    });
  }
}

import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:robomate/klt/features/answers/model/answer_model.dart';

part 'summary_one_time_event.dart';
part 'summary_one_time_state.dart';

class SummaryOneTimeBloc
    extends Bloc<SummaryOneTimeEvent, SummaryOneTimeState> {
  SummaryOneTimeBloc() : super(SummaryOneTimeInitial()) {
    on<SummaryOneTimeEvent>((event, emit) {
      switch (event) {
        case SummaryOneTimeSnackEvent():
          emit(SummaryOneTimeSnack(message: event.message));
          break;
        case SummaryOneTimeOkDialogEvent():
          emit(SummaryOneTimeOkDialog(
              message: event.message, shouldShow: event.shouldShow));
          break;
        case SummaryOneTimePassAnswersEvent():
          emit(SummaryOneTimePassAnswers(model: event.model));
          break;
        case SummaryOneTimeNavigateEvent():
          emit(SummaryOneTimeNavigate(
              route: event.route, arguments: event.arguments));
          break;
      }
    });
  }
}

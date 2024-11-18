import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:robomate/klt/features/answers/model/answer_model.dart';

import '../../dynamic_answer/model/dynamic_answer_model.dart';

part 'dynamic_summary_one_time_event.dart';
part 'dynamic_summary_one_time_state.dart';

class DynamicSummaryOneTimeBloc
    extends Bloc<DynamicSummaryOneTimeEvent, DynamicSummaryOneTimeState> {
  DynamicSummaryOneTimeBloc() : super(DynamicSummaryOneTimeInitial()) {
    on<DynamicSummaryOneTimeEvent>((event, emit) {
      switch (event) {
        case DynamicSummaryOneTimeSnackEvent():
          emit(DynamicSummaryOneTimeSnack(message: event.message));
          break;
        case DynamicSummaryOneTimeOkDialogEvent():
          emit(DynamicSummaryOneTimeOkDialog(
              message: event.message, shouldShow: event.shouldShow));
          break;
        case DynamicSummaryOneTimePassAnswersEvent():
          emit(DynamicSummaryOneTimePassAnswers(model: event.model));
          break;
        case DynamicSummaryOneTimeNavigateEvent():
          emit(DynamicSummaryOneTimeNavigate(
              route: event.route, arguments: event.arguments));
          break;
      }
    });
  }
}

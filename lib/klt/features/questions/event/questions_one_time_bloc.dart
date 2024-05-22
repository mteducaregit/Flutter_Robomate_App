import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:robomate/klt/features/summary/model/summary_model.dart';

import '../../../../helpers/app_logger.dart';

part 'questions_one_time_event.dart';
part 'questions_one_time_state.dart';

class QuestionsOneTimeBloc
    extends Bloc<QuestionsOneTimeEvent, QuestionsOneTimeState> {
  QuestionsOneTimeBloc() : super(QuestionsOneTimeInitial()) {
    on<QuestionsOneTimeEvent>((event, emit) {
      switch (event) {
        case QuestionsOneTimeNavigateEvent():
          emit(QuestionsOneTimeNavigate(
              route: event.route, arguments: event.arguments));
          break;
        case QuestionsOneTimeEndDialogEvent():
          emit(QuestionsOneTimeEndDialog(
              totalSkippedCount: event.totalSkippedCount,
              shouldShow: event.shouldShow,
          ));
          break;
        case QuestionsOneTimeLoadingDialogEvent():
          emit(QuestionsOneTimeLoadingDialog(shouldShow: event.shouldShow));
          break;
        case QuestionsOneTimeSnackEvent():
          emit(QuestionsOneTimeSnack(message: event.message));
          break;
        case QuestionsOneTimePassSummaryEvent():
          AppLogger.d(tag: "xxi.4", data: event.model);
          emit(QuestionsOneTimePassSummary(model: event.model));
          break;
      }
    });
  }
}

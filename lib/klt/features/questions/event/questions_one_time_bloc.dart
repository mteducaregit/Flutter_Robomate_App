import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:robomate/klt/features/summary/model/summary_model.dart';

import 'package:mtcomman/helpers/app_logger.dart';
import 'package:mtcomman/models/question_model.dart';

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
          emit(QuestionsOneTimePassSummary(model: event.model));
          break;
        case QuestionsOneTimeFIBDialogEvent():
          emit(QuestionsOneTimeFIBDialog(shouldShow: event.shouldShow,index: event.index));
          break;
        case QuestionsOneTimeMatchColumnDialogEvent():
          emit(QuestionsOneTimeMatchColumnDialog(shouldShow: event.shouldShow,index: event.index,initAnswer: event.initAnswer));
          break;
        case QuestionsOneTimeOrderDialogEvent():
          emit(QuestionsOneTimeOrderDialog(shouldShow: event.shouldShow,index: event.index,model: event.model));
          break;
        case QuestionsOneTimeAutoSubmitEvent():
          emit(QuestionsOneTimeAutoSubmit());
          break;
        case QuestionsOneTimeAlertDialogEvent():
          emit(QuestionsOneTimeAlertDialog(title: event.title,message: event.message));
          break;

      }
    });
  }
}

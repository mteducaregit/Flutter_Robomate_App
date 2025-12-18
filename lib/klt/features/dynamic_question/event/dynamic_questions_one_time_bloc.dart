import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:robomate/klt/features/summary/model/summary_model.dart';

import 'package:mtcomman/helpers/app_logger.dart';
import 'package:mtcomman/models/question_model.dart';
import '../../questions/event/questions_one_time_bloc.dart';
import '../../summary/model/dyanmic_summary_model.dart';

part 'dynamic_questions_one_time_event.dart';
part 'dynamic_questions_one_time_state.dart';

class DynamicQuestionsOneTimeBloc
    extends Bloc<DynamicQuestionsOneTimeEvent, DynamicQuestionsOneTimeState> {
  DynamicQuestionsOneTimeBloc() : super(DynamicQuestionsOneTimeInitial()) {
    on<DynamicQuestionsOneTimeEvent>((event, emit) {
      switch (event) {
        case DynamicQuestionsOneTimeNavigateEvent():
          emit(DynamicQuestionsOneTimeNavigate(
              route: event.route, arguments: event.arguments));
          break;
        case DynamicQuestionsOneTimeEndDialogEvent():
          emit(DynamicQuestionsOneTimeEndDialog(
              totalSkippedCount: event.totalSkippedCount,
              shouldShow: event.shouldShow,
          ));
          break;
        case DynamicQuestionsOneTimeLoadingDialogEvent():
          emit(DynamicQuestionsOneTimeLoadingDialog(shouldShow: event.shouldShow));
          break;
        case DynamicQuestionsOneTimeSnackEvent():
          emit(DynamicQuestionsOneTimeSnack(message: event.message));
          break;
        case DynamicQuestionsOneTimePassSummaryEvent():
          emit(DynamicQuestionsOneTimePassSummary(model: event.model));
          break;
        case DynamicQuestionsOneTimeFIBDialogEvent():
          emit(DynamicQuestionsOneTimeFIBDialog(shouldShow: event.shouldShow,index: event.index));
          break;
        case DynamicQuestionsOneTimeMatchColumnDialogEvent():
          emit(DynamicQuestionsOneTimeMatchColumnDialog(shouldShow: event.shouldShow,index: event.index,initAnswer: event.initAnswer));
          break;
        case DynamicQuestionsOneTimeOrderDialogEvent():
          emit(DynamicQuestionsOneTimeOrderDialog(shouldShow: event.shouldShow,index: event.index,model: event.model));
          break;
        case DynamicQuestionsOneTimeSetTimerEvent():
          emit(DynamicQuestionsTimerSet(totalSecond:event.totalSecond));
          break;
        case DynamicQuestionsOneTimePassResetTimerEvent():
          emit(DynamicQuestionsOneTimeResetTime());
          break;

        case DynamicQuestionsOneTimeAlertDialogEvent():
          emit(DynamicQuestionsAlertDialog(title:event.title,  message: event.message));

        case DynamicQuestionsOneTimeAutoSubmitEvent():
          emit(DynamicQuestionsOneTimeAutoSubmit());

      }
    });
  }
}

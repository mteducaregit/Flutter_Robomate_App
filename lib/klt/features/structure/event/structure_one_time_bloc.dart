import 'package:bloc/bloc.dart';
import 'package:robomate/klt/features/upload/model/upload_model.dart';
import 'package:robomate/klt/util/rate_dialog.dart';

import '../../answers/model/answer_model.dart';
import '../../welcome/model/welcome_model.dart';

part 'structure_one_time_event.dart';
part 'structure_one_time_state.dart';

class StructureOneTimeBloc
    extends Bloc<StructureOneTimeEvent, StructureOneTimeState> {
  StructureOneTimeBloc() : super(StructureOneTimeInitial()) {
    on<StructureOneTimeEvent>((event, emit) {
      switch (event) {
        case StructureOneTimePassAnswersEvent():
          emit(StructureOneTimePassAnswers(model: event.model));
          break;
        case StructureOneTimePassUploadEvent():
          emit(StructureOneTimePassUpload(model: event.model));
          break;
        case StructureOneTimePassWelcomeEvent():
          emit(StructureOneTimePassWelcome(
              model: event.model, color: event.color));
          break;
        case StructureOneTimeNavigateEvent():
          emit(StructureOneTimeNavigate(
              route: event.route, arguments: event.arguments));
          break;
        case StructureOneTimeSnackBarEvent():
          emit(StructureOneTimeSnackBar(message: event.message));
          break;
        case StructureOneTimeDownloadDialogEvent():
          emit(StructureOneTimeDownloadDialog(shouldShow: event.shouldShow));
          break;
        case StructureOneTimeRateDialogEvent():
          emit(StructureOneTimeRateDialog(shouldShow: event.shouldShow, rate: event.rate));
          break;
      }
    });
  }
}

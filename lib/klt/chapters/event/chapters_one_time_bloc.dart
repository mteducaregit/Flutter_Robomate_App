import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:robomate/klt/answer/model/answer_upload_model.dart';
import 'package:robomate/klt/welcome/model/welcome_model.dart';

part 'chapters_one_time_event.dart';
part 'chapters_one_time_state.dart';

class ChaptersOneTimeBloc
    extends Bloc<ChaptersOneTimeEvent, ChaptersOneTimeState> {
  ChaptersOneTimeBloc() : super(ChapterOneTimeInitial()) {
    on<ChaptersOneTimeEvent>((event, emit) {
      switch (event) {
        case ChaptersOneTimeDialogEvent():
          emit(ChapterOneTimeDialog(shouldShow: event.shouldShow));
          break;
        case ChaptersOneTimeNavigateEvent():
          emit(ChapterOneTimeNavigate(
              route: event.route, arguments: event.arguments));
          break;
        case ChaptersOneTimeSnackBarEvent():
          emit(ChapterOneTimeSnackBar(message: event.message));
          break;
        case ChaptersOneTimePassWelcomeEvent():
          emit(ChapterOneTimePassWelcome(model: event.model, color: event.color));
          break;
        case ChaptersOneTimePassAnswerUploadEvent():
          emit(ChapterOneTimePassAnswer(model: event.model));
          break;
      }
    });
  }
}

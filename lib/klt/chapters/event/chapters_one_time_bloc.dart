import 'package:bloc/bloc.dart';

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
          emit(ChapterOneTimeNavigate(route: event.route, arguments: event.arguments));
          break;
        case ChaptersOneTimeSnackBarEvent():
          emit(ChapterOneTimeSnackBar(message: event.message));
          break;
      }
    });
  }
}

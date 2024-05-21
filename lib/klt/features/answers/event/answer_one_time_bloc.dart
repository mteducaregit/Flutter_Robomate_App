import 'package:bloc/bloc.dart';

part 'answer_one_time_event.dart';
part 'answer_one_time_state.dart';

class AnswerOneTimeBloc extends Bloc<AnswerOneTimeEvent, AnswerOneTimeState> {
  AnswerOneTimeBloc() : super(AnswerOneTimeInitial()) {
    on<AnswerOneTimeEvent>((event, emit) {
      switch (event) {
        case AnswerOneTimeShowAnswerEvent():
          emit(AnswerOneTimeShowAnswer());
          break;
      }
    });
  }
}

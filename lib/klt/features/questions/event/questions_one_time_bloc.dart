import 'package:flutter_bloc/flutter_bloc.dart';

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
      }
    });
  }
}

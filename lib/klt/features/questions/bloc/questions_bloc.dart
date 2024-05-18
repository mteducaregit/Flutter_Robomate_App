import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:robomate/klt/features/questions/event/questions_one_time_bloc.dart';

import '../../../../routes/routes.dart';
import '../../../../utils/session_manager.dart';
import '../model/questions_model.dart';

part 'questions_event.dart';
part 'questions_state.dart';

class KTQuestionsBloc extends Bloc<KTQuestionsEvent, KTQuestionsState> {
  KTQuestionsBloc() : super(KTQuestionsState.initial()) {
    on<KTQuestionsEvent>((event, emit) async {
      switch (event) {
        case KTQuestionsSetDataEvent():
          emit(state.passData(data: event.data));
          break;
        case KTQuestionsTabIndexEvent():
          emit(state.updateCurrentPage(index: event.index));
          break;
        case KTQuestionsClickSkipEvent():
          break;
        case KTQuestionsClickNextEvent():
          break;
        case KTQuestionsClickEndEvent():
          break;
        case KTQuestionsGetSubjectEvent():
          await _getSubject(emitter: emit);
          break;
        case KTQuestionsNavigateEvent():
          await _navigate(oneTimeBloc: event.oneTimeBloc);
          break;
      }
    });
  }

  Future<void> _navigate({required QuestionsOneTimeBloc oneTimeBloc}) async {
    oneTimeBloc.add(QuestionsOneTimeNavigateEvent(
        route: Routes.testSummaryScreen, arguments: null));
  }

  Future<void> _getSubject({required Emitter<KTQuestionsState> emitter}) async {
    final session = SessionManager.instance;
    final color = session.selectedSubject?.subjectColor ?? "";
    final name = session.selectedSubject?.subjectDisplayName ?? "";
    emitter(state.setSubject(name: name, color: color));
  }
}

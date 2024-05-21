import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:robomate/klt/features/questions/event/questions_one_time_bloc.dart';
import 'package:robomate/models/question_model.dart';

import '../../../../helpers/app_logger.dart';
import '../../../../routes/routes.dart';
import '../../../../utils/session_manager.dart';
import '../../../repository/test_module_repo.dart';
import '../model/questions_model.dart';

part 'questions_event.dart';
part 'questions_state.dart';

class KTQuestionsBloc extends Bloc<KTQuestionsEvent, KTQuestionsState> {
  final TestModuleRepository repository;

  KTQuestionsBloc({required this.repository})
      : super(KTQuestionsState.initial()) {
    on<KTQuestionsEvent>((event, emit) async {
      switch (event) {
        case KTQuestionsSetDataEvent():
          emit(state.passData(data: event.data));
          break;
        case KTQuestionsTabIndexEvent():
          emit(state.updateCurrentPage(index: event.index));
          break;
        case KTQuestionsClickSkipEvent():
          await _onSkip(emitter: emit);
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
        case KTQuestionsLoadQuestionsFromDbEvent():
          await _loadQuestionsFromDb(emitter: emit);
          break;
        case KTQuestionsSetUserSelectedAnswerEvent():
          await _selectAnswer(
              emitter: emit,
              index: event.index,
              userSelectedAnswer: event.userSelectedAnswer);
          break;
      }
    });
  }

  Future<void> _onSkip({required Emitter<KTQuestionsState> emitter}) async {
    final newPage = state.currentIndex + 1;
    emitter(state.updateCurrentPage(index: newPage));
  }

  Future<void> _loadQuestionsFromDb(
      {required Emitter<KTQuestionsState> emitter}) async {
    AppLogger.d(tag: "lee.bal.question.bloc", data: state.data.questionCode);

    List<QuestionModel> questions = await repository.loadQuestionsFromDb(
        questionCode: state.data.questionCode);

    AppLogger.d(tag: "lee.bal.question.shala", data: questions.length);
    emitter(state.setQuestions(questions: questions));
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
    add(KTQuestionsLoadQuestionsFromDbEvent());
  }

  Future<void> _selectAnswer(
      {required Emitter<KTQuestionsState> emitter,
      required int index,
      required String? userSelectedAnswer}) async {
    emitter(
        state.setAnswer(index: index, userSelectedAnswer: userSelectedAnswer));
  }
}

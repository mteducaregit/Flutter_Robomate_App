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
        case KTQuestionsClickNextEvent():
          await _onPageIncrease(emitter: emit);
          break;
        case KTQuestionsClickEndEvent():
          await _onEnd(oneTimeBloc: event.oneTimeBloc);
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
        case KTQuestionsSetSkipAnswerEvent():
          await _setHasSkipped(emitter: emit, index: event.index);
          break;
        case KTQuestionsSaveResultsEvent():
          await _saveResults(oneTimeBloc: event.oneTimeBloc);
          break;
      }
    });
  }

  Future<void> _onPageIncrease(
      {required Emitter<KTQuestionsState> emitter}) async {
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

  Future<void> _setHasSkipped({
    required Emitter<KTQuestionsState> emitter,
    required int index,
  }) async {
    QuestionModel current = state.questions[index];
    bool hasAnswered = current.userSelectedOption?.isNotEmpty ?? false;

    emitter(state.setSkip(
      index: index,
      hasSkipped: !hasAnswered,
    ));
    add(KTQuestionsClickNextEvent());
  }

  Future<void> _saveResults({required QuestionsOneTimeBloc oneTimeBloc}) async {
    oneTimeBloc.add(QuestionsOneTimeEndDialogEvent(
      shouldShow: false,
      totalSkippedCount: 0,
    ));
    oneTimeBloc.add(QuestionsOneTimeLoadingDialogEvent(shouldShow: true));

    //todo : save TestModel
    oneTimeBloc.add(QuestionsOneTimeLoadingDialogEvent(shouldShow: false));

    // if success => navigate to summary
    // if fail
    oneTimeBloc.add(
        QuestionsOneTimeSnackEvent(message: 'Saving Result got an error!'));
  }

  Future<void> _onEnd({required QuestionsOneTimeBloc oneTimeBloc}) async {
    final totalCount = state.questions
        .where((element) => element.isSkip ?? false == true)
        .toList();
    oneTimeBloc.add(QuestionsOneTimeEndDialogEvent(
        shouldShow: true, totalSkippedCount: totalCount.length));
  }
}

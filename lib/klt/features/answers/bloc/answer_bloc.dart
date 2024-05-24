import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:robomate/helpers/app_common.dart';
import 'package:robomate/klt/features/answers/event/answer_one_time_bloc.dart';
import 'package:robomate/klt/features/answers/model/answer_model.dart';
import 'package:robomate/models/test_model.dart';
import 'package:robomate/storage/app_shared_pref.dart';

import '../../../../models/question_model.dart';
import '../../../../utils/session_manager.dart';
import '../../../repository/test_module_repo.dart';

part 'answer_event.dart';
part 'answer_state.dart';

class KTAnswerBloc extends Bloc<KTAnswerEvent, KTAnswerState> {
  final TestModuleRepository repository;

  KTAnswerBloc({required this.repository})
      : super(KTAnswerState(
          data: KTAnswerModel.initial(),
          currentIndex: 0,
          subjectDisplayName: '',
          subjectColor: '',
          lastAttemptQuestions: [],
          firstAttemptQuestions: [],
          showAnswer: [],
        )) {
    on<KTAnswerEvent>((event, emit) async {
      switch (event) {
        case KTAnswerSetDataEvent():
          await _setData(emitter: emit, model: event.model);
          break;
        case KTAnswerClickPdfEvent():
          await _onClickPdf(oneTimeBloc: event.oneTimeBloc);
          break;
        case KTAnswerUpdateIndexEvent():
          await _onUpdateIndex(emitter: emit, index: event.newIndex);
          break;
        case KTAnswerGetQuestionsEvent():
          await _loadQuestionsFromDb(
              emitter: emit, questionCode: event.questionCode);
          break;
      }
    });
  }

  Future<void> _setData(
      {required Emitter<KTAnswerState> emitter,
      required KTAnswerModel model}) async {
    final session = SessionManager.instance;
    final color = session.selectedSubject?.subjectColor ?? "";
    final name = session.selectedSubject?.subjectDisplayName ?? "";

    emitter(state.setTitle(name: name, color: color));
    emitter(state.setData(data: model));

    TestModel? testModel =
        await repository.loadTestModelFromDb(testCode: state.data.testCode);

    if (testModel != null) {
      String questionCode = testModel.paperQuestionCode ?? '';
      add(KTAnswerGetQuestionsEvent(questionCode: questionCode));
    }
    emitter(state.setIndex(index: 0));
  }

  Future<void> _onClickPdf({required AnswerOneTimeBloc oneTimeBloc}) async {
    oneTimeBloc.add(AnswerOneTimeShowAnswerDialogEvent());
  }

  Future<void> _onUpdateIndex(
      {required Emitter<KTAnswerState> emitter, required int index}) async {
    emitter(state.setIndex(index: index));
  }

  Future<void> _loadQuestionsFromDb(
      {required Emitter<KTAnswerState> emitter,
      required String questionCode}) async {
    List<QuestionModel> questions =
        await repository.loadQuestionsFromDb(questionCode: questionCode);

    final pref = AppSharedPref.instance;
    String testCategory = "Objective";
    String userCode = pref.userModel?.userCode ?? '';

    List<dynamic> result = await repository.getTestSummaryDetails(
        productContentCode: state.data.productContentCode, userCode: userCode);

    double? best = double.tryParse(result[0]);
    double? first = double.tryParse(result[1]);
    double? last = double.tryParse(result[2]);
    double? total = double.tryParse(result[3]);
    String? id1 = result[4].toString();
    String? id2 = result[5].toString();

    AppLogs.debug(tag: " abc.individual.1", message: id1);
    AppLogs.debug(tag: " abc.individual.2", message: id2);

    List<QuestionModel> firstAttempts =
        await repository.getQuestionFirstAttemptList(
            firstIndividualId: id1,
            questionPaperCode: state.data.questionPaperCode,
            testTypeCode: state.data.testTypeCode);

    List<QuestionModel> lastAttempts =
        await repository.getQuestionLastAttemptList(
            lastIndividualId: id2,
            questionPaperCode: state.data.questionPaperCode,
            testTypeCode: state.data.testTypeCode);

    AppLogs.debug(tag: " abc.firstAttempt", message: firstAttempts.length);
    AppLogs.debug(tag: " abc.lastAttempt", message: lastAttempts.length);
    AppLogs.debug(tag: " abc.abc.select", message: firstAttempts[0].userSelectedOption);
    AppLogs.debug(tag: " abc.abc.skip", message: firstAttempts[0].isSkip);

    emitter(state.setQuestions(
        firstAttemptQuestions: firstAttempts,
        lastAttemptQuestions: lastAttempts,
        showAnswer: lastAttempts.isNotEmpty ? lastAttempts : firstAttempts));

    if (firstAttempts.isNotEmpty) {
      await repository.updateSolutionViewCount(
          userCode: userCode,
          productContentCode: state.data.productContentCode,
          testCategory: testCategory);
    }
  }
}

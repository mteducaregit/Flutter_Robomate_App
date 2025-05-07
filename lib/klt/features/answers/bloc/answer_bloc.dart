import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:robomate/helpers/app_common.dart';
import 'package:robomate/klt/features/answers/event/answer_one_time_bloc.dart';
import 'package:robomate/klt/features/answers/model/answer_model.dart';
import 'package:mtcomman/models/test_model.dart';
import 'package:robomate/storage/app_shared_pref.dart';

import 'package:mtcomman/models/question_model.dart';
import 'package:robomate/utils/session_manager.dart';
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
          await _onClickPdf(oneTimeBloc: event.oneTimeBloc, content: event.content);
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

    TestModel? testModel = await repository.loadTestModelFromDb(testCode: state.data.testCode);
    AppLogger.debug(tag: "linn.answers.first.setdata", message: testModel);
    if (testModel != null) {
      AppLogger.debug(tag: "linn.answers.first.notnull", message: testModel.paperQuestionCode);
      String questionCode = testModel.paperQuestionCode ?? '';
      add(KTAnswerGetQuestionsEvent(questionCode: questionCode));
    }
    emitter(state.setIndex(index: 0));
  }

  Future<void> _onClickPdf({required AnswerOneTimeBloc oneTimeBloc, required String content}) async {

    oneTimeBloc.add(AnswerOneTimeShowAnswerDialogEvent(shouldShow: true, content: content));
  }

  Future<void> _onUpdateIndex(
      {required Emitter<KTAnswerState> emitter, required int index}) async {
    emitter(state.setIndex(index: index));
  }

  Future<void> _loadQuestionsFromDb(
      {required Emitter<KTAnswerState> emitter,
      required String questionCode}) async {
    final pref = AppSharedPref.instance;
    String testCategory = "Objective";
    String userCode = pref.userModel?.userCode ?? '';

    AppLogger.debug(tag: "linn.answers.load.db", message: questionCode);
    List<dynamic> result = await repository.getTestSummaryDetails(
        productContentCode: state.data.productContentCode, userCode: userCode);
    AppLogger.debug(tag: "linn.answers.load.result", message: result);

    List<QuestionModel> firstAttempts =
        await repository.getQuestionFirstAttemptList(
            firstIndividualId: "${result[4]}",
            questionPaperCode: state.data.questionPaperCode,
            testTypeCode: state.data.testTypeCode);

    List<QuestionModel> lastAttempts =
        await repository.getQuestionLastAttemptList(
            lastIndividualId: "${result[5]}",
            questionPaperCode: state.data.questionPaperCode,
            testTypeCode: state.data.testTypeCode);

    AppLogger.debug(
        tag: "linn.answers.first.list", message: firstAttempts.length);
    AppLogger.debug(
        tag: "linn.answers.second.list", message: lastAttempts.length);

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

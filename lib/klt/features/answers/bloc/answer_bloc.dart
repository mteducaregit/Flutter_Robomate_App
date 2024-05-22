import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:robomate/klt/features/answers/event/answer_one_time_bloc.dart';
import 'package:robomate/klt/features/answers/model/answer_model.dart';
import 'package:robomate/models/test_model.dart';
import 'package:robomate/storage/app_shared_pref.dart';

import '../../../../helpers/app_logger.dart';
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
          questions: [],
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
        case KTAnswerGetResultsFromDbEvent():
          await _saveSolutionViewCount();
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
    emitter(state.setQuestions(questions: questions));
  }

  Future<void> _saveSolutionViewCount() async {
    final pref = AppSharedPref.instance;
    String testCategory = "Objective";
    String userCode = pref.userModel?.userCode ?? '';

    List<String> result = await repository.getTestSummaryDetails(
        productContentCode: state.data.productContentCode, userCode: userCode);

    // if (result.isNotEmpty) {
    //   List<String> data = result.split(',');
    //   String userCode = data[4];
    //   String productContentCode = data[5];
    //   String questionPaperCode = state.data.questionPaperCode;
    //   String testTypeCode = state.data.testTypeCode;
    //   TestModel? test = await repository.getQuestionListWithSolution(
    //       productContentCode: productContentCode,
    //       userCode: userCode,
    //       questionPaperCode: questionPaperCode,
    //       testTypeCode: testTypeCode);
    //
    //   if (test != null) {
    //     List<QuestionModel>? firstAttempts =
    //         test.questionFirstAttemptList ?? [];
    //     if (firstAttempts.isNotEmpty) {
    //       await repository.updateSolutionViewCount(
    //           userCode: userCode,
    //           productContentCode: productContentCode,
    //           testCategory: testCategory);
    //     }
    //   }
    // }

    TestModel? testModel =
        await repository.loadTestModelFromDb(testCode: state.data.testCode);
    if (testModel != null) {
      List<QuestionModel>? hasAttempt =
          testModel.questionFirstAttemptList ?? [];
      if (hasAttempt.isNotEmpty) {
        await repository.updateSolutionViewCount(
            userCode: userCode,
            productContentCode: state.data.productContentCode,
            testCategory: testCategory);
      }
    }
  }
}

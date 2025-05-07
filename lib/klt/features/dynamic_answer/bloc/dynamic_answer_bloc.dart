import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:robomate/helpers/app_common.dart';
import 'package:robomate/klt/features/answers/event/answer_one_time_bloc.dart';
import 'package:robomate/klt/features/answers/model/answer_model.dart';
import 'package:mtcomman/models/test_model.dart';
import 'package:robomate/storage/app_shared_pref.dart';

import 'package:mtcomman/models/question_model.dart';
import 'package:robomate/utils/session_manager.dart';
import '../../../repository/roboassess_test_module_repository.dart';
import '../../../repository/test_module_repo.dart';
import '../../../util/question_web.dart';
import '../../answers/bloc/answer_bloc.dart';
import '../model/dynamic_answer_model.dart';
import 'dynamic_answer_state.dart';

part 'dynamic_answer_event.dart';

class KTDynamicAnswerBloc extends Bloc<KTDynamicAnswerEvent, KTDynamicAnswerState> {
  final RoboAssessTestModuleRepository repository;

  KTDynamicAnswerBloc({required this.repository})
      : super(KTDynamicAnswerState(
          data: KTDynamicAnswerModel.initial(),
          currentIndex: 0,
          subjectDisplayName: '',
          subjectColor: '',
          showAnswer: [],
    section: [],
    sectionCurrentIndex: 0, drawerIsOpen: false
        )) {
    on<KTDynamicAnswerEvent>((event, emit) async {
      switch (event) {
        case KTDynamicAnswerSetDataEvent():
          await _setData(emitter: emit, model: event.model);
          break;
        case KTDynamicAnswerClickPdfEvent():
          await _onClickPdf(oneTimeBloc: event.oneTimeBloc,isTablet:event.isTablet, content: event.content);
          break;
        case KTDynamicAnswerUpdateIndexEvent():
          await _onUpdateIndex(emitter: emit, index: event.newIndex);
          break;
        case KTDynamicAnswerGetQuestionsEvent():
          await _loadQuestionsFromDb(
              emitter: emit);
          break;
        case KTDynamicAnswerSectionTabIndexEvent():
          _updateSectionIndex(emitter: emit,sectionIndex: event.index);
          break;
        case KTDynamicAnswerDrawerOpenEvent():
          updateDrawerOpen(isDrawerOpen: event.isOpen,emitter: emit);
      }
    });
  }
  Future<void> updateDrawerOpen({required bool isDrawerOpen , required Emitter<KTDynamicAnswerState> emitter})async{
    emitter(state.drawerOpen(isDrawerOpen: isDrawerOpen));
  }

Future<void> _updateSectionIndex({required Emitter<KTDynamicAnswerState> emitter, required int sectionIndex})async{
  List<QuestionModel>? sectionList=state.section;

  var selectedSection=sectionList[sectionIndex];
  var questionIndex=((selectedSection.questionNo??0)-1);

  emit(state.updateSectionCurrentPage(sectionIndex: sectionIndex, questionIndex: questionIndex));

}

  Future<void> _setData(
      {required Emitter<KTDynamicAnswerState> emitter,
      required KTDynamicAnswerModel model}) async {
    final session = SessionManager.instance;
    final color = session.selectedSubject?.subjectColor ?? "";
    final name = session.selectedSubject?.subjectDisplayName ?? "";

    emitter(state.setTitle(name: name, color: color));
    emitter(state.setData(data: model));

    emitter(state.setSectionIndex(index: 0));
      add(KTDynamicAnswerGetQuestionsEvent());

    emitter(state.setIndex(index: 0));
  }

  Future<void> _onClickPdf({required AnswerOneTimeBloc oneTimeBloc,required bool  isTablet ,  required String content}) async {
    String htmlContent =   QuestionWeb.instance.loadQuestionExplanation(
        content,
        isTablet
    );

    oneTimeBloc.add(AnswerOneTimeShowAnswerDialogEvent(shouldShow: true, content: htmlContent));
  }

  Future<void> _onUpdateIndex(
      {required Emitter<KTDynamicAnswerState> emitter, required int index}) async {

    emitter(state.setIndex(index: index));
  }

  Future<void> _loadQuestionsFromDb(
      {required Emitter<KTDynamicAnswerState> emitter}) async {
    final pref = AppSharedPref.instance;
    String testCategory = "Objective";
    String userCode = pref.userModel?.userCode ?? '';
    int onlineAssignmentId = state.data.onlineAssignmentId;

    List<QuestionModel> sectionList = await repository.loadQuestionSectionFromDb(onlineAssignmentId: onlineAssignmentId);

    List<dynamic> result = await repository.getTestSummaryDetails(
        productContentCode: state.data.productContentCode, userCode: userCode);

    List<QuestionModel> questionList =
        await repository.loadQuestionsFromDb(testCode: state.data.testCode, testStudentAssignmentId: state.data.testStartedPaperId??"", onlineAssignmentId: onlineAssignmentId, isOMR: false, isRandom: state.data.isRandom);


    emitter(state.setQuestions(
        section: sectionList,
        showAnswer:questionList));

    if (questionList.isNotEmpty) {
      await repository.updateSolutionViewCount(
          userCode: userCode,
          productContentCode: state.data.productContentCode,
          testCategory: testCategory);
    }
  }
}

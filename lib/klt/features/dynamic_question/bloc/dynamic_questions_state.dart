part of 'dynamic_questions_bloc.dart';

class KTDynamicQuestionsState {
  final KTDynamicQuestionsModel data;
  final int currentIndex;
  final String subjectDisplayName;
  final String subjectColor;
  final QuestionUiState uiState;
  final bool? isRefresh;
  final int onlineAssignmentId;

  KTDynamicQuestionsState({
    required this.data,
    required this.onlineAssignmentId,
    required this.currentIndex,
    required this.subjectDisplayName,
    required this.subjectColor,
    required this.uiState,
    this.isRefresh
  });

  factory KTDynamicQuestionsState.initial() => KTDynamicQuestionsState(
        data: KTDynamicQuestionsModel.initial(),
    onlineAssignmentId:0,
        currentIndex: 0,
        subjectDisplayName: '',
        subjectColor: '',
        uiState: QuestionsUiLoading(),
      );

  KTDynamicQuestionsState copyWith({
    KTDynamicQuestionsModel? data,
    int? currentPage,
     int? onlineAssignmentId,
    String? subjectDisplayName,
    String? subjectColor,
    QuestionUiState? uiState,
    bool? isRefresh
  }) =>
      KTDynamicQuestionsState(
        data: data ?? this.data,
        currentIndex: currentPage ?? currentIndex,
          onlineAssignmentId:onlineAssignmentId ?? this.onlineAssignmentId,
        subjectDisplayName: subjectDisplayName ?? this.subjectDisplayName,
        subjectColor: subjectColor ?? this.subjectColor,
        uiState: uiState ?? this.uiState,
          isRefresh:isRefresh
      );

  KTDynamicQuestionsState setSubject({required String name, required String color}) =>
      copyWith(subjectDisplayName: name, subjectColor: color);

  KTDynamicQuestionsState passData({required KTDynamicQuestionsModel data , required int? onlineAssignmentId}) =>
      copyWith(data: data, currentPage: 0, onlineAssignmentId:onlineAssignmentId);

  KTDynamicQuestionsState updateCurrentPage({required int index}) => copyWith(
        currentPage: index,
      );

  KTDynamicQuestionsState setState({required QuestionUiState state}) =>
      copyWith(
        uiState: state
      );
  KTDynamicQuestionsState setRefresh({required bool isRefresh}) =>
      copyWith(
          isRefresh: isRefresh
      );

  KTDynamicQuestionsState setAnswer(
      {required int index, required String? userSelectedAnswer}) {
    final QuestionsUiHasQuestionData state = (uiState as QuestionsUiHasQuestionData);
    List<QuestionModel> newUpdatedQuestions = state.questions;
    newUpdatedQuestions[currentIndex].userSelectedOption = userSelectedAnswer;
    newUpdatedQuestions[currentIndex].isSkip = false;
    final newState = QuestionsUiHasQuestionData(questions: newUpdatedQuestions);
    return copyWith(uiState: newState);
  }

  KTDynamicQuestionsState setSkip({required int index, required bool hasSkipped}) {
    final QuestionsUiHasQuestionData state = (uiState as QuestionsUiHasQuestionData);
    List<QuestionModel> newUpdatedQuestions = state.questions;
    newUpdatedQuestions[currentIndex].isSkip = hasSkipped;
    final newState = QuestionsUiHasQuestionData(questions: newUpdatedQuestions);
    return copyWith(uiState: newState);
  }

  KTDynamicQuestionsState setSummited() {
    final QuestionsUiHasQuestionData state = (uiState as QuestionsUiHasQuestionData);
    List<QuestionModel> newUpdatedQuestions = state.questions;
    for (var element in newUpdatedQuestions) {
      element.isSubmit = true;
    }
    final newState = QuestionsUiHasQuestionData(questions: newUpdatedQuestions);
    return copyWith(uiState: newState);
  }
}

sealed class QuestionUiState{}
final class QuestionsUiLoading extends QuestionUiState{}
final class QuestionsUiError extends QuestionUiState{}

final class QuestionsUiHasQuestionData extends QuestionUiState{
  final List<QuestionModel> questions;
  final List<QuestionModel>? section;

  QuestionsUiHasQuestionData({ this.section,required this.questions});
}

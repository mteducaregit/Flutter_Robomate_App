part of 'questions_bloc.dart';

class KTQuestionsState {
  final KTQuestionsModel data;
  final int currentIndex;
  final String subjectDisplayName;
  final String subjectColor;
  final QuestionUiState uiState;
  final bool? isRefresh;
  KTQuestionsState({
    required this.data,
    required this.currentIndex,
    required this.subjectDisplayName,
    required this.subjectColor,
    required this.uiState,
    this.isRefresh
  });

  factory KTQuestionsState.initial() => KTQuestionsState(
        data: KTQuestionsModel.initial(),
        currentIndex: 0,
        subjectDisplayName: '',
        subjectColor: '',
        uiState: QuestionsUiLoading(),
      );

  KTQuestionsState copyWith({
    KTQuestionsModel? data,
    int? currentPage,
    String? subjectDisplayName,
    String? subjectColor,
    QuestionUiState? uiState,
    bool? isRefresh
  }) =>
      KTQuestionsState(
        data: data ?? this.data,
        currentIndex: currentPage ?? currentIndex,
        subjectDisplayName: subjectDisplayName ?? this.subjectDisplayName,
        subjectColor: subjectColor ?? this.subjectColor,
        uiState: uiState ?? this.uiState,
          isRefresh:isRefresh
      );

  KTQuestionsState setSubject({required String name, required String color}) =>
      copyWith(subjectDisplayName: name, subjectColor: color);

  KTQuestionsState passData({required KTQuestionsModel data}) =>
      copyWith(data: data, currentPage: 0);

  KTQuestionsState updateCurrentPage({required int index}) => copyWith(
        currentPage: index,
      );

  KTQuestionsState setState({required QuestionUiState state}) =>
      copyWith(
        uiState: state
      );
  KTQuestionsState setRefresh({required bool isRefresh}) =>
      copyWith(
          isRefresh: isRefresh
      );

  KTQuestionsState setAnswer(
      {required int index, required String? userSelectedAnswer}) {
    final QuestionsUiHasData state = (uiState as QuestionsUiHasData);
    List<QuestionModel> newUpdatedQuestions = state.questions;
    newUpdatedQuestions[currentIndex].userSelectedOption = userSelectedAnswer;
    newUpdatedQuestions[currentIndex].isSkip = false;
    final newState = QuestionsUiHasData(questions: newUpdatedQuestions);
    return copyWith(uiState: newState);
  }

  KTQuestionsState setSkip({required int index, required bool hasSkipped}) {
    final QuestionsUiHasData state = (uiState as QuestionsUiHasData);
    List<QuestionModel> newUpdatedQuestions = state.questions;
    newUpdatedQuestions[currentIndex].isSkip = hasSkipped;
    final newState = QuestionsUiHasData(questions: newUpdatedQuestions);
    return copyWith(uiState: newState);
  }

  KTQuestionsState setSummited() {
    final QuestionsUiHasData state = (uiState as QuestionsUiHasData);
    List<QuestionModel> newUpdatedQuestions = state.questions;
    for (var element in newUpdatedQuestions) {
      element.isSubmit = true;
    }
    final newState = QuestionsUiHasData(questions: newUpdatedQuestions);
    return copyWith(uiState: newState);
  }
}

sealed class QuestionUiState{}
final class QuestionsUiLoading extends QuestionUiState{}
final class QuestionsUiError extends QuestionUiState{}
final class QuestionsUiHasData extends QuestionUiState{
  final List<QuestionModel> questions;

  QuestionsUiHasData({required this.questions});
}

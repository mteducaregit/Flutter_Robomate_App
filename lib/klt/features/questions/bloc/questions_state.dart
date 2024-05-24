part of 'questions_bloc.dart';

class KTQuestionsState {
  final KTQuestionsModel data;
  final int currentIndex;
  final String subjectDisplayName;
  final String subjectColor;
  final List<QuestionModel> questions;

  KTQuestionsState({
    required this.data,
    required this.currentIndex,
    required this.subjectDisplayName,
    required this.subjectColor,
    required this.questions,
  });

  factory KTQuestionsState.initial() => KTQuestionsState(
        data: KTQuestionsModel.initial(),
        currentIndex: 0,
        subjectDisplayName: '',
        subjectColor: '',
        questions: [],
      );

  KTQuestionsState copyWith({
    KTQuestionsModel? data,
    int? currentPage,
    String? subjectDisplayName,
    String? subjectColor,
    List<QuestionModel>? questions,
  }) =>
      KTQuestionsState(
        data: data ?? this.data,
        currentIndex: currentPage ?? currentIndex,
        subjectDisplayName: subjectDisplayName ?? this.subjectDisplayName,
        subjectColor: subjectColor ?? this.subjectColor,
        questions: questions ?? this.questions,
      );

  KTQuestionsState setSubject({required String name, required String color}) =>
      copyWith(subjectDisplayName: name, subjectColor: color);

  KTQuestionsState passData({required KTQuestionsModel data}) =>
      copyWith(data: data, currentPage: 0);

  KTQuestionsState updateCurrentPage({required int index}) => copyWith(
        currentPage: index,
      );

  KTQuestionsState setQuestions({required List<QuestionModel> questions}) =>
      copyWith(
        questions: questions,
      );

  KTQuestionsState setAnswer(
      {required int index, required String? userSelectedAnswer}) {
    List<QuestionModel> newUpdatedQuestions = questions;
    newUpdatedQuestions[currentIndex].userSelectedOption = userSelectedAnswer;
    newUpdatedQuestions[currentIndex].isSkip = false;
    return copyWith(questions: newUpdatedQuestions);
  }

  KTQuestionsState setSkip({required int index, required bool hasSkipped}) {
    List<QuestionModel> newUpdatedQuestions = questions;
    newUpdatedQuestions[currentIndex].isSkip = hasSkipped;
    return copyWith(questions: newUpdatedQuestions);
  }

  KTQuestionsState setSummited() {
    List<QuestionModel> newUpdatedQuestions = questions;
    for (var element in newUpdatedQuestions) {
      element.isSubmit = true;
    }
    return copyWith(questions: newUpdatedQuestions);
  }
}

part of 'questions_bloc.dart';

class KTQuestionsState {
  final KTQuestionsModel data;
  final int currentIndex;
  final String subjectDisplayName;
  final String subjectColor;
  final List<QuestionModel> questions;
  final bool enabledSkip, enabledNext;

  KTQuestionsState({
    required this.data,
    required this.currentIndex,
    required this.subjectDisplayName,
    required this.subjectColor,
    required this.questions,
    required this.enabledSkip,
    required this.enabledNext,
  });

  factory KTQuestionsState.initial() => KTQuestionsState(
        data: KTQuestionsModel.initial(),
        currentIndex: 0,
        subjectDisplayName: '',
        subjectColor: '',
        questions: [],
        enabledNext: false,
        enabledSkip: false,
      );

  KTQuestionsState copyWith({
    KTQuestionsModel? data,
    int? currentPage,
    String? subjectDisplayName,
    String? subjectColor,
    List<QuestionModel>? questions,
    bool? enabledSkip,
    bool? enabledNext,
  }) =>
      KTQuestionsState(
        data: data ?? this.data,
        currentIndex: currentPage ?? currentIndex,
        subjectDisplayName: subjectDisplayName ?? this.subjectDisplayName,
        subjectColor: subjectColor ?? this.subjectColor,
        questions: questions ?? this.questions,
        enabledNext: enabledNext ?? this.enabledNext,
        enabledSkip: enabledSkip ?? this.enabledSkip,
      );

  KTQuestionsState setSubject({required String name, required String color}) =>
      copyWith(subjectDisplayName: name, subjectColor: color);

  KTQuestionsState passData({required KTQuestionsModel data}) => copyWith(
        data: data,
      );

  KTQuestionsState updateCurrentPage({required int index}) => copyWith(
        currentPage: index,
      );

  KTQuestionsState setQuestions({required List<QuestionModel> questions}) =>
      copyWith(
        questions: questions,
      );

  KTQuestionsState setEnabledSkip({required bool enabled}) => copyWith(
        enabledSkip: enabled,
      );

  KTQuestionsState setEnabledNext({required bool enabled}) => copyWith(
        enabledNext: enabled,
      );

  KTQuestionsState setAnswer(
      {required int index, required String? userSelectedAnswer}) {
    AppLogger.d(tag: "nyee.setanswer", data: userSelectedAnswer);

    List<QuestionModel> newUpdatedQuestions = questions;
    newUpdatedQuestions[index].userSelectedOption = userSelectedAnswer;
    AppLogger.d(
        tag: "nyee.setanswer.done",
        data: newUpdatedQuestions[index].userSelectedOption);
    return copyWith(questions: newUpdatedQuestions);
  }
}

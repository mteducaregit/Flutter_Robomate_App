part of 'answer_bloc.dart';

class KTAnswerState {
  final KTAnswerModel data;
  final int currentIndex;
  final String subjectDisplayName;
  final String subjectColor;
  final List<QuestionModel> lastAttemptQuestions;
  final List<QuestionModel> firstAttemptQuestions;

  KTAnswerState({
    required this.data,
    required this.currentIndex,
    required this.subjectDisplayName,
    required this.subjectColor,
    required this.lastAttemptQuestions,
    required this.firstAttemptQuestions,
  });

  KTAnswerState copyWith({
    KTAnswerModel? data,
    int? currentIndex,
    String? subjectDisplayName,
    String? subjectColor,
    List<QuestionModel>? firstAttemptQuestions,
    List<QuestionModel>? lastAttemptQuestions,
  }) =>
      KTAnswerState(
        data: data ?? this.data,
        currentIndex: currentIndex ?? this.currentIndex,
        subjectDisplayName: subjectDisplayName ?? this.subjectDisplayName,
        subjectColor: subjectColor ?? this.subjectColor,
        lastAttemptQuestions: lastAttemptQuestions ?? this.lastAttemptQuestions,
        firstAttemptQuestions:
            firstAttemptQuestions ?? this.firstAttemptQuestions,
      );

  KTAnswerState setData({required KTAnswerModel data}) => copyWith(data: data);

  KTAnswerState setQuestions({
    required List<QuestionModel> firstAttemptQuestions,
    required List<QuestionModel> lastAttemptQuestions,
  }) =>
      copyWith(
          firstAttemptQuestions: firstAttemptQuestions,
          lastAttemptQuestions: lastAttemptQuestions);

  KTAnswerState setIndex({required int index}) => copyWith(currentIndex: index);

  KTAnswerState setTitle({required String name, required String color}) =>
      copyWith(subjectDisplayName: name, subjectColor: color);
}

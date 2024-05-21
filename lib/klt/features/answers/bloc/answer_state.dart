part of 'answer_bloc.dart';

class KTAnswerState {
  final KTAnswerModel data;
  final int currentIndex;
  final String subjectDisplayName;
  final String subjectColor;

  KTAnswerState({
    required this.data,
    required this.currentIndex,
    required this.subjectDisplayName,
    required this.subjectColor,
  });

  KTAnswerState copyWith({
    KTAnswerModel? data,
    int? currentIndex,
    String? subjectDisplayName,
    String? subjectColor,
  }) =>
      KTAnswerState(
          data: data ?? this.data,
          currentIndex: currentIndex ?? this.currentIndex,
          subjectDisplayName: subjectDisplayName ?? this.subjectDisplayName,
          subjectColor: subjectColor ?? this.subjectColor);

  KTAnswerState setData({required KTAnswerModel data}) => copyWith(data: data);

  KTAnswerState setIndex({required int index}) => copyWith(currentIndex: index);

  KTAnswerState setTitle({required String name, required String color}) =>
      copyWith(subjectDisplayName: name, subjectColor: color);
}

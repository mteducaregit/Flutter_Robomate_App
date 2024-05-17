part of 'questions_bloc.dart';

class KTQuestionsState {
  final KTQuestionsModel data;
  final int currentPage;
  final String subjectDisplayName;
  final String subjectColor;

  KTQuestionsState({
    required this.data,
    required this.currentPage,
    required this.subjectDisplayName,
    required this.subjectColor,
  });

  factory KTQuestionsState.initial() => KTQuestionsState(
      data: KTQuestionsModel.initial(), currentPage: 0, subjectDisplayName: '', subjectColor: '');

  KTQuestionsState copyWith({
    KTQuestionsModel? data,
    int? currentPage,
    String? subjectDisplayName,
    String? subjectColor,
  }) =>
      KTQuestionsState(
        data: data ?? this.data,
        currentPage: currentPage ?? this.currentPage,
        subjectDisplayName: subjectDisplayName ?? this.subjectDisplayName, subjectColor: subjectColor??this.subjectColor,
      );

  KTQuestionsState setSubject({required String name, required String color}) => copyWith(
    subjectDisplayName: name,
    subjectColor: color
  );

  KTQuestionsState passData({required KTQuestionsModel data}) => copyWith(
        data: data,
      );

  KTQuestionsState updateCurrentPage({required int index}) => copyWith(
        currentPage: index,
      );
}

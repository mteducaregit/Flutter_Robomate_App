part of 'answer_one_time_bloc.dart';

sealed class AnswerOneTimeState {}

final class AnswerOneTimeInitial extends AnswerOneTimeState {}

final class AnswerOneTimeShowAnswerDialog extends AnswerOneTimeState {
  final bool shouldShow;
  final String content;

  AnswerOneTimeShowAnswerDialog(
      {required this.shouldShow, required this.content});
}

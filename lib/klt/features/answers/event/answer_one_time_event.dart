part of 'answer_one_time_bloc.dart';

sealed class AnswerOneTimeEvent {}

final class AnswerOneTimeShowAnswerDialogEvent extends AnswerOneTimeEvent {
  final bool shouldShow;
  final String content;

  AnswerOneTimeShowAnswerDialogEvent(
      {required this.shouldShow, required this.content});
}

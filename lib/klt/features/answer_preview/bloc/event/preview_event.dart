part of 'preview_bloc.dart';

sealed class AnswerPreviewEvent {}

final class AnswerPreviewOkDialogEvent extends AnswerPreviewEvent {
  final String message;
  final String title;
final int index;
  AnswerPreviewOkDialogEvent({ required this.title ,required this.message  , required this.index});
}

final class AnswerPreviewItemDeletedEvent extends AnswerPreviewEvent {}

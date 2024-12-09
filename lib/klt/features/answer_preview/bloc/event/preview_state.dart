part of 'preview_bloc.dart';

sealed class AnswerPreviewState {


}

final class AnswerPreviewInitial extends AnswerPreviewState {}


final class AnswerPreviewOkDialog extends AnswerPreviewState {
  final String message;
  final String title;
final int index;
  AnswerPreviewOkDialog({ required this.title  , required this.message,  required this.index  });
}

final class AnswerPreviewItemDeleted extends AnswerPreviewState {}




part of 'answer_preview_bloc.dart';

sealed class KTAnswerPreviewEvent {}

final class KTAnswerPreviewPassDataEvent extends KTAnswerPreviewEvent {
  final SubjectiveAnswerSheetModel? data;

  KTAnswerPreviewPassDataEvent({required this.data });
}



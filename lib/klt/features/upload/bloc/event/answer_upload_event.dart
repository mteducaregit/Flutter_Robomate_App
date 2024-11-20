part of 'answer_upload_bloc.dart';

sealed class AnswerUploadEvent {}

final class AnswerUploadSnackEvent extends AnswerUploadEvent {
  final String message;

  AnswerUploadSnackEvent({required this.message});
}
final class AnswerUploadOkDialogEvent extends AnswerUploadEvent {
  final String message;
  final String title;

  AnswerUploadOkDialogEvent({ required this.title ,required this.message});
}
final class AnswerUploadPassDataEvent extends AnswerUploadEvent {
  KTAnswerUploadModel data;

  AnswerUploadPassDataEvent({required this.data});
}
final class AnswerUploadPassPreviewEvent extends AnswerUploadEvent {
  final SubjectiveAnswerSheetModel? data;

  AnswerUploadPassPreviewEvent({required this.data});
}
final class AnswerUploadNavigateEvent extends AnswerUploadEvent {
  final String route;
  final Map<String, String>? arguments;

  AnswerUploadNavigateEvent({required this.route, required this.arguments});
}
final class AnswerUploadClearMemoryDialogEvent extends AnswerUploadEvent{
  final  List<SubjectiveTestDeleteSummaryModel> answerSheetList;

  AnswerUploadClearMemoryDialogEvent({required this.answerSheetList});

}
part of 'answer_upload_bloc.dart';

sealed class AnswerUploadEvent {}

final class AnswerUploadShowPopUpEvent extends AnswerUploadEvent {}

final class AnswerUploadSnackEvent extends AnswerUploadEvent {
  final String message;
    bool? isSuccess ;
  AnswerUploadSnackEvent({required this.message , this.isSuccess}  );
}
final class AnswerUploadAlertOkDialogEvent extends AnswerUploadEvent {
  final String message;
  final String title;

  AnswerUploadAlertOkDialogEvent({ required this.title ,required this.message});
}


final class AnswerUploadLoadingEvent extends AnswerUploadEvent {
  final String message;

  AnswerUploadLoadingEvent({required this.message});
}
final class AnswerUploadDialogEvent extends AnswerUploadEvent {
  final String message;
  final String title;

  AnswerUploadDialogEvent({ required this.title ,required this.message});
}

final class AnswerUploadPassDataEvent extends AnswerUploadEvent {
  KTAnswerUploadModel data;

  AnswerUploadPassDataEvent({required this.data});
}
final class AnswerUploadPassPreviewEvent extends AnswerUploadEvent {
  final SubjectiveAnswerSheetModel? data;
final int index;
  AnswerUploadPassPreviewEvent({required this.data , required this.index});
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
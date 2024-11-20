part of 'answer_upload_bloc.dart';

sealed class AnswerUploadState {


}

final class AnswerUploadInitial extends AnswerUploadState {}

final class AnswerUploadSnack extends AnswerUploadState {
  final String message;

  AnswerUploadSnack({required this.message});
}

final class AnswerUploadOkDialog extends AnswerUploadState {
  final String message;
  final String title;

  AnswerUploadOkDialog({ required this.title  , required this.message});
}

final class AnswerUploadNavigate extends AnswerUploadState {
  final String route;
  final Map<String, String>? arguments;

  AnswerUploadNavigate({required this.route, required this.arguments});
}
final class AnswerUploadPassPreview extends AnswerUploadState {
  final SubjectiveAnswerSheetModel? data;

  AnswerUploadPassPreview({required this.data});
}
final class AnswerUploadClearMemoryDialog extends AnswerUploadState{
  final  List<SubjectiveTestDeleteSummaryModel> answerSheetList;

  AnswerUploadClearMemoryDialog({required this.answerSheetList});

}


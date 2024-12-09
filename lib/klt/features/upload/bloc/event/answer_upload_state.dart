part of 'answer_upload_bloc.dart';

sealed class AnswerUploadState {


}

final class AnswerUploadInitial extends AnswerUploadState {}
final class AnswerUploadShowPopUp extends AnswerUploadState {}

final class AnswerUploadSnack extends AnswerUploadState {
  final String message;
  final bool? isSuccess;
  AnswerUploadSnack({required this.message , required this.isSuccess}  );
}

final class AnswerUploadLoading extends AnswerUploadState {
  final String message;

  AnswerUploadLoading({required this.message});
}

final class AnswerUploadAlertOkDialog extends AnswerUploadState {
  final String message;
  final String title;

  AnswerUploadAlertOkDialog({ required this.title  , required this.message});
}

final class AnswerUploadDialog extends AnswerUploadState {
  final String message;
  final String title;

  AnswerUploadDialog({ required this.title  , required this.message});
}
final class AnswerUploadNavigate extends AnswerUploadState {
  final String route;
  final Map<String, String>? arguments;

  AnswerUploadNavigate({required this.route, required this.arguments});
}
final class AnswerUploadPassPreview extends AnswerUploadState {
  final SubjectiveAnswerSheetModel? data;
int index;
  AnswerUploadPassPreview({required this.data , required this.index});
}
final class AnswerUploadClearMemoryDialog extends AnswerUploadState{
  final  List<SubjectiveTestDeleteSummaryModel> answerSheetList;

  AnswerUploadClearMemoryDialog({required this.answerSheetList});

}


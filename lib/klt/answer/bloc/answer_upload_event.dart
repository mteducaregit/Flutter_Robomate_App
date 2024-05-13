part of 'answer_upload_bloc.dart';

sealed class KTAnswerUploadEvent {}

final class KTAnswerUploadPassDataEvent extends KTAnswerUploadEvent {
  KTAnswerUploadModel data;

  KTAnswerUploadPassDataEvent({required this.data});
}

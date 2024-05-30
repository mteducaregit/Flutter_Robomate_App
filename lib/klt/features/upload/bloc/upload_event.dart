part of 'upload_bloc.dart';

sealed class KTAnswerUploadEvent {}

final class KTAnswerUploadPassDataEvent extends KTAnswerUploadEvent {
  KTAnswerUploadModel data;

  KTAnswerUploadPassDataEvent({required this.data});
}

final class KTAnswerUploadLoadDataEvent extends KTAnswerUploadEvent {}

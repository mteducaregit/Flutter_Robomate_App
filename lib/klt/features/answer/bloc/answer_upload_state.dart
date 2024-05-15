part of 'answer_upload_bloc.dart';

class KTAnswerUploadState {
  KTAnswerUploadModel data;

  KTAnswerUploadState({required this.data});

  factory KTAnswerUploadState.initial() =>
      KTAnswerUploadState(data: KTAnswerUploadModel.initial());

  KTAnswerUploadState copyWith({
    KTAnswerUploadModel? data,
  }) =>
      KTAnswerUploadState(data: data ?? this.data);

  KTAnswerUploadState setData({required KTAnswerUploadModel data}) => copyWith(
        data: data,
      );
}

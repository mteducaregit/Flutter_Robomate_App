part of 'upload_bloc.dart';

class KTAnswerUploadState {
  KTAnswerUploadModel data;
  UploadUiState uiState;

  KTAnswerUploadState({required this.data, required this.uiState});

  factory KTAnswerUploadState.initial() => KTAnswerUploadState(
      data: KTAnswerUploadModel.initial(), uiState: UploadUiLoading());

  KTAnswerUploadState copyWith({
    KTAnswerUploadModel? data,
    UploadUiState? uiState,
  }) =>
      KTAnswerUploadState(
          data: data ?? this.data, uiState: uiState ?? this.uiState);

  KTAnswerUploadState setData({required KTAnswerUploadModel data}) => copyWith(
        data: data,
      );

  KTAnswerUploadState updateUiState({required UploadUiState uiState}) =>
      copyWith(
        uiState: uiState,
      );
}

sealed class UploadUiState {}

final class UploadUiLoading extends UploadUiState {}

final class UploadUiError extends UploadUiState {}

final class UploadUiLoaded extends UploadUiState {
  final WebViewController controller;
final double diskSpace;
  final double freeSpace;

  UploadUiLoaded({required this.controller ,required this.diskSpace,required this.freeSpace, });
}

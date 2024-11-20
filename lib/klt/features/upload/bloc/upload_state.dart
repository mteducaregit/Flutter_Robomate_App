part of 'upload_bloc.dart';

class KTAnswerUploadState {
  KTAnswerUploadModel data;
  UploadUiState uiState;
  List<SubjectiveAnswerSheetModel>? imageList;
   bool? isAlreadySubmitted;
   bool? isCompleteSubmitted;
  int? mMaxSequenceNo = 0;
  int? mMaxSequenceName = 0;
  bool? visibleCancelContainer;
  bool? visibleCameraContainer;
  bool? visibleAlreadyUploadContainer;
  String? textAlreadyUploadContainer;
  String? textSubmitContainer;

  KTAnswerUploadState({
    required this.data,
    required this.uiState ,
    required this.imageList,
    this.isAlreadySubmitted,
    this.isCompleteSubmitted,
    this.mMaxSequenceNo,
    this.mMaxSequenceName,
   this.visibleCancelContainer,
    this.visibleCameraContainer,
    this.visibleAlreadyUploadContainer,
    this.textAlreadyUploadContainer,
this.textSubmitContainer
  });

  factory KTAnswerUploadState.initial() => KTAnswerUploadState(
      data: KTAnswerUploadModel.initial(), uiState: UploadUiLoading(), imageList:[] );

  KTAnswerUploadState copyWith({
    KTAnswerUploadModel? data,
    UploadUiState? uiState,
    List<SubjectiveAnswerSheetModel>? imageList,
    bool? isAlreadySubmitted,
    bool? isCompleteSubmitted,
    int? mMaxSequenceNo ,
    int? mMaxSequenceName ,
    bool? visibleCancelContainer,
    bool? visibleCameraContainer,
    bool? visibleAlreadyUploadContainer,
    String? textAlreadyUploadContainer,
    String? textSubmitContainer
  }) =>
      KTAnswerUploadState(
          data: data ?? this.data,
        uiState: uiState ?? this.uiState ,
        imageList:imageList ?? this.imageList ,
        isAlreadySubmitted:isAlreadySubmitted ?? this.isAlreadySubmitted,
          isCompleteSubmitted:isCompleteSubmitted ?? this.isCompleteSubmitted,
          mMaxSequenceNo:mMaxSequenceNo ??  this.mMaxSequenceNo,
          mMaxSequenceName:mMaxSequenceName ??  this.mMaxSequenceName,
          visibleCancelContainer:visibleCancelContainer ??  this.visibleCancelContainer,
          visibleCameraContainer:visibleCameraContainer ??  this.visibleCameraContainer,
          visibleAlreadyUploadContainer:visibleAlreadyUploadContainer ??  this.visibleAlreadyUploadContainer,
          textAlreadyUploadContainer:textAlreadyUploadContainer ??  this.textAlreadyUploadContainer,
          textSubmitContainer:textSubmitContainer ??  this.textSubmitContainer
      );

  KTAnswerUploadState setData({required KTAnswerUploadModel data}) => copyWith(
        data: data,
      );
  KTAnswerUploadState setMaxSequenceNo({required int data}) => copyWith(
    mMaxSequenceNo: data,
  );
  KTAnswerUploadState setMaxSequenceName({required int data}) => copyWith(
    mMaxSequenceName: data,
  );
  KTAnswerUploadState setImageData({required List<SubjectiveAnswerSheetModel>? data}) =>
     this.copyWith(
    imageList: data,
  );

  KTAnswerUploadState setIsAlreadySubmitted({required bool? data}) =>
      copyWith(
        isAlreadySubmitted: data,
      );
  KTAnswerUploadState setIsCompleteSubmitted({required bool? data}) =>
      copyWith(
        isCompleteSubmitted: data,
      );
  KTAnswerUploadState updateUiState({required UploadUiState uiState}) =>
      copyWith(
        uiState: uiState,
      );


  KTAnswerUploadState setCancelContainer({required bool? data}) =>
      copyWith(
        visibleCancelContainer: data,
      );

  KTAnswerUploadState setCameraContainer({required bool? data}) =>
      copyWith(
        visibleCameraContainer: data,
      );

  KTAnswerUploadState setAlreadyUploadContainer({required bool? data}) =>
      copyWith(
        visibleAlreadyUploadContainer: data,
      );

  KTAnswerUploadState setAlreadyUploadContainerText({required String data}) =>
      copyWith(
        textAlreadyUploadContainer: data,
      );
  KTAnswerUploadState setSubmitContainerText({required String data}) =>
      copyWith(
        textSubmitContainer: data,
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

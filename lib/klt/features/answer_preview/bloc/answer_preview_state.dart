part of 'answer_preview_bloc.dart';

class KTAnswerPreviewState {
  KTAnswerUploadModel data;
  List<SubjectiveAnswerSheetModel>? imageList;
int? index ;

  KTAnswerPreviewState({
    required this.data,
    required this.imageList,
       this.index
  });

  factory KTAnswerPreviewState.initial() => KTAnswerPreviewState(
      data: KTAnswerUploadModel.initial(), imageList:[] );

  KTAnswerPreviewState copyWith({
    KTAnswerUploadModel? data,
    List<SubjectiveAnswerSheetModel>? imageList,
    int? index
  }) =>
      KTAnswerPreviewState(
          data: data ?? this.data,
        imageList:imageList ?? this.imageList ,
          index:index ?? this.index
      );

  KTAnswerPreviewState setData({required KTAnswerUploadModel data}) => copyWith(
        data: data,
      );

  KTAnswerPreviewState setImageData({required List<SubjectiveAnswerSheetModel>? data}) =>
      copyWith(
    imageList: data,
  );
  KTAnswerPreviewState setIndex({required int  index}) =>
      copyWith(
        index: index,
      );


}


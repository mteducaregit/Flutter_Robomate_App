part of 'answer_preview_bloc.dart';

class KTAnswerPreviewState {
  SubjectiveAnswerSheetModel? data;
  List<SubjectiveAnswerSheetModel>? imageList;
int currentIndex=0 ;

  KTAnswerPreviewState({
    required this.data,
    required this.imageList,
    required this.currentIndex
  });

  factory KTAnswerPreviewState.initial() => KTAnswerPreviewState(
      data: SubjectiveAnswerSheetModel.initial(), imageList:[] ,currentIndex:0 );

  KTAnswerPreviewState copyWith({
    SubjectiveAnswerSheetModel? data,
    List<SubjectiveAnswerSheetModel>? imageList,
    int? currentIndex
  }) =>
      KTAnswerPreviewState(
          data: data ?? this.data,
        imageList:imageList ?? this.imageList ,
          currentIndex:currentIndex  ?? this.currentIndex
      );

  KTAnswerPreviewState setData({required SubjectiveAnswerSheetModel? data}) => copyWith(
        data: data,
      );

  KTAnswerPreviewState setImageData({required List<SubjectiveAnswerSheetModel>? data}) =>
      copyWith(
    imageList: data,
  );
  KTAnswerPreviewState setIndex({required int  index}) =>
      copyWith(
        currentIndex: index,
      );


}


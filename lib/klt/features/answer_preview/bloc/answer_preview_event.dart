part of 'answer_preview_bloc.dart';

sealed class KTAnswerPreviewEvent {}

final class KTAnswerPreviewPassDataEvent extends KTAnswerPreviewEvent {
  final SubjectiveAnswerSheetModel? data;
final int index;
  KTAnswerPreviewPassDataEvent({required this.data , required this.index });
}

final class KTAnswerPreviewLoadDataEvent extends KTAnswerPreviewEvent {
  final SubjectiveAnswerSheetModel? data;
final int index ;

  KTAnswerPreviewLoadDataEvent({required this.data ,    required this.  index });
}

final class KTAnswerPreviewLoadUpdatedImageEvent extends KTAnswerPreviewEvent {
  final String?  destinationPath;
  final int  index;
  final String?  imagePath;

  KTAnswerPreviewLoadUpdatedImageEvent({
    required this.destinationPath ,
    required this.imagePath ,
    required this.index
  });
}
final class KTAnswerPreviewUpdateIndexEvent extends KTAnswerPreviewEvent {
  final int  index;

  KTAnswerPreviewUpdateIndexEvent({
    required this.index
  });
}
final class KTAnswerPreviewDeleteEvent extends KTAnswerPreviewEvent {
  final int  index;
  final  AnswerPreviewBloc  previewBloc ;

  KTAnswerPreviewDeleteEvent({
    required this.index ,
    required this.previewBloc

  });
}



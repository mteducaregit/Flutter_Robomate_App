part of 'upload_bloc.dart';

sealed class KTAnswerUploadEvent {}

final class KTAnswerUploadPassDataEvent extends KTAnswerUploadEvent {
  KTAnswerUploadModel data;
  AnswerUploadBloc answerUpload;

  KTAnswerUploadPassDataEvent({required this.data , required this.answerUpload});
}

final class KTAnswerUploadLoadDataEvent extends KTAnswerUploadEvent {

  AnswerUploadBloc answerUpload;
  KTAnswerUploadLoadDataEvent({ required this.answerUpload});

}
final class KTAnswerUploadLoadImageDataEvent extends KTAnswerUploadEvent {

  AnswerUploadBloc answerUpload;
  KTAnswerUploadLoadImageDataEvent({ required this.answerUpload});

}
final class KTAnswerUploadSettingTapEvent extends KTAnswerUploadEvent {
  AnswerUploadBloc answerUpload;

  KTAnswerUploadSettingTapEvent({ required this.answerUpload});
}

final class KTAnswerUploadAddImageTapEvent extends KTAnswerUploadEvent {

  AnswerUploadBloc answerUpload;
  KTAnswerUploadAddImageTapEvent({ required this.answerUpload});

}

final class KTAnswerUploadAnswerSheetTapEvent extends KTAnswerUploadEvent {

  AnswerUploadBloc answerUpload;
   int index ;

  KTAnswerUploadAnswerSheetTapEvent({ required this.answerUpload  , required this.index });

}
final class KTAnswerUploadAnswerSheetLongTapEvent extends KTAnswerUploadEvent {

  AnswerUploadBloc answerUpload;
  KTAnswerUploadAnswerSheetLongTapEvent({ required this.answerUpload});

}
final class KTAnswerUploadSubmitAnswerSheetDialogEvent extends KTAnswerUploadEvent {

  AnswerUploadBloc answerUpload;
  KTAnswerUploadSubmitAnswerSheetDialogEvent({ required this.answerUpload });

}

final class KTAnswerUploadSubmitAnswerSheetEvent extends KTAnswerUploadEvent {
  AnswerUploadBloc answerUpload;
  KTAnswerUploadSubmitAnswerSheetEvent({ required this.answerUpload });

}

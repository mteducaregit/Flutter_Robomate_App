part of 'answer_bloc.dart';

sealed class KTAnswerEvent {}

final class KTAnswerSetDataEvent extends KTAnswerEvent {
  final KTAnswerModel model;

  KTAnswerSetDataEvent({required this.model});
}

final class KTAnswerClickPdfEvent extends KTAnswerEvent {
  final AnswerOneTimeBloc oneTimeBloc;

  KTAnswerClickPdfEvent({required this.oneTimeBloc});
}

final class KTAnswerUpdateIndexEvent extends KTAnswerEvent {
  final int newIndex;

  KTAnswerUpdateIndexEvent({required this.newIndex});
}

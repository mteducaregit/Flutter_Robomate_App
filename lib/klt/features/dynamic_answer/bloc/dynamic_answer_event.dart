part of 'dynamic_answer_bloc.dart';

sealed class KTDynamicAnswerEvent {}

final class KTDynamicAnswerSetDataEvent extends KTDynamicAnswerEvent {
  final KTDynamicAnswerModel model;

  KTDynamicAnswerSetDataEvent({required this.model});
}

final class KTDynamicAnswerClickPdfEvent extends KTDynamicAnswerEvent {
  final AnswerOneTimeBloc oneTimeBloc;
  final String content;
  final bool isTablet;

  KTDynamicAnswerClickPdfEvent({required this.oneTimeBloc, required this.isTablet , required this.content});
}

final class KTDynamicAnswerGetQuestionsEvent extends KTDynamicAnswerEvent {


  KTDynamicAnswerGetQuestionsEvent();
}

final class KTDynamicAnswerUpdateIndexEvent extends KTDynamicAnswerEvent {
  final int newIndex;

  KTDynamicAnswerUpdateIndexEvent({required this.newIndex});
}

final class KTDynamicAnswerSectionTabIndexEvent extends KTDynamicAnswerEvent {
  final int index;

  KTDynamicAnswerSectionTabIndexEvent({required this.index});
}

final class KTDynamicAnswerDrawerOpenEvent extends KTDynamicAnswerEvent {
  final bool  isOpen;

  KTDynamicAnswerDrawerOpenEvent({required this.isOpen});
}
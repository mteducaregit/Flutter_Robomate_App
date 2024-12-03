part of 'dynamic_questions_one_time_bloc.dart';

sealed class DynamicQuestionsOneTimeEvent {}

final class DynamicQuestionsOneTimePassResetTimerEvent extends DynamicQuestionsOneTimeEvent {
}

final class DynamicQuestionsOneTimePassSummaryEvent extends DynamicQuestionsOneTimeEvent {
  final DynamicSummaryModel model;

  DynamicQuestionsOneTimePassSummaryEvent({required this.model});
}

final class DynamicQuestionsOneTimeNavigateEvent extends DynamicQuestionsOneTimeEvent {
  final String route;
  Map<String, String>? arguments;

  DynamicQuestionsOneTimeNavigateEvent({required this.route, required this.arguments});
}

final class DynamicQuestionsOneTimeEndDialogEvent extends DynamicQuestionsOneTimeEvent {
  final int totalSkippedCount;
  final bool shouldShow;

  DynamicQuestionsOneTimeEndDialogEvent({
    required this.shouldShow,
    required this.totalSkippedCount,
  });
}

final class DynamicQuestionsOneTimeLoadingDialogEvent extends DynamicQuestionsOneTimeEvent {
  final bool shouldShow;

  DynamicQuestionsOneTimeLoadingDialogEvent({required this.shouldShow});
}

final class DynamicQuestionsOneTimeSnackEvent extends DynamicQuestionsOneTimeEvent {
  final String message;

  DynamicQuestionsOneTimeSnackEvent({required this.message});
}
final class DynamicQuestionsOneTimeFIBDialogEvent extends DynamicQuestionsOneTimeEvent {
  final bool shouldShow;
final int index;
  DynamicQuestionsOneTimeFIBDialogEvent({
    required this.shouldShow,
     required this.index
  });
}
final class DynamicQuestionsOneTimeMatchColumnDialogEvent extends DynamicQuestionsOneTimeEvent {
  final bool shouldShow;
  final int index;
  final String initAnswer;
  DynamicQuestionsOneTimeMatchColumnDialogEvent({
    required this.shouldShow,
    required this.initAnswer,
    required this.index
  });
}
final class DynamicQuestionsOneTimeOrderDialogEvent extends DynamicQuestionsOneTimeEvent {
  final bool shouldShow;
  final int index;
  QuestionModel model ;
  DynamicQuestionsOneTimeOrderDialogEvent({
    required this.shouldShow,
    required this.index,
    required this.model
  });
}

final class DynamicQuestionsOneTimeSetTimerEvent extends DynamicQuestionsOneTimeEvent {
  final int totalSecond;
  DynamicQuestionsOneTimeSetTimerEvent({
    required this.totalSecond,
  });
}

final class DynamicQuestionsOneTimeAlertDialogEvent extends DynamicQuestionsOneTimeEvent {
  final String message;
   final String title;
  DynamicQuestionsOneTimeAlertDialogEvent({
    required this.title,
    required this.message,
  });
}

final class DynamicQuestionsOneTimeAutoSubmitEvent extends DynamicQuestionsOneTimeEvent {
}
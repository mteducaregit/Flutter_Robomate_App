part of 'questions_one_time_bloc.dart';

sealed class QuestionsOneTimeEvent {}

final class QuestionsOneTimeAutoSubmitEvent extends QuestionsOneTimeEvent {}

final class QuestionsOneTimePassSummaryEvent extends QuestionsOneTimeEvent {
  final SummaryModel model;

  QuestionsOneTimePassSummaryEvent({required this.model});
}

final class QuestionsOneTimeNavigateEvent extends QuestionsOneTimeEvent {
  final String route;
  Map<String, String>? arguments;

  QuestionsOneTimeNavigateEvent({required this.route, required this.arguments});
}

final class QuestionsOneTimeEndDialogEvent extends QuestionsOneTimeEvent {
  final int totalSkippedCount;
  final bool shouldShow;

  QuestionsOneTimeEndDialogEvent({
    required this.shouldShow,
    required this.totalSkippedCount,
  });
}

final class QuestionsOneTimeLoadingDialogEvent extends QuestionsOneTimeEvent {
  final bool shouldShow;

  QuestionsOneTimeLoadingDialogEvent({required this.shouldShow});
}

final class QuestionsOneTimeSnackEvent extends QuestionsOneTimeEvent {
  final String message;

  QuestionsOneTimeSnackEvent({required this.message});
}
final class QuestionsOneTimeFIBDialogEvent extends QuestionsOneTimeEvent {
  final bool shouldShow;
final int index;
  QuestionsOneTimeFIBDialogEvent({
    required this.shouldShow,
     required this.index
  });
}
final class QuestionsOneTimeMatchColumnDialogEvent extends QuestionsOneTimeEvent {
  final bool shouldShow;
  final int index;
  final String initAnswer;
  QuestionsOneTimeMatchColumnDialogEvent({
    required this.shouldShow,
    required this.initAnswer,
    required this.index
  });
}
final class QuestionsOneTimeOrderDialogEvent extends QuestionsOneTimeEvent {
  final bool shouldShow;
  final int index;
  QuestionModel model ;
  QuestionsOneTimeOrderDialogEvent({
    required this.shouldShow,
    required this.index,
    required this.model
  });
}
final class QuestionsOneTimeAlertDialogEvent extends QuestionsOneTimeEvent {
  final String title;
  final String message;

  QuestionsOneTimeAlertDialogEvent({
    required this.title,
    required this.message,
  });
}

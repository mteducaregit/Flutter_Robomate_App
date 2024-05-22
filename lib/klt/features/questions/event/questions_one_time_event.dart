part of 'questions_one_time_bloc.dart';

sealed class QuestionsOneTimeEvent {}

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

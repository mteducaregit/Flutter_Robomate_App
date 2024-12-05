part of 'dynamic_summary_one_time_bloc.dart';

sealed class DynamicSummaryOneTimeEvent {}

final class DynamicSummaryOneTimeSnackEvent extends DynamicSummaryOneTimeEvent {
  final String message;

  DynamicSummaryOneTimeSnackEvent({required this.message});
}

final class DynamicSummaryOneTimeOkDialogEvent extends DynamicSummaryOneTimeEvent {
  final String message;
  final bool shouldShow;

  DynamicSummaryOneTimeOkDialogEvent(
      {required this.shouldShow, required this.message});
}

final class DynamicSummaryOneTimePassAnswersEvent extends DynamicSummaryOneTimeEvent {
  final KTDynamicAnswerModel model;

  DynamicSummaryOneTimePassAnswersEvent({required this.model});
}

final class DynamicSummaryOneTimeNavigateEvent extends DynamicSummaryOneTimeEvent {
  final String route;
  final Map<String, String>? arguments;

  DynamicSummaryOneTimeNavigateEvent({required this.route, required this.arguments});
}

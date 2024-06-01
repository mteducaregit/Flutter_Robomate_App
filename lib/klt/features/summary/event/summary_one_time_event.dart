part of 'summary_one_time_bloc.dart';

sealed class SummaryOneTimeEvent {}

final class SummaryOneTimeSnackEvent extends SummaryOneTimeEvent {
  final String message;

  SummaryOneTimeSnackEvent({required this.message});
}

final class SummaryOneTimeOkDialogEvent extends SummaryOneTimeEvent {
  final String message;
  final bool shouldShow;

  SummaryOneTimeOkDialogEvent(
      {required this.shouldShow, required this.message});
}

final class SummaryOneTimePassAnswersEvent extends SummaryOneTimeEvent {
  final KTAnswerModel model;

  SummaryOneTimePassAnswersEvent({required this.model});
}

final class SummaryOneTimeNavigateEvent extends SummaryOneTimeEvent {
  final String route;
  final Map<String, String>? arguments;

  SummaryOneTimeNavigateEvent({required this.route, required this.arguments});
}

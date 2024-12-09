part of 'summary_one_time_bloc.dart';

sealed class SummaryOneTimeState {}

final class SummaryOneTimeInitial extends SummaryOneTimeState {}

final class SummaryOneTimeSnack extends SummaryOneTimeState {
  final String message;

  SummaryOneTimeSnack({required this.message});
}

final class SummaryOneTimeOkDialog extends SummaryOneTimeState {
  final String message;
  final bool shouldShow;

  SummaryOneTimeOkDialog({required this.shouldShow, required this.message});
}

final class SummaryOneTimePassAnswers extends SummaryOneTimeState {
  final KTAnswerModel model;

  SummaryOneTimePassAnswers({required this.model});
}

final class SummaryOneTimeNavigate extends SummaryOneTimeState {
  final String route;
  final Map<String, String>? arguments;

  SummaryOneTimeNavigate({required this.route, required this.arguments});
}

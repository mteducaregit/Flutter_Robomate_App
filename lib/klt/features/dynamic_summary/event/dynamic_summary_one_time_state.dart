part of 'dynamic_summary_one_time_bloc.dart';

sealed class DynamicSummaryOneTimeState {}

final class DynamicSummaryOneTimeInitial extends DynamicSummaryOneTimeState {}

final class DynamicSummaryOneTimeSnack extends DynamicSummaryOneTimeState {
  final String message;

  DynamicSummaryOneTimeSnack({required this.message});
}

final class DynamicSummaryOneTimeOkDialog extends DynamicSummaryOneTimeState {
  final String message;
  final bool shouldShow;

  DynamicSummaryOneTimeOkDialog({required this.shouldShow, required this.message});
}

final class DynamicSummaryOneTimePassAnswers extends DynamicSummaryOneTimeState {
  final KTDynamicAnswerModel model;

  DynamicSummaryOneTimePassAnswers({required this.model});
}

final class DynamicSummaryOneTimeNavigate extends DynamicSummaryOneTimeState {
  final String route;
  final Map<String, String>? arguments;

  DynamicSummaryOneTimeNavigate({required this.route, required this.arguments});
}

part of 'chapters_one_time_bloc.dart';

sealed class ChaptersOneTimeEvent {}

final class ChaptersOneTimeDialogEvent extends ChaptersOneTimeEvent {
  final bool shouldShow;

  ChaptersOneTimeDialogEvent({required this.shouldShow});
}

final class ChaptersOneTimeNavigateEvent extends ChaptersOneTimeEvent {
  final String route;
  Map<String,String>? arguments;

  ChaptersOneTimeNavigateEvent({required this.route, required this.arguments});
}

final class ChaptersOneTimeSnackBarEvent extends ChaptersOneTimeEvent {
  final String message;

  ChaptersOneTimeSnackBarEvent({required this.message});
}
final class ChaptersOneTimePassWelcomeEvent extends ChaptersOneTimeEvent {
  final WelcomeTestModel model;

  ChaptersOneTimePassWelcomeEvent({required this.model});
}

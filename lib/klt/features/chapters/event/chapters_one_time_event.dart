part of 'chapters_one_time_bloc.dart';

sealed class ChaptersOneTimeEvent {}

final class ChaptersOneTimeDialogEvent extends ChaptersOneTimeEvent {
  final bool shouldShow;

  ChaptersOneTimeDialogEvent({required this.shouldShow});
}

final class ChaptersOneTimeStructureEvent extends ChaptersOneTimeEvent {
  final String color;
  ChaptersOneTimeStructureEvent({required this.color});
}

final class ChaptersOneTimeNavigateEvent extends ChaptersOneTimeEvent {
  final String route;
  Map<String, String>? arguments;

  ChaptersOneTimeNavigateEvent({required this.route, required this.arguments});
}

final class ChaptersOneTimeSnackBarEvent extends ChaptersOneTimeEvent {
  final String message;

  ChaptersOneTimeSnackBarEvent({required this.message});
}

final class ChaptersOneTimePassWelcomeEvent extends ChaptersOneTimeEvent {
  final KTWelcomeModel model;
  final String color;

  ChaptersOneTimePassWelcomeEvent({required this.model,required this.color});
}

final class ChaptersOneTimePassAnswerUploadEvent extends ChaptersOneTimeEvent {
  final KTAnswerUploadModel model;

  ChaptersOneTimePassAnswerUploadEvent({required this.model});
}

final class ChaptersOneTimePassAnswersEvent extends ChaptersOneTimeEvent {
  final KTAnswerModel model;

  ChaptersOneTimePassAnswersEvent({required this.model});
}

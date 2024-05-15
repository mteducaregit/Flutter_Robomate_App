part of 'chapters_one_time_bloc.dart';

sealed class ChaptersOneTimeState {}

final class ChapterOneTimeInitial extends ChaptersOneTimeState {}

final class ChapterOneTimeNavigate extends ChaptersOneTimeState {
  final String route;
  Map<String, String>? arguments;

  ChapterOneTimeNavigate({required this.route, required this.arguments});
}

final class ChapterOneTimeDialog extends ChaptersOneTimeState {
  final bool shouldShow;

  ChapterOneTimeDialog({required this.shouldShow});
}

final class ChapterOneTimeSnackBar extends ChaptersOneTimeState {
  final String message;

  ChapterOneTimeSnackBar({required this.message});
}

final class ChapterOneTimePassWelcome extends ChaptersOneTimeState {
  final KTWelcomeModel model;
  final String color;

  ChapterOneTimePassWelcome({required this.model, required this.color});
}

final class ChapterOneTimePassAnswer extends ChaptersOneTimeState {
  final KTAnswerUploadModel model;

  ChapterOneTimePassAnswer({required this.model});
}

sealed class ChapterlistproOneTimeEvent {}

class ChapterlistproOneTimeShowLoaderEvent extends ChapterlistproOneTimeEvent {}

class ChapterlistproOneTimeHideLoaderEvent extends ChapterlistproOneTimeEvent {}

class ChapterlistproOneTimeNavigateEvent extends ChapterlistproOneTimeEvent {
  final String route;
  final Map<String, dynamic>? arguments;
  ChapterlistproOneTimeNavigateEvent({required this.route, this.arguments});
}

class ChapterlistproOneTimeErrorEvent extends ChapterlistproOneTimeEvent {
  final String errorMessage;
  ChapterlistproOneTimeErrorEvent({required this.errorMessage});
}

class ChapterlistproOneTimeSuccessEvent extends ChapterlistproOneTimeEvent {
  final String message;
  ChapterlistproOneTimeSuccessEvent({required this.message});
}

sealed class ChapterlistproOneTimeState {}

class ChapterlistproOneTimeInitial extends ChapterlistproOneTimeState {}

class ChapterlistproOneTimeShowLoader extends ChapterlistproOneTimeState {}

class ChapterlistproOneTimeHideLoader extends ChapterlistproOneTimeState {}

class ChapterlistproOneTimeNavigate extends ChapterlistproOneTimeState {
  final String route;
  final Map<String, dynamic>? arguments;
  ChapterlistproOneTimeNavigate({required this.route, this.arguments});
}

class ChapterlistproOneTimeShowError extends ChapterlistproOneTimeState {
  final String errorMessage;
  ChapterlistproOneTimeShowError({required this.errorMessage});
}

class ChapterlistproOneTimeShowSuccess extends ChapterlistproOneTimeState {
  final String message;
  ChapterlistproOneTimeShowSuccess({required this.message});
}

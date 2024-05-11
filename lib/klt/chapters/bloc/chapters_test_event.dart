part of 'chapters_test_bloc.dart';

@immutable
sealed class ChaptersTestEvent {}

final class ChaptersTestInitEvent extends ChaptersTestEvent {}

final class ChaptersTestDataEvent extends ChaptersTestEvent {
  final String chapterCode;
  final List<bool> availableTest;

  ChaptersTestDataEvent(
      {required this.chapterCode, required this.availableTest});
}

final class ChaptersClickFabEvent extends ChaptersTestEvent {
  final ChaptersOneTimeBloc oneTimeBloc;

  ChaptersClickFabEvent(this.oneTimeBloc);
}

final class ChaptersClickAttemptEvent extends ChaptersTestEvent {
  final ChaptersOneTimeBloc oneTimeBloc;
  final ProductContentDetailModel data;

  ChaptersClickAttemptEvent({required this.oneTimeBloc, required this.data});
}

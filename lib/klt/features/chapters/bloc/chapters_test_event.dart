part of 'chapters_test_bloc.dart';

sealed class KTChaptersEvent {}

final class KTChaptersInitEvent extends KTChaptersEvent {}

final class KTChaptersDataEvent extends KTChaptersEvent {
  final String chapterCode;
  final List<bool> availableTest;

  KTChaptersDataEvent({required this.chapterCode, required this.availableTest});
}

final class KTChaptersClickFabEvent extends KTChaptersEvent {
  final ChaptersOneTimeBloc oneTimeBloc;

  KTChaptersClickFabEvent({required this.oneTimeBloc});
}

final class KTChaptersClickAttemptEvent extends KTChaptersEvent {
  final ChaptersOneTimeBloc oneTimeBloc;
  final ProductContentDetailModel data;

  KTChaptersClickAttemptEvent({required this.oneTimeBloc, required this.data});
}

final class KTChaptersClickSolutionEvent extends KTChaptersEvent {
  final ChaptersOneTimeBloc oneTimeBloc;
  final ProductContentDetailModel data;

  KTChaptersClickSolutionEvent({required this.oneTimeBloc, required this.data});
}

final class KTChaptersClickSyncEvent extends KTChaptersEvent {
  final ChaptersOneTimeBloc oneTimeBloc;

  KTChaptersClickSyncEvent({required this.oneTimeBloc});
}

final class KTChaptersRefreshDataEvent extends KTChaptersEvent {}

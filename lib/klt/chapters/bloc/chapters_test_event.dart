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

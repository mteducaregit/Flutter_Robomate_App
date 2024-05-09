part of 'chapters_test_bloc.dart';

class ChaptersTestState {
  final String title;
  final String subTitle;
  final String color;
  final List<TestType> tabs;
  final List<ProductContentDetailModel>? modules;
  final List<ProductContentDetailModel>? lectures;
  final List<ProductContentDetailModel>? chapters;

  const ChaptersTestState({
    required this.title,
    required this.subTitle,
    required this.color,
    required this.tabs,
    required this.modules,
    required this.lectures,
    required this.chapters,
  });

  factory ChaptersTestState.initial() => const ChaptersTestState(
        title: "",
        subTitle: '',
        color: '',
        tabs: [],
        modules: null,
        lectures: null,
        chapters: null,
      );

  ChaptersTestState copyWith({
    String? title,
    String? subTitle,
    String? color,
    List<TestType>? tabs,
    List<ProductContentDetailModel>? modules,
    List<ProductContentDetailModel>? lectures,
    List<ProductContentDetailModel>? chapters,
  }) =>
      ChaptersTestState(
        title: title ?? this.title,
        subTitle: subTitle ?? this.subTitle,
        color: color ?? this.color,
        tabs: tabs ?? this.tabs,
        modules: modules ?? this.modules,
        lectures: lectures ?? this.lectures,
        chapters: chapters ?? this.chapters,
      );

  ChaptersTestState updateInitialLoadedData({
    required String title,
    required String subTitle,
    required String color,
    required List<TestType> tabs,
  }) =>
      copyWith(
        title: title,
        subTitle: subTitle,
        color: color,
        tabs: tabs,
      );

  ChaptersTestState updateModules(
          {required List<ProductContentDetailModel> modules}) =>
      copyWith(modules: modules);

  ChaptersTestState updateLectures(
          {required List<ProductContentDetailModel> lectures}) =>
      copyWith(lectures: lectures);

  ChaptersTestState updateChapters(
          {required List<ProductContentDetailModel> chapters}) =>
      copyWith(chapters: chapters);
}

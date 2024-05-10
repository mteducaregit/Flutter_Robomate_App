part of 'chapters_test_bloc.dart';

class ChaptersTestState {
  final String title;
  final String subTitle;
  final String color;
  final List<TestType> tabs;
  final List<ProductContentDetailModel>? modules;
  final List<ProductContentDetailModel>? lectures;
  final List<ProductContentDetailModel>? chapters;
  final bool hasUnlocked;
  final bool isValidCourse;
  final String limit;

  const ChaptersTestState({
    required this.title,
    required this.subTitle,
    required this.color,
    required this.tabs,
    required this.modules,
    required this.lectures,
    required this.chapters,
    required this.hasUnlocked,
    required this.isValidCourse,
    required this.limit,
  });

  factory ChaptersTestState.initial() => const ChaptersTestState(
      title: "",
      subTitle: '',
      color: '',
      tabs: [],
      modules: null,
      lectures: null,
      chapters: null,
      hasUnlocked: false,
      isValidCourse: false,
      limit: '');

  ChaptersTestState copyWith({
    String? title,
    String? subTitle,
    String? color,
    List<TestType>? tabs,
    List<ProductContentDetailModel>? modules,
    List<ProductContentDetailModel>? lectures,
    List<ProductContentDetailModel>? chapters,
    bool? hasUnlocked,
    bool? isValidCourse,
    String? limit,
  }) =>
      ChaptersTestState(
          title: title ?? this.title,
          subTitle: subTitle ?? this.subTitle,
          color: color ?? this.color,
          tabs: tabs ?? this.tabs,
          modules: modules ?? this.modules,
          lectures: lectures ?? this.lectures,
          chapters: chapters ?? this.chapters,
          hasUnlocked: hasUnlocked ?? this.hasUnlocked,
          isValidCourse: isValidCourse ?? this.isValidCourse,
          limit: limit ?? '');

  ChaptersTestState updateInitialLoadedData({
    required String title,
    required String subTitle,
    required String color,
    required List<TestType> tabs,
    required bool hasUnlocked,
    required bool isValidCourse,
    required String limit,
  }) =>
      copyWith(
        title: title,
        subTitle: subTitle,
        color: color,
        tabs: tabs,
        hasUnlocked: hasUnlocked,
        isValidCourse: isValidCourse,
        limit: limit,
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

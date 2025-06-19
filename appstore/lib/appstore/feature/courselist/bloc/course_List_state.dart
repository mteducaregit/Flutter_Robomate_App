import 'package:appstore/appstore/feature/courselist/courselistmodel.dart';

class CourseListState {
  final CourseListUiState uiState;
  final List<CourseListModel>? courseList;

  const CourseListState({
    required this.uiState,
    required this.courseList,
  });

  factory CourseListState.initial() => CourseListState(
        uiState: CourseListLoading(),
        courseList: null,
      );

  CourseListState copyWith({
    CourseListUiState? uiState,
    List<CourseListModel>? courseList,
  }) {
    return CourseListState(
      uiState: uiState ?? this.uiState,
      courseList: courseList ?? this.courseList,
    );
  }
}

sealed class CourseListUiState {}

class CourseListLoading extends CourseListUiState {}

class CourseListHasData extends CourseListUiState {}

class CourseListEmpty extends CourseListUiState {}

class CourseListError extends CourseListUiState {
  final String message;
  CourseListError(this.message);
}

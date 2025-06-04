import 'package:appstore/appstore/feature/courselist/courselistmodel.dart';

class CourseListReState {
  final CourseListReUiState uiState;
  final List<CourseListModel>? courseList;

  const CourseListReState({
    required this.uiState,
    required this.courseList,
  });

  factory CourseListReState.initial() => CourseListReState(
        uiState: CourseListReLoading(),
        courseList: null,
      );

  CourseListReState copyWith({
    CourseListReUiState? uiState,
    List<CourseListModel>? courseList,
  }) {
    return CourseListReState(
      uiState: uiState ?? this.uiState,
      courseList: courseList ?? this.courseList,
    );
  }
}

sealed class CourseListReUiState {}

class CourseListReLoading extends CourseListReUiState {}

class CourseListReHasData extends CourseListReUiState {}

class CourseListReEmpty extends CourseListReUiState {}

class CourseListReError extends CourseListReUiState {
  final String message;
  CourseListReError(this.message);
}

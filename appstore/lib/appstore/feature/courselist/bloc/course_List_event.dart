import '../event/courseList_one_time_bloc.dart';

sealed class CourseListEvent {}

final class fetchCourseList extends CourseListEvent {
  final CourseListOneTimeBloc oneTimeBloc;
  final String boardCode;
  fetchCourseList({required this.oneTimeBloc, required this.boardCode});
}

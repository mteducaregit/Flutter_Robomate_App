import '../event/courseList_one_time_bloc.dart';

sealed class CourseListReEvent {}

final class getCourseList extends CourseListReEvent {
  final CourselistOneTimeBloc oneTimeBloc;
  final String boardCode;
  getCourseList({required this.oneTimeBloc, required this.boardCode});
}

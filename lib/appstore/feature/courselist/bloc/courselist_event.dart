import 'package:equatable/equatable.dart';

abstract class CourseListEvent extends Equatable {
  @override
  List<Object> get props => [];
}

class FetchCourses extends CourseListEvent {
  final String boardCode;

  FetchCourses(
    this.boardCode,
  );

  @override
  List<Object> get props => [boardCode];
}

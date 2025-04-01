import 'package:equatable/equatable.dart';
import 'package:flutter/cupertino.dart';

abstract class CourseListEvent extends Equatable {
  @override
  List<Object> get props => [];
}

class FetchCourses extends CourseListEvent {
  final String boardCode;
BuildContext context;
  FetchCourses(
    this.boardCode,
      this.context
  );

  @override
  List<Object> get props => [boardCode];
}

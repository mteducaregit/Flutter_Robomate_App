import 'package:equatable/equatable.dart';

import '../courselistmodel.dart';

abstract class CourseListState extends Equatable {
  @override
  List<Object> get props => [];
}

class CourseListInitial extends CourseListState {}

/*
class CourseListLoading extends CourseListState {}
*/

class CourseListLoaded extends CourseListState {
  final List<CourseListModel> courses;

  CourseListLoaded({required this.courses});

  @override
  List<Object> get props => [courses];
}

/*class CourseListError extends CourseListState {
  final String message;

  CourseListError({required this.message});

  @override
  List<Object> get props => [message];
}*/

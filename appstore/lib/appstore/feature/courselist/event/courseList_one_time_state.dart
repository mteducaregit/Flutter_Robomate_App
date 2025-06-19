sealed class CourseListOneTimeState {}

class CourseListOneTimeInitial extends CourseListOneTimeState {}

class CourseListOneTimeShowLoader extends CourseListOneTimeState {}

class CourseListOneTimeHideLoader extends CourseListOneTimeState {}

class CourseListOneTimeShowError extends CourseListOneTimeState {
  final String errorMessage;
  CourseListOneTimeShowError({required this.errorMessage});
}

class CourseListOneTimeShowSuccess extends CourseListOneTimeState {
  final String message;
  CourseListOneTimeShowSuccess({required this.message});
}

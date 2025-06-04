sealed class CourselistOneTimeState {}

class CourselistOneTimeInitial extends CourselistOneTimeState {}

class CourselistOneTimeShowLoader extends CourselistOneTimeState {}

class CourselistOneTimeHideLoader extends CourselistOneTimeState {}

class CourselistOneTimeShowError extends CourselistOneTimeState {
  final String errorMessage;
  CourselistOneTimeShowError({required this.errorMessage});
}

class CourselistOneTimeShowSuccess extends CourselistOneTimeState {
  final String message;
  CourselistOneTimeShowSuccess({required this.message});
}

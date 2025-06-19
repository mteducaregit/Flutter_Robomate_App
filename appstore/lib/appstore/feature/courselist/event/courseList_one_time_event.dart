sealed class CourseListOneTimeEvent {}

class CourseListOneTimeShowLoaderEvent extends CourseListOneTimeEvent {}

class CourseListOneTimeHideLoaderEvent extends CourseListOneTimeEvent {}

class CourseListOneTimeErrorEvent extends CourseListOneTimeEvent {
  final String errorMessage;
  CourseListOneTimeErrorEvent({required this.errorMessage});
}

class CourseListOneTimeSuccessEvent extends CourseListOneTimeEvent {
  final String message;
  CourseListOneTimeSuccessEvent({required this.message});
}

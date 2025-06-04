sealed class CourselistOneTimeEvent {}

class CourselistOneTimeShowLoaderEvent extends CourselistOneTimeEvent {}

class CourselistOneTimeHideLoaderEvent extends CourselistOneTimeEvent {}

class CourselistOneTimeErrorEvent extends CourselistOneTimeEvent {
  final String errorMessage;
  CourselistOneTimeErrorEvent({required this.errorMessage});
}

class CourselistOneTimeSuccessEvent extends CourselistOneTimeEvent {
  final String message;
  CourselistOneTimeSuccessEvent({required this.message});
}

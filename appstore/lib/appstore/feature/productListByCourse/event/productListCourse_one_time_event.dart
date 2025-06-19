sealed class ProductlistcourseOneTimeEvent {}

class ProductlistcourseOneTimeShowLoaderEvent
    extends ProductlistcourseOneTimeEvent {}

class ProductlistcourseOneTimeHideLoaderEvent
    extends ProductlistcourseOneTimeEvent {}

class ProductlistcourseOneTimeErrorEvent extends ProductlistcourseOneTimeEvent {
  final String errorMessage;
  ProductlistcourseOneTimeErrorEvent({required this.errorMessage});
}

class ProductlistcourseOneTimeSuccessEvent
    extends ProductlistcourseOneTimeEvent {
  final String message;
  ProductlistcourseOneTimeSuccessEvent({required this.message});
}

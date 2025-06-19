sealed class ProductlistcourseOneTimeState {}

class ProductlistcourseOneTimeInitial extends ProductlistcourseOneTimeState {}

class ProductlistcourseOneTimeShowLoader
    extends ProductlistcourseOneTimeState {}

class ProductlistcourseOneTimeHideLoader
    extends ProductlistcourseOneTimeState {}

class ProductlistcourseOneTimeShowError extends ProductlistcourseOneTimeState {
  final String errorMessage;
  ProductlistcourseOneTimeShowError({required this.errorMessage});
}

class ProductlistcourseOneTimeShowSuccess
    extends ProductlistcourseOneTimeState {
  final String message;
  ProductlistcourseOneTimeShowSuccess({required this.message});
}

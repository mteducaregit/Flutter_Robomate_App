import '../event/productListCourse_one_time_bloc.dart';

sealed class ProductListCourseEvent {}

final class fetchProductListcr extends ProductListCourseEvent {
  final ProductlistcourseOneTimeBloc oneTimeBloc;
  final String courseCode;
  fetchProductListcr({required this.oneTimeBloc, required this.courseCode});
}

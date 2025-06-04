import '../event/productListCourse_one_time_bloc.dart';

sealed class ProductListCorEvent {}

final class fetchProductListcr extends ProductListCorEvent {
  final ProductlistcourseOneTimeBloc oneTimeBloc;
  final String courseCode;
  fetchProductListcr({required this.oneTimeBloc, required this.courseCode});
}

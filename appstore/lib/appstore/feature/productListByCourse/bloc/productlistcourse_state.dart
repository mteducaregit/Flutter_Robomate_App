import '../productlistbycourse.dart';

abstract class ProductListCourseState {}

class ProductListCourseInitial extends ProductListCourseState {}

class ProductListCourseLoading extends ProductListCourseState {}

class ProductListCourseLoaded extends ProductListCourseState {
  final List<ProductListByCourseModel> products;
  ProductListCourseLoaded(this.products);
}

class ProductListCourseError extends ProductListCourseState {
  final String message;
  ProductListCourseError(this.message);
}

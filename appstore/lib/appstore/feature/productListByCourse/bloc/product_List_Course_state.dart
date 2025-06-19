import 'package:appstore/appstore/feature/productListByCourse/productlistbycourse.dart';

class ProductListCourseState {
  final ProductListCourseUiState uiState;
  final List<ProductListByCourseModel>? productListByCourse;

  const ProductListCourseState({
    required this.uiState,
    required this.productListByCourse,
  });

  factory ProductListCourseState.initial() => ProductListCourseState(
        uiState: ProductListCorLoading(),
        productListByCourse: null,
      );

  ProductListCourseState copyWith({
    ProductListCourseUiState? uiState,
    List<ProductListByCourseModel>? productListByCourse,
  }) {
    return ProductListCourseState(
      uiState: uiState ?? this.uiState,
      productListByCourse: productListByCourse ?? this.productListByCourse,
    );
  }
}

sealed class ProductListCourseUiState {}

class ProductListCorLoading extends ProductListCourseUiState {}

class ProductListCorHasData extends ProductListCourseUiState {}

class ProductListCorEmpty extends ProductListCourseUiState {}

class ProductListCorError extends ProductListCourseUiState {
  final String message;
  ProductListCorError(this.message);
}

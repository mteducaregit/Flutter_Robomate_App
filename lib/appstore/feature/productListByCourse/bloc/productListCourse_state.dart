import 'package:appstore/appstore/feature/productListByCourse/productlistbycourse.dart';

//class ProductListCorState {}

class ProductListCorState {
  final ProductListCorUiState uiState;
  final List<ProductListByCourseModel>? productListByCourse;

  const ProductListCorState({
    required this.uiState,
    required this.productListByCourse,
  });

  factory ProductListCorState.initial() => ProductListCorState(
        uiState: ProductListCorLoading(),
        productListByCourse: null,
      );

  ProductListCorState copyWith({
    ProductListCorUiState? uiState,
    List<ProductListByCourseModel>? productListByCourse,
  }) {
    return ProductListCorState(
      uiState: uiState ?? this.uiState,
      productListByCourse: productListByCourse ?? this.productListByCourse,
    );
  }
}

sealed class ProductListCorUiState {}

class ProductListCorLoading extends ProductListCorUiState {}

class ProductListCorHasData extends ProductListCorUiState {}

class ProductListCorEmpty extends ProductListCorUiState {}

class ProductListCorError extends ProductListCorUiState {
  final String message;
  ProductListCorError(this.message);
}

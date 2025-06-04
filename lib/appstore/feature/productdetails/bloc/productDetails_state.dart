import 'package:appstore/appstore/feature/productDetails/product_model.dart';

class ProductDetState {
  final ProductDetUiState uiState;
  final List<ProductListModel>? productDet;

  const ProductDetState({
    required this.uiState,
    required this.productDet,
  });

  factory ProductDetState.initial() => ProductDetState(
        uiState: ProductDetLoading(),
        productDet: null,
      );

  ProductDetState copyWith({
    ProductDetUiState? uiState,
    List<ProductListModel>? productDet,
  }) {
    return ProductDetState(
      uiState: uiState ?? this.uiState,
      productDet: productDet ?? this.productDet,
    );
  }
}

sealed class ProductDetUiState {}

class ProductDetLoading extends ProductDetUiState {}

class ProductDetHasData extends ProductDetUiState {}

class ProductDetEmpty extends ProductDetUiState {}

class ProductDetError extends ProductDetUiState {
  final String message;
  ProductDetError(this.message);
}

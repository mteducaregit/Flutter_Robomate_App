sealed class ProductDetailsOneTimeState {}

class ProductDetailsOneTimeInitial extends ProductDetailsOneTimeState {}

class ProductDetailsOneTimeShowLoader extends ProductDetailsOneTimeState {}

class ProductDetailsOneTimeHideLoader extends ProductDetailsOneTimeState {}

class ProductDetailsOneTimeShowError extends ProductDetailsOneTimeState {
  final String errorMessage;
  ProductDetailsOneTimeShowError({required this.errorMessage});
}

class ProductDetailsOneTimeShowSuccess extends ProductDetailsOneTimeState {
  final String message;
  ProductDetailsOneTimeShowSuccess({required this.message});
}

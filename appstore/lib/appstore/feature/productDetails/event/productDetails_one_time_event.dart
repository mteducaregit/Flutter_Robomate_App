sealed class ProductDetailsOneTimeEvent {}

class ProductDetailsOneTimeShowLoaderEvent extends ProductDetailsOneTimeEvent {}

class ProductDetailsOneTimeHideLoaderEvent extends ProductDetailsOneTimeEvent {}

class ProductDetailsOneTimeErrorEvent extends ProductDetailsOneTimeEvent {
  final String errorMessage;
  ProductDetailsOneTimeErrorEvent({required this.errorMessage});
}

class ProductDetailsOneTimeSuccessEvent extends ProductDetailsOneTimeEvent {
  final String message;
  ProductDetailsOneTimeSuccessEvent({required this.message});
}

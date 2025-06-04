sealed class CartitemOneTimeEvent {}

class CartitemOneTimeShowLoaderEvent extends CartitemOneTimeEvent {}

class CartitemOneTimeHideLoaderEvent extends CartitemOneTimeEvent {}

class CartitemOneTimeNavigateEvent extends CartitemOneTimeEvent {
  final String route;
  final Map<String, dynamic>? arguments;
  CartitemOneTimeNavigateEvent({required this.route, this.arguments});
}

class CartitemOneTimeErrorEvent extends CartitemOneTimeEvent {
  final String errorMessage;
  CartitemOneTimeErrorEvent({required this.errorMessage});
}

class CartitemOneTimeSuccessEvent extends CartitemOneTimeEvent {
  final String message;
  CartitemOneTimeSuccessEvent({required this.message});
}

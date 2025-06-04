sealed class CartitemOneTimeState {}

class CartitemOneTimeInitial extends CartitemOneTimeState {}

class CartitemOneTimeShowLoader extends CartitemOneTimeState {}

class CartitemOneTimeHideLoader extends CartitemOneTimeState {}

class CartitemOneTimeNavigate extends CartitemOneTimeState {
  final String route;
  final Map<String, dynamic>? arguments;
  CartitemOneTimeNavigate({required this.route, this.arguments});
}

class CartitemOneTimeShowError extends CartitemOneTimeState {
  final String errorMessage;
  CartitemOneTimeShowError({required this.errorMessage});
}

class CartitemOneTimeShowSuccess extends CartitemOneTimeState {
  final String message;
  CartitemOneTimeShowSuccess({required this.message});
}

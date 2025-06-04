import 'package:appstore/appstore/feature/cartitem/cartitemmodel.dart';
import 'package:equatable/equatable.dart';

abstract class CartitemState extends Equatable {
  @override
  List<Object> get props => [];
}

class CartInitial extends CartitemState {}

class CartNavigateToHome extends CartitemState {
  String transactionId;
  CartNavigateToHome(this.transactionId);
}

class CartLoaded extends CartitemState {
  final List<CartItem> cartItems;

  CartLoaded(this.cartItems);

  @override
  List<Object> get props => [cartItems];
}

/*class CartError extends CartState {
  final String message;

  CartError(this.message);

  @override
  List<Object> get props => [message];
}*/

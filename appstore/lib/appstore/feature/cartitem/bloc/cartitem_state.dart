import 'package:equatable/equatable.dart';
import '../cartitemmodel.dart';

abstract class CartState extends Equatable {
  @override
  List<Object> get props => [];
}

class CartInitial extends CartState {}

class CartNavigateToHome extends CartState {
  String transactionId ;
  CartNavigateToHome(this.transactionId);
}

class CartLoaded extends CartState {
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

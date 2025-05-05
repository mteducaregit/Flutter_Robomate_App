import 'package:equatable/equatable.dart';

import '../addtocartitem.dart';

abstract class AddtoCartEvent extends Equatable {
  @override
  List<Object?> get props => [];
}

// Add Item to Cart
class AddToCart extends AddtoCartEvent {
  final AddToCartModel item;

  AddToCart(this.item);

  @override
  List<Object?> get props => [item];
}

// Remove Item from Cart
class RemoveFromCart extends AddtoCartEvent {
  final String cartId;

  RemoveFromCart(this.cartId);

  @override
  List<Object?> get props => [cartId];
}

// Clear Cart
class ClearCart extends AddtoCartEvent {}

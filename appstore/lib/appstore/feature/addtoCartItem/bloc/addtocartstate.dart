import 'package:equatable/equatable.dart';

import '../addtocartitem.dart';

abstract class AddToCartState extends Equatable {
  @override
  List<Object?> get props => [];
}

class CartInitial extends AddToCartState {}

class CartUpdated extends AddToCartState {
  final List<AddToCartModel> cartItems;

  CartUpdated(this.cartItems);

  @override
  List<Object?> get props => [cartItems];
}

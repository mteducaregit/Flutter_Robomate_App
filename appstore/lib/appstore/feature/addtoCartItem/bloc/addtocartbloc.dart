import 'package:flutter_bloc/flutter_bloc.dart';

import '../addtocartitem.dart';
import 'addtocartevent.dart';
import 'addtocartstate.dart';

class CartBloc extends Bloc<AddtoCartEvent, AddToCartState> {
  List<AddToCartModel> cartItems = [];

  CartBloc() : super(CartInitial()) {
    on<AddToCart>((event, emit) {
      cartItems.add(event.item);
      emit(CartUpdated(List.from(cartItems)));
    });

    on<RemoveFromCart>((event, emit) {
      cartItems.removeWhere((item) => item.cartId == event.cartId);
      emit(CartUpdated(List.from(cartItems)));
    });

    on<ClearCart>((event, emit) {
      cartItems.clear();
      emit(CartUpdated(List.from(cartItems)));
    });
  }
}

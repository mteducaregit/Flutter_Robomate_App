import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:robomate/appstore/repository/roboappstore_repository.dart';

import 'cartitem_event.dart';
import 'cartitem_state.dart';

class CartBloc extends Bloc<CartEvent, CartState> {
  final RoboAppstoreRepository repository;

  CartBloc(this.repository) : super(CartInitial()) {
    on<FetchCartDetails>(_onFetchCartDetails);
  }

  Future<void> _onFetchCartDetails(
      FetchCartDetails event, Emitter<CartState> emit) async {
    emit(CartLoading());
    try {
      final cartItems = await repository.getCartDetails(
        event.userCode,
        //   event.cartIds,
      );
      emit(CartLoaded(cartItems));
    } catch (e) {
      emit(CartError("Failed to fetch cart details: $e"));
    }
  }
}

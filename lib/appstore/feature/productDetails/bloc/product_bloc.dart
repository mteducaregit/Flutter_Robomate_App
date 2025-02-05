import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:robomate/appstore/feature/productDetails/product_model.dart';
import 'package:robomate/appstore/repository/roboappstore_repository.dart';
import 'package:robomate/models/product_model.dart';

import 'product_event.dart';
import 'product_state.dart';

class ProductBloc extends Bloc<ProductEvent, ProductState> {
  final RoboAppstoreRepository repository;

  ProductBloc(this.repository) : super(ProductInitial()) {
    on<FetchProduct>((event, emit) async {
      emit(ProductLoading());
      try {
        final product = await repository.fetchProducts(event.productCode);
        emit(ProductLoaded(product as ProductListModel));
      } catch (e) {
        emit(ProductError(e.toString()));
      }
    });
  }
}

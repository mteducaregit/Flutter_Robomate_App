import 'package:appstore/appstore/feature/productDetails/product_model.dart';
import 'package:appstore/appstore/repository/roboappstore_repository.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:robomate/appstore/feature/productdetails/bloc/productDetails_event.dart';
import 'package:robomate/appstore/feature/productdetails/bloc/productDetails_state.dart';
import '../../../../helpers/app_message.dart';
import '../../../repository/roboappstore_repositoryimpl.dart';
import '../event/productDetails_one_time_bloc.dart';
import '../event/productDetails_one_time_event.dart';

class ProductDetailsBloc extends Bloc<ProductDetailsEvent, ProductDetState> {
  final RoboAppstoreRepositoryImpl repository;

  ProductDetailsBloc({required this.repository})
      : super(ProductDetState.initial()) {
    on<ProductDetailsEvent>((event, emit) async {
      switch (event) {
        case fetchProducrt():
          await fetchProductDetails(
              oneTimeBloc: event.oneTimeBloc,
              productCode: event.productCode,
              emitter: emit);
          break;
      }
    });
  }
  Future<void> fetchProductDetails({
    required String productCode,
    required ProductDetailsOneTimeBloc oneTimeBloc,
    required Emitter<ProductDetState> emitter,
  }) async {
    oneTimeBloc.add(ProductDetailsOneTimeShowLoaderEvent());
    try {
      final ProductListModel? productDet =
          await repository.fetchProducts(productCode: productCode);

      if (productDet == null) {
        emitter(state.copyWith(
          uiState: ProductDetEmpty(),
          productDet: [],
        ));
      } else {
        emitter(state.copyWith(
          uiState: ProductDetHasData(),
          productDet: [productDet],
        ));
      }
      /*  final productDet =
          await repository.fetchProducts(productCode: productCode);
      if (productDet == null) {
        emit(state.copyWith(
          uiState: ProductDetEmpty(),
          productDet: [],
        ));
      } else {
        emit(state.copyWith(
          productDet: productDet != null ? [productDet] : [],
        ));
      }*/
      oneTimeBloc.add(ProductDetailsOneTimeHideLoaderEvent());
    } catch (e) {
      oneTimeBloc.add(ProductDetailsOneTimeHideLoaderEvent());
      AppMessage.errorMessage(e.toString());
      rethrow;
    }
  }
}

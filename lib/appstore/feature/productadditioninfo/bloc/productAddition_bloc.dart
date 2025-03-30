import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:robomate/appstore/feature/productadditioninfo/bloc/productAddition_event.dart';
import 'package:robomate/appstore/feature/productadditioninfo/bloc/productAddition_state.dart';
import 'package:robomate/appstore/repository/roboappstore_repository.dart';

class ProductAdditionBloc
    extends Bloc<ProductAdditionEvent, ProductAdditionState> {
  final RoboAppstoreRepository productRepository;

  ProductAdditionBloc({required this.productRepository})
      : super(ProductAdditionInitial()) {
    on<FetchProductAdditionData>(_fetchProductData);
  }

  void _fetchProductData(FetchProductAdditionData event,
      Emitter<ProductAdditionState> emit) async {
    emit(ProductAdditionLoading());
    try {
      final productData = await productRepository.fetchProductData(
          event.productCode, event.planId);
      emit(ProductAdditionLoaded(productModel: productData));
    } catch (e) {
      emit(ProductAdditionError(message: e.toString()));
    }
  }
}

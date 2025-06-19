import 'package:appstore/appstore/feature/productDetails/event/productDetails_one_time_event.dart';
import 'package:appstore/appstore/feature/productDetails/event/productDetails_one_time_state.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

class ProductDetailsOneTimeBloc
    extends Bloc<ProductDetailsOneTimeEvent, ProductDetailsOneTimeState> {
  ProductDetailsOneTimeBloc() : super(ProductDetailsOneTimeInitial()) {
    on<ProductDetailsOneTimeEvent>((event, emit) {
      switch (event) {
        case ProductDetailsOneTimeShowLoaderEvent():
          emit(ProductDetailsOneTimeShowLoader());
          break;
        case ProductDetailsOneTimeHideLoaderEvent():
          emit(ProductDetailsOneTimeHideLoader());
          break;
        case ProductDetailsOneTimeErrorEvent():
          emit(
              ProductDetailsOneTimeShowError(errorMessage: event.errorMessage));
          break;
        case ProductDetailsOneTimeSuccessEvent():
          emit(ProductDetailsOneTimeShowSuccess(message: event.message));
          break;
      }
    });
  }
}

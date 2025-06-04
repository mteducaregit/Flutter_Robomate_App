import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:robomate/appstore/feature/payment_gateway/event/payment_one_time_event.dart';
import 'package:robomate/appstore/feature/payment_gateway/event/payment_one_time_state.dart';
import 'package:robomate/appstore/feature/productdetails/event/productDetails_one_time_event.dart';
import 'package:robomate/appstore/feature/productdetails/event/productDetails_one_time_state.dart';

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

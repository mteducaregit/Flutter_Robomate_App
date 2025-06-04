import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:robomate/appstore/feature/payment_gateway/event/payment_one_time_event.dart';
import 'package:robomate/appstore/feature/payment_gateway/event/payment_one_time_state.dart';
import 'package:robomate/appstore/feature/productListByCourse/event/productListCourse_one_time_event.dart';
import 'package:robomate/appstore/feature/productListByCourse/event/productListCourse_one_time_state.dart';
import 'package:robomate/appstore/feature/productdetails/event/productDetails_one_time_event.dart';
import 'package:robomate/appstore/feature/productdetails/event/productDetails_one_time_state.dart';

class ProductlistcourseOneTimeBloc
    extends Bloc<ProductlistcourseOneTimeEvent, ProductlistcourseOneTimeState> {
  ProductlistcourseOneTimeBloc() : super(ProductlistcourseOneTimeInitial()) {
    on<ProductlistcourseOneTimeEvent>((event, emit) {
      switch (event) {
        case ProductlistcourseOneTimeShowLoaderEvent():
          emit(ProductlistcourseOneTimeShowLoader());
          break;
        case ProductlistcourseOneTimeHideLoaderEvent():
          emit(ProductlistcourseOneTimeHideLoader());
          break;
        case ProductlistcourseOneTimeErrorEvent():
          emit(ProductlistcourseOneTimeShowError(
              errorMessage: event.errorMessage));
          break;
        case ProductlistcourseOneTimeSuccessEvent():
          emit(ProductlistcourseOneTimeShowSuccess(message: event.message));
          break;
      }
    });
  }
}

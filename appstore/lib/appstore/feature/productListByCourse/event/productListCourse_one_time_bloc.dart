import 'package:appstore/appstore/feature/productListByCourse/event/productListCourse_one_time_event.dart';
import 'package:appstore/appstore/feature/productListByCourse/event/productListCourse_one_time_state.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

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

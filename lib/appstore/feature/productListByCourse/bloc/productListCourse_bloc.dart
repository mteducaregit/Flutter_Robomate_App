import 'package:appstore/appstore/feature/productListByCourse/bloc/productlistcourse_event.dart';
import 'package:appstore/appstore/feature/productListByCourse/bloc/productlistcourse_state.dart';
import 'package:appstore/appstore/repository/roboappstore_repository.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:robomate/appstore/feature/productListByCourse/bloc/productListCourse_event.dart';
import 'package:robomate/appstore/feature/productListByCourse/bloc/productListCourse_state.dart';
import 'package:robomate/appstore/feature/productdetails/bloc/productDetails_event.dart';
import 'package:robomate/appstore/feature/productdetails/bloc/productDetails_state.dart';
import '../../../../helpers/app_message.dart';
import '../../../repository/roboappstore_repositoryimpl.dart';
import '../event/productListCourse_one_time_bloc.dart';
import '../event/productListCourse_one_time_event.dart';

class ProductListCorBloc
    extends Bloc<ProductListCorEvent, ProductListCorState> {
  final RoboAppstoreRepositoryImpl repository;

  ProductListCorBloc({required this.repository})
      : super(ProductListCorState.initial()) {
    on<ProductListCorEvent>((event, emit) async {
      switch (event) {
        case fetchProductListcr():
          await fetchProductListCourse(
              oneTimeBloc: event.oneTimeBloc,
              courseCode: event.courseCode,
              emitter: emit);
          break;
      }
    });
  }
  Future<void> fetchProductListCourse({
    required String courseCode,
    required ProductlistcourseOneTimeBloc oneTimeBloc,
    required Emitter<ProductListCorState> emitter,
  }) async {
    oneTimeBloc.add(ProductlistcourseOneTimeShowLoaderEvent());
    try {
      final productListByCourse =
          await repository.fetchProductsListCourse(courseCode: courseCode);
      if (productListByCourse.isEmpty) {
        emit(state.copyWith(
          uiState: ProductListCorEmpty(),
          productListByCourse: [],
        ));
      } else {
        emit(state.copyWith(
          uiState: ProductListCorHasData(),
          productListByCourse: productListByCourse,
        ));
      }
      oneTimeBloc.add(ProductlistcourseOneTimeHideLoaderEvent());
    } catch (e) {
      oneTimeBloc.add(ProductlistcourseOneTimeHideLoaderEvent());
      AppMessage.errorMessage(e.toString());
      rethrow;
    }
  }
}

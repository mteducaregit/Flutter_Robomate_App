import 'package:appstore/appstore/feature/productListByCourse/bloc/product_List_Course_event.dart';
import 'package:appstore/appstore/feature/productListByCourse/bloc/product_List_Course_state.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../helper/app_message.dart';
import '../../../repository/roboappstore_repositoryimpl.dart';
import '../event/productListCourse_one_time_bloc.dart';
import '../event/productListCourse_one_time_event.dart';

class ProductListCourseBloc
    extends Bloc<ProductListCourseEvent, ProductListCourseState> {
  final RoboAppstoreRepositoryImpl repository;

  ProductListCourseBloc({required this.repository})
      : super(ProductListCourseState.initial()) {
    on<ProductListCourseEvent>((event, emit) async {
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
    required Emitter<ProductListCourseState> emitter,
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

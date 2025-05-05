import 'package:flutter_bloc/flutter_bloc.dart';
import '../../../repository/roboappstore_repository.dart';
import 'productlistcourse_event.dart';
import 'productlistcourse_state.dart';

class ProductListCourseBloc
    extends Bloc<ProductListCourseEvent, ProductListCourseState> {
  final RoboAppstoreRepository repository;

  ProductListCourseBloc(this.repository) : super(ProductListCourseInitial()) {
    on<FetchProducts>((event, emit) async {
      emit(ProductListCourseLoading());
      try {
        final products =
            await repository.fetchProductsListCourse(event.courseCode);
        await Future.delayed(const Duration(seconds: 5));
        emit(ProductListCourseLoaded(products));
      } catch (e) {
        emit(ProductListCourseError(e.toString()));
      }
    });
  }
}

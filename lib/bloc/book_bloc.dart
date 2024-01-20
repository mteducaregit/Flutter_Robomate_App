import 'package:robomate/helpers/app_common.dart';

import '../models/demo_video_model.dart';
import '../models/product_model.dart';
import '../repository/home_repo.dart';
import 'base_bloc.dart';

enum BookStatus {
  invalid,
  valid,
}

// State
class BookState {
  BookStatus status;
  ProductModel? selectedProduct;
  BookState({
    this.status = BookStatus.invalid,
    this.selectedProduct
  });

  BookState copyWith({
    BookStatus? status,
    ProductModel? selectedProduct
  }) {
    return BookState(
      status: status ?? this.status,
      selectedProduct: selectedProduct ?? this.selectedProduct
    );
  }

  @override
  String toString() {
    return 'BookState { status: $status }';
  }
}

class BookBloc extends BaseCubit<BookState> {
  BookBloc() : super(initialValue: BookState());
  final HomeRepository _homeRepository = HomeRepository();
  int selectedSubject = 0;

  getFreeCourseList(String userCode) async{
    try {
      return await _homeRepository.getFreeCourseList(userCode).then((response) {
        _homeRepository.getBookList()
        return true;
      });
    } catch (e) {

      rethrow;
    }
  }
}

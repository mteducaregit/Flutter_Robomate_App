import 'package:equatable/equatable.dart';

import '../../productDetails/product_model.dart';

abstract class ChapterListByProductEvent extends Equatable {
  @override
  List<Object> get props => [];
}

class FetchChapters extends ChapterListByProductEvent {
  final String productCode;

  FetchChapters(this.productCode);

  @override
  List<Object> get props => [productCode];
}
class FetchAddToCart extends ChapterListByProductEvent {
  ProductPlanDetails product ;
  FetchAddToCart(this.product);

  @override
  List<Object> get props => [product];
}

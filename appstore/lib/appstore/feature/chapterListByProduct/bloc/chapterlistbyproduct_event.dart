import 'package:equatable/equatable.dart';

import 'package:mtcomman/helpers/app_common.dart';
import '../../productDetails/product_model.dart';

abstract class ChapterListByProductEvent extends Equatable {
  @override
  List<Object> get props => [];
}

class FetchChapters extends ChapterListByProductEvent {
  final String productCode;
BuildContext context;
  FetchChapters(this.productCode , this.context);

  @override
  List<Object> get props => [productCode];
}
class FetchAddToCart extends ChapterListByProductEvent {
  ProductPlanDetails product ;
  BuildContext context;
  FetchAddToCart(this.product , this.context);

  @override
  List<Object> get props => [product];
}

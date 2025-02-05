import 'package:equatable/equatable.dart';

abstract class ProductEvent extends Equatable {
  @override
  List<Object> get props => [];
}

class FetchProduct extends ProductEvent {
  final String productCode;

  FetchProduct(this.productCode);

  @override
  List<Object> get props => [productCode];
}

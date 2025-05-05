import 'package:equatable/equatable.dart';

abstract class ProductAdditionEvent extends Equatable {
  @override
  List<Object> get props => [];
}

class FetchProductAdditionData extends ProductAdditionEvent {
  final String productCode;
  final String planId;

  FetchProductAdditionData({required this.productCode, required this.planId});

  @override
  List<Object> get props => [productCode, planId];
}

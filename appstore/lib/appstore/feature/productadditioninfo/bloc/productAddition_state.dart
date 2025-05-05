import 'package:equatable/equatable.dart';

import '../productAdditionModel.dart';

abstract class ProductAdditionState extends Equatable {
  @override
  List<Object> get props => [];
}

class ProductAdditionInitial extends ProductAdditionState {}

class ProductAdditionLoading extends ProductAdditionState {}

class ProductAdditionLoaded extends ProductAdditionState {
  final ProductAdditionModel productModel;

  ProductAdditionLoaded({required this.productModel});

  @override
  List<Object> get props => [productModel];
}

class ProductAdditionError extends ProductAdditionState {
  final String message;

  ProductAdditionError({required this.message});

  @override
  List<Object> get props => [message];
}

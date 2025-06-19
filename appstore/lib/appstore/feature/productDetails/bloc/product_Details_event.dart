import '../event/productDetails_one_time_bloc.dart';

sealed class ProductDetailsEvent {}

final class fetchProducrt extends ProductDetailsEvent {
  final ProductDetailsOneTimeBloc oneTimeBloc;
  final String productCode;
  fetchProducrt({required this.oneTimeBloc, required this.productCode});
}

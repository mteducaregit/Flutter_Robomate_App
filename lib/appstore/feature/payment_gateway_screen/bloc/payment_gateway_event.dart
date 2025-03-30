import 'package:equatable/equatable.dart';

abstract class PaymentGatewayEvent extends Equatable {
  @override
  List<Object?> get props => [];
}

class FetchGatewayStateData extends PaymentGatewayEvent {}

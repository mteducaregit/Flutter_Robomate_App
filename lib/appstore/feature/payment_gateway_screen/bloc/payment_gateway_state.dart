import 'package:equatable/equatable.dart';

import '../appStore_paymentWay_model.dart';

abstract class PaymentGatewayStateDataState extends Equatable {
  @override
  List<Object?> get props => [];
}

class PaymentGatewayStateDataInitial extends PaymentGatewayStateDataState {}

/*
class PaymentGatewayStateDataLoading extends PaymentGatewayStateDataState {}
*/

class PaymentGatewayStateDataLoaded extends PaymentGatewayStateDataState {
  final AppStorePaymentWayModel stateModel;
  PaymentGatewayStateDataLoaded(this.stateModel);
}

/*class PaymentGatewayStateDataError extends PaymentGatewayStateDataState {
  final String message;
  PaymentGatewayStateDataError(this.message);
}*/

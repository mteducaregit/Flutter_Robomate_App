import 'package:equatable/equatable.dart';
import 'package:flutter/cupertino.dart';

abstract class PaymentGatewayEvent extends Equatable {
  @override
  List<Object?> get props => [];
}

class FetchGatewayStateData extends PaymentGatewayEvent {
BuildContext context;
  FetchGatewayStateData(this.context);

}

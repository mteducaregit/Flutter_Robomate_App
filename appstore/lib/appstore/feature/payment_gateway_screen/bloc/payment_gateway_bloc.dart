import 'dart:convert';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:appstore/appstore/repository/roboappstore_repository.dart';
import 'package:mtcomman/helpers/app_common.dart';
import 'package:mtcomman/helpers/app_message.dart';
import 'package:mtcomman/storage/app_shared_pref.dart';
import '../../pinCode/bloc/state_event.dart';
import '../appStore_paymentWay_model.dart';
import 'payment_gateway_event.dart';
import 'payment_gateway_state.dart';

class PaymentGatewayBloc extends Bloc<PaymentGatewayEvent, PaymentGatewayStateDataState> {
  final RoboAppstoreRepository repository;

  PaymentGatewayBloc(this.repository) : super(PaymentGatewayStateDataInitial()) {
    on<FetchGatewayStateData>(_fetchStateData);
  }

  void _fetchStateData(
      FetchGatewayStateData event, Emitter<PaymentGatewayStateDataState> emit) async {
    showLoader(event.context);
    try {
        final data = await repository.fetchGatewayStates();
        emit(PaymentGatewayStateDataLoaded(data));
    } catch (e) {
      AppMessage.errorMessage("Failed to load data");
    }finally{
      hideLoader(event.context);
    }
  }
}

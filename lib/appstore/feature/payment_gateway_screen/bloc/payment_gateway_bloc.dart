import 'dart:convert';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:robomate/appstore/repository/roboappstore_repository.dart';
import '../../../../storage/app_shared_pref.dart';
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
    emit(PaymentGatewayStateDataLoading());
    try {
        final data = await repository.fetchGatewayStates();

        emit(PaymentGatewayStateDataLoaded(data));

    } catch (e) {
      emit(PaymentGatewayStateDataError("Failed to load data"));
    }
  }
}

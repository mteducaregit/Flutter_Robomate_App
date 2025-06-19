import 'dart:math';

import 'package:appstore/appstore/feature/payment_gateway_screen/bloc/payment_gateway_event.dart';
import 'package:appstore/appstore/feature/payment_gateway_screen/bloc/payment_gateway_state.dart';
import 'package:flutter/services.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../helper/app_message.dart';
import '../../../repository/roboappstore_repositoryimpl.dart';

import 'dart:async';
import 'dart:convert';
import 'package:http/http.dart' as http;
import 'package:nimbbl_mobile_kit_flutter_core_api_sdk/model/nimbbl_checkout_options.dart';

import '../event/payment_one_time_bloc.dart';
import '../event/payment_one_time_event.dart';

class PaymentBloc extends Bloc<PaymentEvent, PaymentGatewayState> {
  final RoboAppstoreRepositoryImpl repository;

  PaymentBloc({required this.repository})
      : super(PaymentGatewayStateDataInitial()) {
    on<PaymentEvent>((event, emit) async {
      switch (event) {
        case fetchPayment():
          await fetchGateWays(
            oneTimeBloc: event.oneTimeBloc,
          );
          break;
        case getGenToken():
          await fetchGenToken(
              accessKey: event.accessKey,
              accessSecurt: event.accessSecurt,
              oneTimeBloc: event.oneTimeBloc);
          break;
        case getOrder():
          await createOrder(
              requestBody: event.requestBody,
              token: event.token,
              oneTimeBloc: event.oneTimeBloc);
          break;
      }
    });
  }

  Future<void> fetchGateWays({
    required PaymentOneTimeBloc oneTimeBloc,
  }) async {
    oneTimeBloc.add(PaymentOneTimeShowLoaderEvent());
    try {
      repository.fetchGatewayStates();
      oneTimeBloc.add(PaymentOneTimeHideLoaderEvent());
    } catch (e) {
      oneTimeBloc.add(PaymentOneTimeHideLoaderEvent());
      AppMessage.errorMessage(e.toString());
      rethrow;
    }
  }

  Future<void> fetchGenToken({
    required String accessKey,
    required String accessSecurt,
    required PaymentOneTimeBloc oneTimeBloc,
  }) async {
    oneTimeBloc.add(PaymentOneTimeShowLoaderEvent());
    try {
      repository.fetchGenToken(
          accessKey: accessKey, accessSecurt: accessSecurt);
      oneTimeBloc.add(PaymentOneTimeHideLoaderEvent());
    } catch (e) {
      oneTimeBloc.add(PaymentOneTimeHideLoaderEvent());
      AppMessage.errorMessage(e.toString());
    }
  }

  Future<void> createOrder({
    required Map<String, dynamic> requestBody,
    required String token,
    required PaymentOneTimeBloc oneTimeBloc,
  }) async {
    oneTimeBloc.add(PaymentOneTimeShowLoaderEvent());
    try {
      repository.createOrder(requestBody: requestBody, token: token);
      oneTimeBloc.add(PaymentOneTimeHideLoaderEvent());
    } catch (e) {
      oneTimeBloc.add(PaymentOneTimeHideLoaderEvent());
      AppMessage.errorMessage(e.toString());
    }
  }
}

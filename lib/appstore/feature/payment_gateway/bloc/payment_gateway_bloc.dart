import 'dart:math';

import 'package:flutter/services.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:robomate/appstore/feature/payment_gateway/bloc/payment_gateway_event.dart';
import 'package:robomate/appstore/feature/payment_gateway/bloc/payment_gateway_state.dart';
import '../../../../helpers/app_common.dart';
import '../../../../helpers/app_message.dart';
import '../../../../routes/routes.dart';
import '../../../repository/roboappstore_repositoryimpl.dart';
import '../event/payment_one_time_bloc.dart';
import '../event/payment_one_time_event.dart';
import 'dart:async';
import 'dart:convert';
import 'package:http/http.dart' as http;
import 'package:nimbbl_mobile_kit_flutter_core_api_sdk/model/nimbbl_checkout_options.dart';

class PaymentBloc extends Bloc<PaymentEvent, PaymentState> {
  final RoboAppstoreRepositoryImpl repository;

  PaymentBloc({required this.repository}) : super(PaymentState()) {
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
    repository.fetchGenToken(accessKey: accessKey, accessSecurt: accessSecurt);
  }

  Future<void> createOrder({
    required String requestBody,
    required String token,
    required PaymentOneTimeBloc oneTimeBloc,
  }) async {
    repository.createOrder(requestBody: requestBody, token: token);
  }
}

/*
int? totalPrice = 0;
bool isLoading = false;
var accessKey = "access_key_WKO7djExXyRen3dl";
var accessSecurt = "access_secret_6EAvqXEGQnVqm7PD";

Future<void> generateToken() async {
  isLoading = true;
  final response = await http.post(
    Uri.parse("https://api.nimbbl.tech/api/v3/generate-token"),
    body:
    jsonEncode({"access_key": accessKey, "access_secret": accessSecurt}),
    headers: {"Content-Type": "application/json"},
  );

  if (response.statusCode == 200) {
    final token = jsonDecode(response.body)["token"];
    createOrder(token);
  } else {
    isLoading = false;
  }
}

bool isEmailValid(String? email) {
  final emailRegex = RegExp(
    r"^[a-zA-Z0-9.a-zA-Z0-9.!#$%&'*+/=?^_`{|}~-]+@[a-zA-Z0-9.-]+\.[a-zA-Z]{2,}$",
  );
  return emailRegex.hasMatch(email ?? "");
}

Future<void> createOrder(String token) async {
  var emailId =
  isEmailValid(emailUser) ? emailUser : "${emailUser}@gmail.com";

  Map<String, dynamic> requestBody = {
    "amount_before_tax": totalPrice?.toDouble(),
    "tax": 0.0,
    "total_amount": totalPrice?.toDouble(),
    "user": {
      "email": emailId,
      "first_name": "${user?.name}",
      "last_name": "",
      "country_code": "+91",
      "mobile_number": user?.phone
    },
    "shipping_address": {
      "address_1": user?.address,
      "street": user?.address,
      "landmark": user?.address,
      "area": user?.address,
      "city": user?.districtName,
      "state": user?.stateName,
      "pincode": user?.pincode,
      "address_type": "home"
    },
    "order_line_items": List.generate(cartList.length, (index) {
      return {
        // "sku_id": "item_${getRandomString(10)}",
        "sku_id": "item_${getRandomIntString(10)}",
        "title": cartList[index].productName,
        "description": cartList[index].productName,
        "image_url": "",
        "rate": cartList[index].price,
        "quantity": cartList[index].qty,
        "amount_before_tax": cartList[index].price,
        "tax": "0.0",
        "total_amount": cartList[index].price
      };
    }),
    "currency": "INR",
    "invoice_id": "inv_${getRandomString(10)}",
    "referrer_platform": "",
    "referrer_platform_version": ""
  };

  final response = await http.post(
    Uri.parse("https://api.nimbbl.tech/api/v3/create-order"),
    body: jsonEncode(requestBody),
    headers: {
      "Content-Type": "application/json",
      "Authorization": "Bearer $token"
    },
  );

  if (response.statusCode == 200 || response.statusCode == 201) {
    final orderToken = jsonDecode(response.body)["token"];
    // Call Nimbbl Payment SDK with orderToken
    NimbblCheckoutOptions options =
    NimbblCheckoutOptions(orderToken: orderToken);
    startNimbblPayment(options);
  } else {
    final orderToken = jsonDecode(response.body);
    print(orderToken.toString());
  }
  setState(() => isLoading = false);
}

String getRandomString(int length) {
  const String chars =
      "ABCDEFGHIJKLMNOPQRSTUVWXYZabcdefghijklmnopqrstuvwxyz0123456789";
  Random rnd = Random();
  return String.fromCharCodes(Iterable.generate(
      length, (_) => chars.codeUnitAt(rnd.nextInt(chars.length))));
}

String getRandomIntString(int length) {
  const String chars = "0123456789";
  Random rnd = Random();
  return String.fromCharCodes(Iterable.generate(
      length, (_) => chars.codeUnitAt(rnd.nextInt(chars.length))));
}

Future<void> startNimbblPayment(NimbblCheckoutOptions options) async {
  try {
    final result = await NimbblCheckoutSDK.instance.checkout(options);
    if (result != null) {
      if (result.isSuccess!) {
        await _handleSuccessfulTransaction();
        Navigator.of(context).pushNamedAndRemoveUntil(
          Routes.appStoreScreens,
          arguments: {
            "transaction_Id": result.data?["order_id"],
            "is_success": true
          },
              (r) => false,
        );
      } else {
        AppMessage.showTransactionFailerDialog(context);
      }
    } else {
      AppMessage.showTransactionFailerDialog(context);
    }
  } on PlatformException catch (e) {
    AppMessage.showTransactionFailerDialog(context);
  }
}

Future<void> _handleSuccessfulTransaction() async {
  try {
    var previousId = pref?.appStoreCardId ?? "";

    for (var item in cartList) {
      try {
        var cartID = item?.cartID ?? "";
        var updatedCartId = previousId.replaceAll(cartID, "");

        pref?.appStoreCardId =
        updatedCartId.contains(",") ? "" : updatedCartId;

        var count = pref.getUserBudgetCount(
            SessionManager.instance.selectedProduct.productCode) ??
            0;
        if (count > 0) {
          pref.setUserBudgetCount(
              count - 1, SessionManager.instance.selectedProduct.productCode);
        }

        pref?.setAppStoreCardCountForProduct(0, item.productCode);
      } catch (e) {
        print("Error processing cart item: ${e.toString()}");
      }
    }
  } catch (e) {
    print("Error handling transaction: ${e.toString()}");
  }
}*/

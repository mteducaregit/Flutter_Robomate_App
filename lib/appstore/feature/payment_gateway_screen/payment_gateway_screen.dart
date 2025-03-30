import 'dart:convert';
import 'dart:math';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:http/http.dart' as http;
import 'package:nimbbl_mobile_kit_flutter_core_api_sdk/model/nimbbl_checkout_options.dart';
import 'package:nimbbl_mobile_kit_flutter_webview_sdk/nimbbl_checkout_sdk.dart';
import 'package:robomate/appstore/feature/payment_gateway_screen/bloc/payment_gateway_bloc.dart';
import 'package:robomate/appstore/feature/payment_gateway_screen/bloc/payment_gateway_event.dart';
import 'package:robomate/helpers/app_common.dart';

import '../../../ui/base/base_page.dart';
import '../../repository/roboappstore_repository.dart';
import 'bloc/payment_gateway_state.dart';

class PaymentGatewayScreen extends BasePage {
  @override
  _PaymentGatewayScreenState createState() => _PaymentGatewayScreenState();
}

class _PaymentGatewayScreenState extends BaseState<PaymentGatewayScreen> {
  final PaymentGatewayBloc  _paymentBloc = PaymentGatewayBloc(RoboAppstoreRepository());

  String? selectedGateway;
  String? totalPrice = "10";
  bool isLoading = false;
  var accessKey = "access_key_WKO7djExXyRen3dl";
  var accessSecurt = "access_secret_6EAvqXEGQnVqm7PD";

//  static const platform = MethodChannel("nimbbl_payment");
  @override
  void initState() {
    super.initState();
    _paymentBloc.add(FetchGatewayStateData());
    NimbblCheckoutSDK.instance.init(context);
  }


  Future<void> generateToken() async {
    setState(() => isLoading = true);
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
      setState(() => isLoading = false);
    }
  }

  Future<void> createOrder(String token) async {
    Map<String, dynamic> requestBody = {
      "amount_before_tax": 10,
      "tax": 0.0,
      "total_amount": 10,
      "user": {
        "email": "john.doe@example.com",
        "first_name": "John",
        "last_name": "Doe",
        "country_code": "+91",
        "mobile_number": "6380267500"
      },
      "shipping_address": {
        "address_1": "123 Main Street",
        "street": "123 Main Street",
        "landmark": "Near City Mall",
        "area": "Koramangala",
        "city": "Bangalore",
        "state": "Karnataka",
        "pincode": "560095",
        "address_type": "home"
      },
      "order_line_items": [
       {
         // "sku_id": "item_${getRandomString(10)}",
         "sku_id": "item_${getRandomIntString(10)}",
          "title": "Wireless Earbuds",
          "description": "Bluetooth noise-canceling earbuds",
          "image_url": "https://en.wikipedia.org/wiki/Alphonso_mango#/media/File:Alphonso_mango.jpg",
         "rate": 10,
         "quantity": "1",
         "amount_before_tax": "10",
         "tax": "0.0",
         "total_amount": "10"
        }
      ],
      "currency": "INR",
      "invoice_id": "inv_${getRandomString(10)}",
      "referrer_platform": "",
      "referrer_platform_version": ""
    };

/*    {
      "amount_before_tax": totalPrice,
    "tax": 0,
    "total_amount": totalPrice,
    "user": {
    "email": "john.doe@example.com",
    "first_name": "John",
    "last_name": "Doe",
    "country_code": "+91",
    "mobile_number": "9876543210"
  },
    "currency": "INR",
    "order_line_items": {
    "items": {
    "sku_id": "item_${getRandomString(10)}",
    "title": "Wireless Headphones",
    "description": "Bluetooth Noise Cancelling Headphones",
    "quantity": 1,
    "rate": totalPrice,
    "amount_before_tax": totalPrice,
    "tax": 0,
    "total_amount": totalPrice
  }
  },
    "shipping_address": {
    "address_1": "123 Main Street",
    "street": "MG Road",
    "landmark": "Near City Mall",
    "area": "Koramangala",
    "city": "Bangalore",
    "state": "Karnataka",
    "pincode": "560095"
  },
    "invoice_id": "inv_${getRandomString(10)}",
    "referrer_platform": "",
    "referrer_platform_version": ""

*/ /*        "amount_before_tax": totalPrice,
        "tax": 0.0,
        "total_amount": totalPrice,
        "currency": "INR",
        "user": {
          "email": "test@example.com",
          "first_name": "John",
          "last_name": "Doe",
          "mobile_number": "9876543210"
        }*/ /*
  }*/
    final response = await http.post(
      Uri.parse("https://api.nimbbl.tech/api/v3/create-order"),
      body: jsonEncode(requestBody),
      headers: {
        "Content-Type": "application/json",
        "Authorization": "Bearer $token"
      },
    );

    if (response.statusCode == 200 ||  response.statusCode == 201) {
      final orderToken = jsonDecode(response.body)["token"];
      // Call Nimbbl Payment SDK with orderToken
      NimbblCheckoutOptions options =
          NimbblCheckoutOptions(orderToken: orderToken);
      startNimbblPayment(options);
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
    const String chars =
        "0123456789";
    Random rnd = Random();
    return String.fromCharCodes(Iterable.generate(
        length, (_) => chars.codeUnitAt(rnd.nextInt(chars.length))));
  }
  Future<void> startNimbblPayment(NimbblCheckoutOptions options) async {
    try {
      final result = await NimbblCheckoutSDK.instance.checkout(options);
      if (result != null) {
        if (result.isSuccess!) {
          print("Payment Successful: ${result.data?["transaction_id"]}");
          showDialog(
              context: context,
              builder: (context) => AlertDialog(
                    title: Text("Payment Success"),
                    content: Text("Order ID: ${result.data?["order_id"]}"),
                    actions: [
                      TextButton(
                          onPressed: () => Navigator.pop(context),
                          child: Text("OK"))
                    ],
                  ));
        } else {
          print("Payment Failed: ${result.data?['message']}");
          showDialog(
              context: context,
              builder: (context) => AlertDialog(
                    title: Text("Payment Failed"),
                    content: Text("Error: ${result.data?['message']}"),
                    actions: [
                      TextButton(
                          onPressed: () => Navigator.pop(context),
                          child: Text("OK"))
                    ],
                  ));
        }
      } else {
        showDialog(
          context: context,
          builder: (context) => AlertDialog(
            title: Text("Payment Failed"),
            content: Text("Error: Unknown"),
            actions: [
              TextButton(
                  onPressed: () => Navigator.pop(context), child: Text("OK"))
            ],
          ),
        );
      }
    } on PlatformException catch (e) {
      print("Payment Error: ${e.message}");
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        backgroundColor: Colors.redAccent[700],
        leading: IconButton(
          icon: const Icon(Icons.arrow_back, color: Colors.white),
          onPressed: () => Navigator.pop(context),
        ),
        title: Text(
          "Cart",
          style: TextStyle(color: Colors.white, fontSize: 16, fontWeight: FontWeight.w500),
        ),
        actions: [
          Padding(
            padding: const EdgeInsets.all(8.0),
            child: Text(
              "₹ $totalPrice",
              style: TextStyle(color: Colors.white, fontSize: 16, fontWeight: FontWeight.w500),
            ),
          )
        ],
      ),
      body: MultiBlocProvider(
        providers: [
          BlocProvider<PaymentGatewayBloc>(
            create: (context) => _paymentBloc,
          ),
        ],
        child: Padding(
          padding: const EdgeInsets.all(16.0),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text("Select Payment Method:", style: TextStyle(fontSize: 18)),
              BlocBuilder<PaymentGatewayBloc, PaymentGatewayStateDataState>(
                builder: (context, state) {
                  if (state is PaymentGatewayStateDataLoading) {
                    return const Center(child: CircularProgressIndicator());
                  } else if (state is PaymentGatewayStateDataLoaded) {
                    var onlineGatewayList = state.stateModel.onlineGatewayDetails;
                    var offlineGatewayList = state.stateModel.offlineGatewayDetails;

                    return Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        if (onlineGatewayList?.isNotEmpty == true) ...[
                          Text("Online Payment", style: PoppinsTextStyle.semiBold(color: Colors.grey).size16()

                        //  TextStyle(fontSize: 18, fontWeight: FontWeight.bold)
                  ),
                          SizedBox(height: 8),
                          RadioListTile<String>(
                            title: Text(onlineGatewayList!.first!.gatewayName ?? "" , style: PoppinsTextStyle.regular().size14(),),
                            value: onlineGatewayList!.first!.id ?? "",
                            groupValue: selectedGateway,
                            onChanged: (value) {
                              setState(() {
                                selectedGateway = value;
                              });
                            },
                          )
                      /*    Column(
                            children: onlineGatewayList!.map((gateway) {
                              return RadioListTile<String>(
                                title: Text(gateway.gatewayName ?? "" , style: PoppinsTextStyle.regular().size14(),),
                                value: gateway.id ?? "",
                                groupValue: selectedGateway,
                                onChanged: (value) {
                                  setState(() {
                                    selectedGateway = value;
                                  });
                                },
                              );
                            }).toList(),
                          ),*/
                        ],
                     /*   if (offlineGatewayList?.isNotEmpty == true) ...[
                          SizedBox(height: 16),
                          Text("Offline Payment", style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
                          SizedBox(height: 8),
                          SizedBox(
                            height: 150, // Fixed height to prevent overflow
                            child: ListView.builder(
                              itemCount: offlineGatewayList?.length,
                              itemBuilder: (context, index) {
                                return ListTile(
                                  title: Text(offlineGatewayList?[index].paymentModeName ?? ""),
                                  subtitle: Text("Min Amount: ${offlineGatewayList?[index].minAmount ?? "N/A"}"),
                                );
                              },
                            ),
                          ),
                        ],*/
                      ],
                    );
                  } else if (state is PaymentGatewayStateDataError) {
                    return Center(child: Text("Error: ${state.message}"));
                  }
                  return const SizedBox();
                },
              ),
              Spacer(),
              ElevatedButton(
                onPressed: (selectedGateway?.isNotEmpty ?? false) ? () => generateToken() : null,
                style: ElevatedButton.styleFrom(
                  backgroundColor: Colors.white,
                  foregroundColor: Colors.orange,
                  textStyle: TextStyle(fontSize: 16),
                  minimumSize: Size(double.infinity, 50),
                ),
                child: Text("Continue", style:PoppinsTextStyle.medium(color: Colors.orange).size16()
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

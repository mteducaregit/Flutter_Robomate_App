import 'dart:convert';
import 'dart:math';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:http/http.dart' as http;
import 'package:nimbbl_mobile_kit_flutter_core_api_sdk/model/nimbbl_checkout_options.dart';
import 'package:nimbbl_mobile_kit_flutter_webview_sdk/nimbbl_checkout_sdk.dart';
import 'package:robomate/helpers/app_common.dart';

import '../../../ui/base/base_page.dart';

class PaymentGatewayScreen extends BasePage {
  @override
  _PaymentGatewayScreenState createState() => _PaymentGatewayScreenState();
}

class _PaymentGatewayScreenState extends BaseState<PaymentGatewayScreen> {
  String? selectedGateway;
  String? totalPrice = "10";
  bool isLoading = false;
  var accessKey = "access_key_WKO7djExXyRen3dl";
  var accessSecurt = "access_secret_6EAvqXEGQnVqm7PD";

//  static const platform = MethodChannel("nimbbl_payment");
  @override
  void initState() {
    super.initState();
    NimbblCheckoutSDK.instance.init(context);
    //  generateToken();
/*    platform.setMethodCallHandler((call) async {
      if (call.method == "paymentResult") {
        handlePaymentResult(call.arguments);
      }
    });*/
  }

/*  void handlePaymentResult(dynamic result) {
    if (result["status"] == "success") {
      print("Payment Successful: ${result["transactionId"]}");
      // Handle success scenario
    } else {
      print("Payment Failed: ${result["error"]}");
      // Handle failure scenario
    }
  }*/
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
        title:Text("Cart",style: PoppinsTextStyle.medium(color: Colors.white).size16(),),
        actions: [
          Padding(
            padding: const EdgeInsets.all(8.0),
            child: Text("₹ ${totalPrice}",style: PoppinsTextStyle.medium(color: Colors.white).size16(),),
          )
        ],
      ),
      body: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text("Select Payment Method:", style: TextStyle(fontSize: 18)),
            RadioListTile(
              title: Text("Debit/Credit Card (Nimbbl)"),
              value: "Nimbbl",
              groupValue: selectedGateway,
              onChanged: (value) =>
                  setState(() => selectedGateway = value as String),
            ),
            Spacer(),
            ElevatedButton(
              onPressed: isLoading ? null : generateToken,
              child: isLoading
                  ? CircularProgressIndicator()
                  : Text("Proceed to Pay"),
            )
          ],
        ),
      ),
    );
  }
}

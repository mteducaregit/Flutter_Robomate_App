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
import 'package:robomate/utils/session_manager.dart';

import '../../../helpers/app_message.dart';
import '../../../routes/routes.dart';
import '../../../ui/base/base_page.dart';
import '../../repository/roboappstore_repository.dart';
import '../appStore_user_model.dart';
import '../cartitem/cartitemmodel.dart';
import 'bloc/payment_gateway_state.dart';

class PaymentGatewayScreen extends BasePage {
  @override
  _PaymentGatewayScreenState createState() => _PaymentGatewayScreenState();
}

class _PaymentGatewayScreenState extends BaseState<PaymentGatewayScreen> {
  final PaymentGatewayBloc  _paymentBloc = PaymentGatewayBloc(RoboAppstoreRepository());

  String? selectedGateway;
  double? totalPrice = 0.0;
  bool isLoading = false;
  var accessKey = "access_key_WKO7djExXyRen3dl";
  var accessSecurt = "access_secret_6EAvqXEGQnVqm7PD";

  AppStoreUserModel? user;
   String? emailUser;
   String? name;
  List<CartItem > cartList=[];
//  static const platform = MethodChannel("nimbbl_payment");
  @override
  void initState() {
    super.initState();
    try {
      Future.delayed(const Duration(milliseconds: 100)).then((value) {
        final arg = context.arguments as Map?;
        name=arg?["name"];
        cartList=arg?["cart_list"];
        user=arg?["user"];
      });
      emailUser=pref.userEmail;

      } catch (e) {}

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
      "amount_before_tax": totalPrice,
      "tax": 0.0,
      "total_amount": totalPrice,
      "user": {
        "email": emailUser,
        "first_name": name,
        "last_name": "",
        "country_code": "+91",
        "mobile_number": user?.phone
      },
      "shipping_address": {
        "address_1": user?.address,
        "street":user?.address,
        "landmark": user?.address,
        "area": user?.address,
        "city": user?.districtName,
        "state": user?.stateName,
        "pincode": user?.pincode,
        "address_type": "home"
      },
      "order_line_items":List.generate(cartList.length, (index) {
       return        {
         // "sku_id": "item_${getRandomString(10)}",
         "sku_id": "item_${getRandomIntString(10)}",
         "title": cartList[index].productName,
         "description": cartList[index].productName,
         "image_url": "",
         "rate": 10,
         "quantity": cartList[index].qty,
         "amount_before_tax":cartList[index].price,
         "tax": "0.0",
         "total_amount": cartList[index].price
       };
      })
      ,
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
          Navigator.of(context).pushNamedAndRemoveUntil(
            Routes.appStoreScreens,
            arguments: {
              "transaction_Id":result.data?["order_id"],
              "is_success" :true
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

import 'dart:io';
import 'package:flutter/services.dart';
import 'package:mtcomman/utils/session_manager.dart';
import 'package:mtcomman/utils/utils.dart';
import 'package:mtcomman/helpers/app_common.dart';

class AppStoreScreen extends BasePage {
  const AppStoreScreen({super.key});

  @override
  State<AppStoreScreen> createState() => _AppStoreState();
}

class _AppStoreState extends BaseState<AppStoreScreen> {
 // WebViewController webViewController = WebViewController();
   String viewType = 'native-view';
   static const  MethodChannel _channel = MethodChannel('example.robomate/channel');
 //  static const  EventChannel _backButtonDataEventChannel = EventChannel('onBackClick');

   double sensorVal = 0;

   @override
   void initState() {
     super.initState();
     SystemChrome.setSystemUIOverlayStyle(
         const SystemUiOverlayStyle(statusBarColor: Colors.red));
     _setUpMethodChannel();
   }


   void _setUpMethodChannel() {
     _channel.setMethodCallHandler((MethodCall call) async {
 switch(call.method)
 {
   case  "onBackClick" : {
     bool backClick = call.arguments as bool;
     if (backClick) {
       Navigator.pop(context);  // For example, pop the current screen
     }
      }
    break;

   case  "onPageLoadComplete":{

   }
   break;

   case  "addToCart":{
     try {
       Map<String, dynamic> addToCartData = Map<String, dynamic>.from(call.arguments);
       int price = addToCartData['price'];
       String categoryName = addToCartData['categoryName'];
       String productId = addToCartData['productId'];
       String? courseName = addToCartData['courseName'];
       String? contentId = addToCartData['contentId'];
       List<String>? items = List<String>.from(addToCartData['items']);
       String currency = addToCartData['currency'];

       Map<String, dynamic> appsFlyerParams = {
         'af_price': price,
         'af_customer_user_id': SessionManager.instance.userModel.userCode,
         'category_name': categoryName,
         'course_selected': courseName,
         'af_content_id': contentId,
         'af_content_type': courseName,
         'af_currency': currency,
         'af_quantity': items.length,
       };
       Utils.AFLogEvent("af_add_to_cart",appsFlyerParams);

       Map<String, dynamic> firebaseEventParams = {
         'price': price,
         'customer_user_id': SessionManager.instance.userModel.userCode,
         'category_name': categoryName,
         'course_selected': courseName,
         'content_id': contentId,
         'content_type': courseName,
         'currency': currency,
         'quantity': items.length,
       };

       Utils.FALogEvent("add_to_cart",firebaseEventParams);


       Map<String, dynamic> facebookParams = {
         'customer_user_id': SessionManager.instance.userModel.userCode,
         'category_name': categoryName,
         'course_selected': courseName,
         'content_type': courseName,
         'quantity': items.length,
       };

       Utils.FLlogAddToCart(contentId, price.toDouble(), facebookParams);

     }catch(e)
     {
       AppLogger.log( "error in  addToCart :"+e.toString());
     }
   }
   break;
   case  "checkOut":{
     try {
       Map<String, dynamic> checkOutData = Map<String, dynamic>.from(call.arguments);

       // Log the received data
       print("Received checkOut data: $checkOutData");

       // Extract individual fields from the checkOutData
       int price = checkOutData['price'];
       List<String?>? categoryName;
       if (checkOutData['categoryName'] != null) {
         categoryName = List<String?>.from(checkOutData['categoryName']);
       } else {
         categoryName = null;
       }
       List<String?>? productId = List<String?>.from(checkOutData['productId']);
       List<String?>? courseName = List<String?>.from(checkOutData['courseName']);
       List<String?>? contentId = List<String?>.from(checkOutData['contentId']);
       List<String?>? items = List<String?>.from(checkOutData['items']);
       String? currency = checkOutData['currency'];


       Map<String, dynamic> appsFlyerParams = {
         'af_price': price,
         'af_customer_user_id': SessionManager.instance.userModel.userCode,
         'category_name': categoryName,
         'course_selected': courseName,
         'af_content_id': contentId,
         'af_content_type': courseName,
         'af_currency': currency,
         'af_quantity': items.length,
       };
       Utils.AFLogEvent("af_initiated_checkout",appsFlyerParams);

     }catch(e)
     {
       AppLogger.log( "error in  checkOut :"+e.toString());
     }
   }break;
   case "purchase":{
     try {
       AppLogger.log("purchase is called");
       Map purchaseData = call.arguments as Map;

       int price = purchaseData['price'];
       List<String>? contentIds = List<String>.from(purchaseData['contentIds']);
       List<String>? categoryName = purchaseData['categoryName'];
       String? transactionId = purchaseData['transactionId'];
       List<String>? courseName = List<String>.from(purchaseData['courseName']);
       int shipping = purchaseData["shipping"];
       int numItems = purchaseData["numItems"];
       int tax = purchaseData["tax"];
       String? coupon = purchaseData['coupon'];
       String? orderId = purchaseData['orderId'];
       String? receiptId = purchaseData['receiptId'];
       List<int> priceList = List<int>.from(purchaseData['priceList']);
       List<String>? items = List<String>.from(purchaseData['items']);
       String? currency = purchaseData['currency'];


       Map<String, dynamic> firebaseParams = {
         'transaction_id': transactionId,
         'affiliation': 'Google store',
         'currency': currency,
         'value': price.toDouble(),
         'tax': tax.toDouble(),
         'shipping': shipping.toDouble(),
         'coupon': coupon,
         'isFlutterApp':true
       };

       List<Map<String, dynamic>> cardBundle = [];
       for (int i = 0; i < contentIds.length; i++) {
         cardBundle.add({
           'item_id': contentIds[i],
           'item_name': courseName[i],
           'price': priceList[i].toDouble(),
         });
       }
       firebaseParams['items'] = cardBundle;
       Utils.FALogEvent('purchase', firebaseParams);


       Map<String, dynamic> appsFlyerParams = {
         'af_content_id': contentIds,
         'af_customer_user_id': SessionManager.instance.userModel.userCode,
         'af_content_type': courseName,
         'category_name': categoryName,
         'course_selected': courseName,
         'af_order_id': orderId,
         'af_receipt_id': receiptId,
         'af_currency': currency,
         'af_revenue': price,
         'isFlutterApp':true
       };

       Utils.AFLogEvent("af_purchase", appsFlyerParams);


       Map<String, dynamic>facebookParams = {
         'transaction_id': transactionId,
         'affiliation': 'Google store',
         'tax': tax.toDouble(),
         'shipping': shipping.toDouble(),
         'coupon': coupon,
         'isFlutterApp':true
       };

       Utils.FLlogPurchase(price.toDouble(), facebookParams);


     }catch(e)
     {
       AppLogger.log( "error in  purchase :"+e.toString());

     }
   }

   case "gatewayFailure" :{
     try {

       Map failureData = call.arguments as Map;
       List<String>? contentIds = List<String>.from(failureData['contentIds']);
       List<String>? contentTypes = List<String>.from(failureData['contentTypes']);
       List<String>? categoryName = failureData['categoryName'];
       String courseSelected=failureData['courseSelected'];
       var emailId =failureData['userEmail'];
       String errorType=failureData['errorType'];
       String errorMessage=failureData['errorMessage'];

       Map<String, dynamic> afParameters = {
         'af_content_id': contentIds,
         'af_customer_user_id': SessionManager.instance.userModel.userCode,
         'af_content_type': contentTypes,
         "user_email": "xxxx${emailId?.substring(4)}",
         'error_type': errorType,
         'error_message': errorMessage,
         'category_name': categoryName,
         'course_selected': courseSelected,
       };
       Utils.FALogEvent("gateway_failure", afParameters);
       Utils.AFLogEvent("gateway_failure", afParameters);

     }catch(e)
 {
   AppLogger.log( "error in  gatewayFailure :"+e.toString());

 }
   }
   break;

 }
     }
       );
   }

  @override
  Widget build(BuildContext context) {
    final arg = context.arguments as Map;
    return PopScope(
      canPop: false,
      onPopInvoked: (didPop) async {

      },
      child: Container(
        margin: const EdgeInsets.only(top: 50),
        child:  Platform.isAndroid
          ? AndroidView(
        viewType: viewType, creationParams: <String, dynamic>{"url":arg['url'] ?? ""},
        creationParamsCodec: const StandardMessageCodec(),
      )
          : UiKitView(
        viewType: viewType,
        creationParams: <String, dynamic>{"url":arg['url'] ?? ""},
        creationParamsCodec: const StandardMessageCodec(),
      )),
    );
  }

}

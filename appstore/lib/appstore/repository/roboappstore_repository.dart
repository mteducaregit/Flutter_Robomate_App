import 'dart:convert';
import 'dart:developer';
import 'dart:io';

import 'package:dio/dio.dart';
import 'package:flutter/foundation.dart';
import 'package:mtcomman/models/boarddetails_model.dart';
import 'package:robomate/network/authenticator.dart';
import 'package:robomate/network/endpoints.dart';
import 'package:sprintf/sprintf.dart';
import 'package:robomate/helpers/app_helper.dart';
import 'package:robomate/utils/session_manager.dart';
import '../feature/board/boardName_model.dart';
import '../feature/cartitem/appStore_validate_model.dart';
import '../feature/cartitem/app_store_promo_code_model.dart';
import '../feature/cartitem/cartitemmodel.dart';
import '../feature/chapterListByProduct/chapterlistbyproduct.dart';
import '../feature/courselist/courselistmodel.dart';
import '../feature/payment_gateway_screen/appStore_paymentWay_model.dart';
import '../feature/pinCode/pincodeModel.dart';
import '../feature/productDetails/product_model.dart';
import '../feature/productListByCourse/productlistbycourse.dart';
import '../feature/productadditioninfo/productAdditionModel.dart';
import '../model/appStore_insert_cart_model.dart';
import 'package:robomate/storage/app_shared_pref.dart';
import 'package:robomate/utils/session_manager.dart';

class RoboAppstoreRepository {
  final AppSharedPref pref = AppSharedPref.instance;
  final dio = Dio()
    ..options.baseUrl = Endpoints.baseApp ?? ""
    ..options.headers = {
      'appversion': AppHelper.instance.getVersionNumber(),
      'AppId': 1,
      "DeviceCode": AppSharedPref.instance.deviceCode,
      'Token': AppSharedPref.instance.token,
      'IsSolution': AppSharedPref.instance.isSolution,
      'InstitutionId':
          '${AppSharedPref.instance.userModel?.institutionId ?? 0}',
    }
    /*..options.connectTimeout =
        const Duration(seconds: Endpoints.connectionTimeout)
    ..options.receiveTimeout = const Duration(seconds: Endpoints.receiveTimeout)*/
    ..interceptors.addAll([
      Authenticator(),
      LogInterceptor(
          responseBody: kDebugMode,
          responseHeader: false,
          requestBody: kDebugMode,
          logPrint: (s) => log(s.toString(), name: "DIO")),
    ]);

  Future<List<BoardDetailsModel>> fetchBoardDetails(String courseCode) async {
    try {
      final response = await dio.get(Endpoints.boardDetails + courseCode);

      if (response.statusCode == 200 && response.data != null) {
        final List<dynamic> data = response.data;
        final boardDetailsList =
            data.map((json) => BoardDetailsModel.fromJson(json)).toList();

        SessionManager.instance.boardDetailsList = boardDetailsList;

        if (SessionManager.instance.selectedBoardDetail == null &&
            boardDetailsList.isNotEmpty) {
          SessionManager.instance.selectedBoardDetail = boardDetailsList.first;
        }

        print(" API Response Board Details: $boardDetailsList");
        return boardDetailsList;
      } else {
        throw Exception(" Failed to load board details: Invalid response");
      }
    } catch (e) {
      print(" Error fetching board details: $e");
      throw Exception("Error fetching board details: $e");
    }
  }

  /* Future<List<BoardDetailsModel>> fetchBoardDetails(String courseCode) async {
    try {
      final response = await dio.get(Endpoints.boardDetails + courseCode);

      if (response.statusCode == 200 && response.data != null) {
        final List<dynamic> data = response.data;
        final boardDetailsList =
            data.map((json) => BoardDetailsModel.fromJson(json)).toList();

        SessionManager.instance.boardDetailsList = boardDetailsList;

        print("API Response Board Details: $boardDetailsList");
        return boardDetailsList;
      } else {
        throw Exception("Failed to load board details: Invalid response");
      }
    } catch (e) {
      print("Error fetching board details: $e");
      throw Exception("Error fetching board details: $e");
    }
  }*/

  Future<List<BoardNameModel>> fetchBoardName(String boardCode) async {
    try {
      final response = await dio.get(Endpoints.boardNameDetails + boardCode);

      if (response.statusCode == 200) {
        List<dynamic> data = response.data;
        print("API Board name: $data");
        return data.map((item) => BoardNameModel.fromJson(item)).toList();
      } else {
        throw Exception("Failed to load board details");
      }
    } catch (e) {
      throw Exception("Error fetching board details: $e");
    }
  }

  Future<ProductListModel?> fetchProducts(String productCode) async {
    try {
      if (productCode.isEmpty) {
        throw Exception("Product Code cannot be empty");
      }

      final response =
          await dio.get(Endpoints.getProductPlanDetails + productCode);

      if (response.data is Map && response.data.containsKey("ProductDetails")) {
        final productDetails = response.data["ProductDetails"] as List;

        if (productDetails.isNotEmpty) {
          print("API ProductDetails: $productDetails");
          return ProductListModel.fromJson(response.data);
        } else {
          print(
              "API ProductDetails Empty response for ProductCode: $productCode");
          return null;
        }
      } else {
        print("API ProductDetails Unexpected format: ${response.data}");
        return null;
      }
    } catch (e) {
      print("API ProductDetails Error: $e");
      throw Exception('Failed to load products: $e');
    }
  }

  /* Future<ProductListModel?> fetchProducts(String productCode) async {
    try {
      final response =
          await dio.get(Endpoints.getProductPlanDetails + productCode);

      if (response.data is List && response.data.length == 1) {
        final data = response.data[0];
        print("API ProductDetails: $data");
        return ProductListModel.fromJson(data);
      } else {
        print(
            "API ProductDetails Unexpected response format: ${response.data}");
        return null;
      }
    } catch (e) {
      print("API ProductDetails Error: $e");
      throw Exception('Failed to load products: $e');
    }
  }*/

  Future<List<CourseListModel>> fetchCourseList(
    String boardCode,
  ) async {

     var platformType="Android";

     if (Platform.isAndroid) {
       platformType="Android";
     } else if (Platform.isIOS) {
       platformType="IOS";
     } else if (Platform.isWindows) {
       platformType="Window";
     } else if (Platform.isMacOS) {
       platformType="MacOS";
     } else if (Platform.isLinux) {
       platformType="Linux";
     } else {
       platformType="Android";
     }


    String url =
        "api/AppStoreAPI/GetCourseListByBoardCode?BoardCode1=$boardCode&Platform=$platformType";
    try {
      final response = await dio.get(url);
      if (response.statusCode == 200) {
        List<dynamic> data = response.data;
        print("API Course List : $data");
        return data.map((item) => CourseListModel.fromJson(item)).toList();
      } else {
        throw Exception("Failed to load  Course List ");
      }
    } catch (e) {
      throw Exception("Failed to load  Course List ");
    }
  }

  Future<List<ProductListByCourseModel>> fetchProductsListCourse(
      String courseCode) async {
    String url =
        "/api/AppStoreAPI/GetProductListByCourseCode?CourseCode1=${courseCode}C&Flag=1&Platform=Android";
    try {
      final response = await dio.get(url);

      if (response.statusCode == 200 && response.data['Table'] != null) {
        List<dynamic> data = response.data['Table'];
        return data
            .map((json) => ProductListByCourseModel.fromJson(json))
            .toList();
      } else {
        throw Exception('Failed to load products');
      }
    } catch (e) {
      throw Exception('Error fetching products: $e');
    }
  }

  Future<List<ChapterListByProduct>> chapterListByProductCode(
      String productCode) async {
    String url =
        "/api/AppStoreAPI/GetChapterListByProductCode?ProductCode1=${productCode}&Flag=4&UserCode";
    try {
      final response = await dio.get(url);

      if (response.statusCode == 200) {
        final List<dynamic> data = response.data['Table'];
        print("Api  chapterlistproduct ${data}");
        return ChapterListByProduct.fromJsonList(data);
      } else {
        throw Exception('Failed to load chapters');
      }
    } catch (e) {
      throw Exception('Error fetching chapters: $e');
    }
  }

  Future<AppStorePaymentWayModel> fetchGatewayStates() async {
    try {
      final response = await dio.post(Endpoints.getGatewayDetails);
      if (response.statusCode == 200) {
        return AppStorePaymentWayModel.fromJson(response.data);
      } else {
        throw Exception("Failed to load data");
      }
    } catch (e) {
      throw Exception("Error: $e");
    }
  }


  Future<StateModel> fetchStates() async {
    try {
      final response = await dio.get(Endpoints.pinCode);
      if (response.statusCode == 200) {
        return StateModel.fromJson(response.data);
      } else {
        throw Exception("Failed to load data");
      }
    } catch (e) {
      throw Exception("Error: $e");
    }
  }

  Future<List<CartItem>> getCartDetails(
    String? userCode,
 String? cartIds,
  ) async {
    String url =
        "/AppStore/getValidateCartDetailsWithUserCode?UserCode=${userCode}&CartIds=${cartIds}&Flag=1";
    try {
      final response = await dio.get(url);
      if (response.statusCode == 200) {
        List<dynamic> data = response.data;
        return data.map((json) => CartItem.fromJson(json)).toList();
      } else {
        throw Exception("Failed to load cart details");
      }
    } catch (e) {
      throw Exception("Error fetching cart details: $e");
    }
  }

  Future<Map<String, dynamic>> getUserDetails(
      String userCode,
      String address,
      String district,
      String location,
      String phone,
      String pincode,
      String stateName) async {
    try {
      final response = await dio.get(
        '/AppStore/getUpdateUserDetailsGST?Address=${address}&District=${district}&Flag=3&Location=${location}&Phone=${phone}&Pincode=${pincode}&StateName=${stateName}&Usercode=${userCode}',
      );

      if (response.statusCode == 200) {
        print("Getuserdetails --->${response.data}");
        return response.data[0];
      } else {
        throw Exception("Failed to load RPL Code details");
      }
    } catch (e) {
      throw Exception("Failed to load RPL Code details");
    }
  }

  Future<ProductAdditionModel> fetchProductData(
      String productCode, String planId) async {
    try {
      String Url =
          "/AppStore/GetProductAdditionalInfo?flag=8&ProductCode=${productCode}&PlanID=${planId}";
      final response = await dio.get(
        Url,
      );

      if (response.statusCode == 200) {
        return ProductAdditionModel.fromJson(response.data);
      } else {
        throw Exception("Failed to load data");
      }
    } catch (e) {
      throw Exception("Error fetching data: $e");
    }
  }

  Future<AppStoreInsertCartModel> fetchAddToCart(ProductPlanDetails? product, String? deviceCode)async{
     try{
       String Url =sprintf(Endpoints.addToCart,[product?.productCode,product?.planId ,"1" , product?.planPrice,product?.isSubscription, product?.totalAvailMonth,deviceCode,"0","0"]);

       final response = await dio.post(
         Url,
       );
       if (response.statusCode == 200) {
         return AppStoreInsertCartModel.fromJson(response.data);
       } else {
         throw Exception("Failed to load data");
       }

     }catch(e){
       throw Exception("Error fetching data: $e");

     }
  }

  Future<String> getReferedTransactionToParent({
    required String? userCode ,
    required String emailId,
    required String mobileNo,
    required  String? cartIds,
    required String linkType,
    required int paymentAmount
  }) async {
    String url =
    sprintf("AppStore/getReferedTransactionToParent?Flag=1&CartId=%1\$s&IsPartialInitialPayment=1&IsPartialPayment=0&LinkType=%2\$s&ParentMobileNo=%3\$s&PaymentAmount=%4\$s&Source=APP/A&UserCode=%5\$s&parentEmailID=%6\$s",[
      cartIds,
      linkType,
      mobileNo,
      paymentAmount,
      userCode,
      emailId
    ]);

    try {
      final response = await dio.post(url);
      if (response.statusCode == 200) {
        List<dynamic> datas = response.data;
         var transactionId="";
 for( var data in datas){
   transactionId=data["TransactionID"];
 }
     return transactionId;
      } else {
        throw Exception("Failed to load cart details");
      }
    } catch (e) {
      throw Exception("Error fetching cart details: $e");
    }
  }

  Future<bool> removeProductFromAppStoreCart({
    required String? cardId ,

  }) async {
    String url =
    sprintf("AppStore/RemoveProductfromcart?CartIds=%1\$s",[
      cardId
    ]);

    try {
      final response = await dio.post(url);
      if (response.statusCode == 200) {
 return true;
      } else {
        throw Exception("Failed to load cart details");
      }
    } catch (e) {
      throw Exception("Error fetching cart details: $e");
    }
  }

  Future<AppStorePromoCodeModel> verifyDiscountCode({
    required String? discountCode ,
    required String? cardId ,
    required String? userCode ,

  }) async {
    String url =
    sprintf("appstore/GetVerifyPromoCodeWithCart?UserCode=%1\$s&CartId=%2\$s&Flag=1&PromoCode=%3\$s",[
      userCode,
      cardId,
      discountCode
    ]);

    try {
      final response = await dio.post(url);
      if (response.statusCode == 200) {
        return AppStorePromoCodeModel.fromJson(response.data);
      } else {
        throw Exception("Failed to load cart details");
      }
    } catch (e) {
      throw Exception("Error fetching cart details: $e");
    }
  }
}

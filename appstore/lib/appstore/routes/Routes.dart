import '../helper/app_common.dart';
import 'package:appstore/appstore/addcartscreen.dart';
import 'package:appstore/appstore/productoverviewscreen.dart';
import 'package:appstore/appstore/appstoreconfirmscreen.dart';
import 'package:appstore/appstore/feature/payment_gateway_screen/payment_gateway_screen.dart';
import 'package:appstore/appstore/appstorescreen.dart';
import 'package:appstore/appstore/selectedproduct_screen.dart';

import 'package:robomate/ui/home_screen2.dart';

class Routes {
  Routes._();
  static const String homeScreen2 = '/homeScreen2';

  // app store
  static const String appStoreScreens = '/appStoreScreens';
  static const String paymentGatewayScreen = '/paymentGatewayScreen';
  static const String appstoreConfirmScreen = '/appstoreConfirmScreen';
  static const String addCartScreen = '/addCartScreen';
  static const String productOverViewScreen = '/productOverViewScreen';
  static const String selectedProductScreen = '/selectedProductScreen';

  static final routes = <String, WidgetBuilder>{
    homeScreen2: (BuildContext context) => const HomeScreen2(),


    // app_store
    appStoreScreens: (BuildContext context) =>  const AppStoreScreens(),
    paymentGatewayScreen : (BuildContext context) =>
        PaymentGatewayScreen(),
    addCartScreen: (BuildContext context) => const Addcartscreen(),
    appstoreConfirmScreen: (BuildContext context) => AppstoreConfirmScreen(),
    productOverViewScreen: (BuildContext context) => ProductOverviewscreen(),
    selectedProductScreen: (BuildContext context) =>
    const SelectedProductScreen(),
  };
}
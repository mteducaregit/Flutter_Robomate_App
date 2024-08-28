import 'dart:io';

import 'package:appsflyer_sdk/appsflyer_sdk.dart';
import 'package:flutter_dotenv/flutter_dotenv.dart';
import 'package:robomate/helpers/app_common.dart';

class AfHelper
{
  static final AfHelper instance = AfHelper();
  late AppsflyerSdk appsflyerSdk;
    initSetup() async{
       try {
         final AppsFlyerOptions options = AppsFlyerOptions(
             afDevKey: dotenv.env["AF_DEV_KEY"]!,
             appId: dotenv.env["AF_APP_ID"]!,
             timeToWaitForATTUserAuthorization: 15,
             manualStart: true,
             showDebug: true);
         appsflyerSdk = AppsflyerSdk(options);


         await appsflyerSdk.initSdk(
             registerConversionDataCallback: true,
             registerOnAppOpenAttributionCallback: true,
             registerOnDeepLinkingCallback: true);

         if (Platform.isAndroid) {
           appsflyerSdk.performOnDeepLinking();
         }

         appsflyerSdk.startSDK(
           onSuccess: () {
             AppLogger.log("AppsFlyer SDK initialized successfully.");
           },
           onError: (int errorCode, String errorMessage) {
             AppLogger.log(
                 "Error initializing AppsFlyer SDK: Code $errorCode - $errorMessage");
           },
         );
       }catch(e)
      {
        AppLogger.log(e.toString());
      }
  }



}
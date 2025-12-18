import 'dart:convert';

import 'package:facebook_app_events/facebook_app_events.dart';


class FLHelper{
  final facebookAppEvents = FacebookAppEvents();


  Future<void> logEvent(String eventName, Map<String, dynamic> eventValues) async {
    try {
      await facebookAppEvents.logEvent(
        name: eventName,
        parameters: eventValues,
      );
    } catch (e) {
      print("Failed to log event: $e");
    }
  }

  Future<void> logAddToCart(String id,double price, Map<String, dynamic> eventValues) async {
    try {
      await facebookAppEvents.logAddToCart(
          id: id,
        content:eventValues,
        price: price,
          type: 'product',
          currency: 'INR'
      );
    } catch (e) {
      print("Failed to log event: $e");
    }


  }

  Future<void> logPurchase(double amount, Map<String, dynamic> eventValues) async {
    try {
      await facebookAppEvents.logPurchase(
          amount:amount ,
        parameters:eventValues ,
          currency: 'INR'
      );
    } catch (e) {
      print("Failed to log event: $e");
    }


  }

}
import 'package:firebase_analytics/firebase_analytics.dart';

import 'fl_helper.dart';

class FAHelper {
  final FirebaseAnalytics _firebaseAnalytics = FirebaseAnalytics.instance;

  Future<void> logEvent(String eventName, Map<String, dynamic> eventValues) async {
    try {
      await _firebaseAnalytics.logEvent(
        name: eventName,
        parameters: eventValues.map((key, value) => MapEntry(key, value as Object)),
      );
    } catch (e) {
      print("Failed to log event: $e");
    }
  }
}

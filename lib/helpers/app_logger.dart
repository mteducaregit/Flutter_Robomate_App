import 'package:flutter/foundation.dart';

class AppLogger {
  static void log(String val) {
    if (kDebugMode) {
      print('======> $val');
    }
  }

  static void d({required String tag, required dynamic data}) {
    debugPrint("$tag : $data");
  }
}

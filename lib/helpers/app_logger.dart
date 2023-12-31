

import 'package:flutter/foundation.dart';

class AppLogger {
  static void log(String val){
    if (kDebugMode) {
      print('======> $val');
    }
  }
}
import 'dart:convert';

import 'package:flutter/services.dart';
import 'package:robomate/models/banner_model.dart';

class HelperMethods {
  static Future<BannerModelResponse> loadBannerFromLocal() async {
    String data = await rootBundle.loadString('assets/banner_message.json');
    return BannerModelResponse.fromJson(jsonDecode(data));
  }
}

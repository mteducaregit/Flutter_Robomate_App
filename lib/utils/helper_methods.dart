import 'dart:convert';

import 'package:flutter/services.dart';
import 'package:mtcomman/models/banner_model.dart';

class HelperMethods {
  static Future<BannerModelResponse> loadBannerFromLocal() async {
    String data = await rootBundle.loadString('assets/banner_message.json');
    return BannerModelResponse.fromJson(jsonDecode(data));
  }
}

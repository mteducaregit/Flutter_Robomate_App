import 'dart:io';
import 'dart:ui' as ui;

import 'package:intl/intl.dart';

class Utils {
  static Future<bool> copyBitmapToDestination(
      ui.Image image, String dPath) async {
    File destFile = File(dPath);

    if (await destFile.exists()) {
      return true;
    } else {
      try {
        final bytes = await image.toByteData(format: ui.ImageByteFormat.png);
        final buffer = bytes!.buffer.asUint8List();
        await destFile.writeAsBytes(buffer);
        return true;
      } catch (e) {
        print('Error copying bitmap to destination: $e');
        return false;
      }
    }
  }

  static Future<String?> getTimeInFormatKMMA(String date) async {
    String time = '';
    try {
      final DateFormat formatter = DateFormat('yyyy-MM-dd HH:mm:ss');
      final DateTime parsedDate = formatter.parse(date);
      final DateFormat kmmaFormatter = DateFormat('KK:mm a');
      time = kmmaFormatter.format(parsedDate);
    } catch (e) {
      print(e.toString());
    }
    return time;
  }

  static Future<bool> isTimeOver(String endTime) async {
    DateFormat dateFormat = DateFormat('yyyy-MM-dd HH:mm');
    DateTime max = DateTime.now();
    DateTime today = DateTime.now();

    try {
      today = dateFormat.parse(dateFormat.format(DateTime.now()));
      max = dateFormat.parse(endTime);
    } catch (e) {
      print(e.toString());
    }

    return today.isAfter(max);
  }

  static int compareDate(String referenceDDMMYYYY) {
    DateTime today = DateTime.now();
    DateFormat mFormatYYYYMMDD = DateFormat("yyyy-MM-dd");
    String strtoday = mFormatYYYYMMDD.format(today);
    try {
      return DateTime.parse(referenceDDMMYYYY)
          .compareTo(DateTime.parse(strtoday));
    } catch (e) {
      print(e);
    }
    return 0;
  }

  static bool checkCurrentTimeInBetweenTwoDate(
      String startTime, String endTime) {
    DateFormat dateFormat = DateFormat("yyyy-MM-dd HH:mm", 'en_US');
    DateTime min = DateTime.now(), max = DateTime.now(), today = DateTime.now();

    try {
      today = dateFormat.parse(dateFormat.format(DateTime.now()));
      min = dateFormat.parse(startTime);
      max = dateFormat.parse(endTime);
    } catch (e) {
      print(e.toString());
    }
    return today.isAfter(min) && today.isBefore(max);
  }

  static String getUniqueID(String userCode, String option) {
    DateTime now = DateTime.now();
    int timestamp = now.millisecondsSinceEpoch;
    return '$option-$userCode-$timestamp';
  }
}

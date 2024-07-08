import 'dart:io';
import 'dart:ui' as ui;

import 'package:dio/dio.dart';
import 'package:intl/intl.dart';
import 'package:path/path.dart' as path;
import '../storage/app_shared_pref.dart';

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

  static int getDateTimeDiff(
      String? strOneDate, String? strTwoDate, String format) {
    DateFormat dateFormat = DateFormat(format, 'en');
    DateTime dtOne, dtTwo;
    try {
      dtOne = dateFormat.parse(strOneDate ?? "");
      dtTwo = dateFormat.parse(strTwoDate ?? "");
    } catch (e) {
      print(e.toString());
      return 0;
    }
    Duration difference = dtTwo.difference(dtOne);
    return difference.inMilliseconds;
  }

  static String generateSortedAnswer(String answer) {
    List<String> digits = answer.split(',');

    for (int i = 0; i < digits.length; i++) {
      List<String> list = digits[i].split(':');
      list.sort((a, b) => int.parse(a).compareTo(int.parse(b)));
      digits[i] = list.join(':').trim();
    }

    String strSorted = digits.join(',');

    return strSorted;
  }

  static int getSyncCount() {
    AppSharedPref pref = AppSharedPref.instance;

    int contentCount = (pref.contentStructureDownloadDiff == -1
            ? 0
            : pref.contentStructureDownloadDiff) ??
        0;

    int testCount =
        (pref.testDownloadDiff == -1 ? 0 : pref.testDownloadDiff) ?? 0;

    int lectureCount =
        (pref.lectureDownloadDiff == -1 ? 0 : pref.lectureDownloadDiff) ?? 0;
    int testActivationCount = (pref.testActivationDownloadDiff == -1
            ? 0
            : pref.testActivationDownloadDiff) ??
        0;

    int chapterActivationCount = (pref.chapterActivationDownloadDiff == -1
            ? 0
            : pref.chapterActivationDownloadDiff) ??
        0;

    int synCount = contentCount +
        testCount +
        lectureCount +
        testActivationCount +
        chapterActivationCount +
        (pref.activityUploadDiff ?? 0) +
        (pref.testScoreUploadDiff ?? 0) +
        (pref.lectureUploadDiff ?? 0);
    return synCount;
  }

  static List<String> getDates(String strDateFrom, String strDateTo) {
    List<String> dates = [];
    DateFormat dateFormat = DateFormat('yyyy-MM-dd');

    DateTime dateFrom;
    DateTime dateTo;

    try {
      dateFrom = dateFormat.parseStrict(strDateFrom);
      dateTo = dateFormat.parseStrict(strDateTo);
    } catch (e) {
      return dates;
    }

    DateTime currentDate = dateFrom;

    while (!currentDate.isAfter(dateTo)) {
      dates.add(dateFormat.format(currentDate));
      currentDate = currentDate.add(Duration(days: 1));
    }

    return dates;
  }

  static  bool isDeviceDateDiffer(DateTime startDate, DateTime endDate) {
    bool isDiffer = false;
    Duration difference = endDate.difference(startDate);

    print('startDate : $startDate');
    print('endDate : $endDate');
    print('difference : ${difference.inMilliseconds}');

    int secondsInMilli = 1000;
    int minutesInMilli = secondsInMilli * 60;
    int hoursInMilli = minutesInMilli * 60;
    int daysInMilli = hoursInMilli * 24;

    int elapsedDays = difference.inMilliseconds ~/ daysInMilli;
    int remainingMillis = difference.inMilliseconds % daysInMilli;

    int elapsedHours = remainingMillis ~/ hoursInMilli;
    remainingMillis = remainingMillis % hoursInMilli;

    int elapsedMinutes = remainingMillis ~/ minutesInMilli;
    remainingMillis = remainingMillis % minutesInMilli;

    int elapsedSeconds = remainingMillis ~/ secondsInMilli;

    if (elapsedDays > 0 || elapsedHours.abs() > 2) {
      isDiffer = true;
    }

    return isDiffer;
  }

   static Future<String> downloadFile(String stUrl, String fileName, String destnUrl, String authKey) async {
    String result = "fail";
    try {
      Dio dio = Dio();

      // Set authorization header if authKey is provided
      if (authKey.isNotEmpty) {
        dio.options.headers['Authorization'] = 'Bearer $authKey';
      }

      // Ensure the destination directory exists
      Directory dir = Directory(destnUrl);
      if (!await dir.exists()) {
        await dir.create(recursive: true);
      }

      // Define the output file path
      String filePath = path.join(destnUrl, fileName);
      File outputFile = File(filePath);

      // Remove existing file if it exists
      if (await outputFile.exists()) {
        await outputFile.delete();
      }

      // Download the file
      await dio.download(stUrl, filePath);

      result = filePath;
    } catch (e) {
      print(e);
    }
    return result;
  }


}

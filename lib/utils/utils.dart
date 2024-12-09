import 'dart:convert';
import 'dart:io';
import 'dart:math';
import 'dart:typed_data';
import 'dart:ui' as ui;

import 'package:archive/archive.dart';
import 'package:dio/dio.dart';
import 'package:intl/intl.dart';
import 'package:package_info_plus/package_info_plus.dart';
import 'package:path/path.dart' as path;
import 'package:path_provider/path_provider.dart';
import 'package:robomate/helpers/af_helper.dart';
import 'package:robomate/helpers/fa_helper.dart';
import '../helpers/fl_helper.dart';
import '../storage/app_shared_pref.dart';

class Utils {
  static String searchHelpText =
      "Search \n Quickly search a particular book by typing say the book title";
  static String searchVideoHelpText =
      "Search \n Quickly search a particular video by typing say the video title";

  static String subjectListHelpText =
      "Subject \n Select a to view books associated with it.";
  static String buyNowHelpText =
      "BUY NOW \n Buy/Subscribe/Renew your courses,Test Series,eBooks,etc.online.";
  static String syncHelpText =
      "Sync \n sync icon allows you to sync,upload and download course data.";
  static String filterHelpText =
      "Quickly find the test of your interest by applying filters such as attempted/non-attempted, subjective/objective, active, etc.";
  static String courseHelpText =
      "Course \n Displays Table of Contents of your course with % completion status . Expand a chapter and select a module to view the video.";
  static String testHelpText =
      "Test \n Access various tests associated with video  lecture and chapter.";
  static String revisionHelpText =
      "Add to Revision list  \n Displays subject wise consolidated list of lectures(videos) marked for Revision.";
  static String savedHelpText =
      "Saved Lectures  \n Displays all the videos lectures you have saved locally .\n  You can select any videos to view it offline. ";
  static String communityHelpText =
      "Community Page  \n Displays the  all community discuss in course";

  static Future<bool?> AFLogEvent(
      String eventName, Map<String, dynamic> eventValues) async {
    bool? logResult;
    try {
      // logResult = await AfHelper.instance.appsflyerSdk
      //     .logEvent("${eventName}_flutter", eventValues);
    } catch (e) {
      print("Failed to log event: $e");
    }
    return logResult;
  }

  static Future<void> FALogEvent(
      String eventName, Map<String, dynamic> eventValues) async {
    try {
      FAHelper analyticsService = FAHelper();
      await analyticsService.logEvent(
        "${eventName}_flutter",
        eventValues,
      );
    } catch (e) {
      print("Failed to log event: $e");
    }
  }

  static Future<void> FLlogEvent(
      String eventName, Map<String, dynamic> eventValues) async {
    try {
      FLHelper flService = FLHelper();
      await flService.logEvent(
        "${eventName}_flutter",
        eventValues,
      );
    } catch (e) {
      print("Failed to log event: $e");
    }
  }

  static Future<void> FLlogAddToCart(
      String? id, double price, Map<String, dynamic> eventValues) async {
    try {
      FLHelper flService = FLHelper();
      await flService.logAddToCart(
        id ?? "",
        price,
        eventValues,
      );
    } catch (e) {
      print("Failed to log event: $e");
    }
  }

  static Future<void> FLlogPurchase(
      double amount, Map<String, dynamic> eventValues) async {
    try {
      FLHelper flService = FLHelper();
      await flService.logPurchase(
        amount,
        eventValues,
      );
    } catch (e) {
      print("Failed to log event: $e");
    }
  }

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

  static Future<bool> copyStringToDestination(
      String thumVideoPath, String dPath) async {
    File sourceFile = File(thumVideoPath);
    File destFile = File(dPath);

    if (await destFile.exists()) {
      return true;
    } else {
      try {
        // Read the source image file as bytes
        final imageBytes = await sourceFile.readAsBytes();

        // Write the bytes to the destination file
        await destFile.writeAsBytes(imageBytes);

        return true;
      } catch (e) {
        print('Error copying image to destination: $e');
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

  static Future<File> getPdfFile(String userCode, int assignmentID) async {
    final directory = await getExternalPath();
    final path = '$directory/$userCode/$assignmentID/$assignmentID.pdf';
    final pdfFile = File(path);
    return pdfFile;
  }

  static String getRandomString(int length) {
    const chars =
        'ABCDEFGHIJKLMNOPQRSTUVWXYZabcdefghijklmnopqrstuvwxyz0123456789';
    final random = Random();
    return List.generate(length, (index) => chars[random.nextInt(chars.length)])
        .join();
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
      currentDate = currentDate.add(const Duration(days: 1));
    }

    return dates;
  }

/*  static bool isDeviceDateDiffer(DateTime startDate, DateTime endDate) {
    bool isDiffer = false;
    Duration difference = endDate.difference(startDate);

    print('startDate : $startDate');
    print('endDate : $endDate');
    print('difference : ${difference.inMilliseconds}');

    int secondsInMilli = 1000;
    int minutesInMilli = secondsInMilli * 60;
    int hoursInMilli = minutesInMilli * 60;
    int daysInMilli = hoursInMilli * 24;

    int elapsedDays = difference.inMilliseconds / daysInMilli;
    int remainingMillis = difference.inMilliseconds % daysInMilli;

    int elapsedHours = remainingMillis / hoursInMilli;
    remainingMillis = remainingMillis % hoursInMilli;

    int elapsedMinutes = remainingMillis / minutesInMilli;
    remainingMillis = remainingMillis % minutesInMilli;

    int elapsedSeconds = remainingMillis / secondsInMilli;

    if (elapsedDays > 0 || elapsedHours.abs() > 2) {
      isDiffer = true;
    }

    return isDiffer;
  }*/
  static bool isDeviceDateDiffer(DateTime startDate, DateTime endDate) {
    Duration difference = endDate.difference(startDate);
    bool isDiffer = false;

    print('Start Date: $startDate');
    print('End Date: $endDate');
    print('Difference in milliseconds: ${difference.inMilliseconds}');

    int elapsedDays = difference.inDays;
    int elapsedHours = difference.inHours % 24;

    if (elapsedDays > 0 || elapsedHours.abs() > 2) {
      isDiffer = true;
    }
    return isDiffer;
  }

  static Future<String> downloadFileWithAuth(
      String stUrl, String fileName, String destnUrl, String authKey) async {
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

  static Future<String> downloadFile(
      {required String stUrl, required String destnUrl}) async {
    String result = "fail";
    try {
      // Create Dio instance
      Dio dio = Dio();

      // Get the directory to save the file
      Directory directory = Directory(destnUrl);
      if (!await directory.exists()) {
        await directory.create(recursive: true);
      }

      // Extract file name from the URL
      String fileName = path.basename(stUrl);
      String filePath = path.join(directory.path, fileName);

      // Download the file using Dio
      await dio.download(
        stUrl,
        filePath,
        onReceiveProgress: (received, total) {
          if (total != -1) {
            print(
                "Download progress: ${(received / total * 100).toStringAsFixed(0)}%");
          }
        },
      );

      result = filePath;
    } catch (e) {
      print("Error downloading file: $e");
    }
    return result;
  }

  static Future<bool> copyFileFromSourceToDestn(
      String sPath, String dPath, bool isDeleteSourceDir) async {
    try {
      File sourceFile = File(sPath);
      File destinationFile = File(dPath);

      // Create the destination directory if it doesn't exist
      if (!await destinationFile.parent.exists()) {
        await destinationFile.parent.create(recursive: true);
      }

      // If the destination file exists, delete it
      if (await destinationFile.exists()) {
        await destinationFile.delete();
      }

      // Copy the source file to the destination
      sourceFile.copy(destinationFile.path);

      // Optionally delete the source directory
      if (isDeleteSourceDir) {
        await deleteDir(Directory(sPath));
      }

      return true;
    } catch (e) {
      print("Error copying file: $e");
      return false;
    }
  }

  static Future<bool> unZipFile(File zipFile, String outputDir) async {
    Directory extractTo = Directory(outputDir);

    try {
      // Delete the output directory if it exists
      if (await extractTo.exists()) {
        await deleteDir(extractTo);
      }

      // Create the output directory if it doesn't exist
      if (!await extractTo.exists()) {
        await extractTo.create(recursive: true);
      }

      // Read the zip file
      List<int> bytes = await zipFile.readAsBytes();
      Archive archive = ZipDecoder().decodeBytes(bytes);

      // Extract the contents of the zip file to the output directory
      for (ArchiveFile file in archive) {
        String filePath = path.join(extractTo.path, file.name);

        if (file.isFile) {
          File outFile = File(filePath);
          await outFile.create(recursive: true);
          await outFile.writeAsBytes(file.content as List<int>);
        } else {
          Directory dir = Directory(filePath);
          await dir.create(recursive: true);
        }
      }

      // Delete the zip file after extraction
      await zipFile.delete();
      return true;
    } catch (e) {
      // Cleanup in case of error
      await zipFile.delete();
      if (await extractTo.exists()) {
        await deleteDir(extractTo);
      }
      return false;
    }
  }

  static Future<Directory?> getExternalFilesDir(String folderName) async {
    Directory? externalDir = await getExternalPath();
    try {
      if (folderName.isNotEmpty) {
        return Directory(path.join(externalDir.path, folderName));
      } else {
        return externalDir;
      }
    } catch (e) {}
    return null;
  }

  static Future<void> deleteDir(Directory dir) async {
    if (await dir.exists()) {
      await dir.delete(recursive: true);
    }
  }

  static Future<String> initPackageInfo() async {
    final info = await PackageInfo.fromPlatform();
    var appName = info.appName;

    return appName;
  }

  static String getSelectedOptionInABC(int value) {
    String strOption = "";
    switch (value) {
      case 1:
        strOption = "A";
        break;
      case 2:
        strOption = "B";
        break;
      case 3:
        strOption = "C";
        break;
      case 4:
        strOption = "D";
        break;
      case 5:
        strOption = "E";
        break;
      case 6:
        strOption = "F";
        break;
      case 7:
        strOption = "G";
        break;
      case 8:
        strOption = "H";
        break;
      case 9:
        strOption = "I";
        break;
      case 10:
        strOption = "J";
        break;
    }
    return strOption;
  }

  static String getSelectedOptionInPQR(int value) {
    String strOption = "";
    switch (value) {
      case 1:
        strOption = "P";
        break;
      case 2:
        strOption = "Q";
        break;
      case 3:
        strOption = "R";
        break;
      case 4:
        strOption = "S";
        break;
      case 5:
        strOption = "T";
        break;
      case 6:
        strOption = "U";
        break;
      case 7:
        strOption = "V";
        break;
      case 8:
        strOption = "W";
        break;
      case 9:
        strOption = "X";
        break;
      case 10:
        strOption = "Y";
        break;
    }
    return strOption;
  }

  static String formatFileSize(double fileSizeInBytes) {
    const int KB = 1024;
    const int MB = 1024 * KB;
    const int GB = 1024 * MB;

    if (fileSizeInBytes < KB) {
      return "$fileSizeInBytes B";
    } else if (fileSizeInBytes < MB) {
      return "${(fileSizeInBytes / KB).toStringAsFixed(2)} KB";
    } else if (fileSizeInBytes < GB) {
      return "${(fileSizeInBytes / MB).toStringAsFixed(2)} MB";
    } else {
      return "${(fileSizeInBytes / GB).toStringAsFixed(2)} GB";
    }
  }

  static String getFileSize(String filePath) {
    try {
      final file = File(filePath);
      if (file.existsSync()) {
        final bytes = file.lengthSync();
        return formatFileSizeInt(bytes);
      } else {
        return 'File not found';
      }
    } catch (e) {
      return 'Error';
    }
  }

  static String formatFileSizeInt(int bytes) {
    if (bytes < 1024) {
      return '$bytes B';
    } else if (bytes < 1024 * 1024) {
      return '${(bytes / 1024).toStringAsFixed(1)} KB';
    } else if (bytes < 1024 * 1024 * 1024) {
      return '${(bytes / (1024 * 1024)).toStringAsFixed(1)} MB';
    } else {
      return '${(bytes / (1024 * 1024 * 1024)).toStringAsFixed(1)} GB';
    }
  }
}

Future<Directory> getExternalPath() async {
  Directory? directory;

  if (Platform.isAndroid) {
    directory = await getExternalStorageDirectory();
  } else if (Platform.isIOS) {
    directory = await getApplicationDocumentsDirectory();
  }

  if (directory != null) {
    return directory;
  } else {
    throw Exception('Could not determine external path for this platform.');
  }
}

String formatDuration(int? durationInSeconds) {
  if (durationInSeconds == null) {
    return '00:00';
  }
  final minutes = durationInSeconds ~/ 60;
  final seconds = durationInSeconds % 60;
  final minutesStr = minutes.toString().padLeft(2, '0');
  final secondsStr = seconds.toString().padLeft(2, '0');
  return '$minutesStr:$secondsStr';
}

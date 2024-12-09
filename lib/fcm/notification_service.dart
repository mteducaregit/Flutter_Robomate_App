import 'dart:async';
import 'dart:io';
// import 'package:flutter_local_notifications/flutter_local_notifications.dart';
import 'package:http/http.dart' as http;
import 'package:path_provider/path_provider.dart';

class NotificationService {
  // final FlutterLocalNotificationsPlugin flutterLocalNotificationsPlugin;

  // NotificationService(this.flutterLocalNotificationsPlugin);

  Future<void> generatePictureStyleNotification(
      String title, String allMessage, String message, String imageUrl) async {
    final Bitmap = await _downloadAndSaveImage(imageUrl, 'notification_image');

    // final BigPictureStyleInformation bigPictureStyleInformation = BigPictureStyleInformation(
    //   FilePathAndroidBitmap(Bitmap),
    //   contentTitle: title,
    //   summaryText: message,
    // );

    // final AndroidNotificationDetails androidPlatformChannelSpecifics =
    // AndroidNotificationDetails(
    //   'com.mteducare.mtrobomateplus.notifications',
    //   'AppNotification',
    //   styleInformation: bigPictureStyleInformation,
    //   largeIcon: const DrawableResourceAndroidBitmap('ic_launcher_robomate.png'),
    // );

    // final NotificationDetails platformChannelSpecifics =
    // NotificationDetails(android: androidPlatformChannelSpecifics);
    // await flutterLocalNotificationsPlugin.show(
    //   0,
    //   title,
    //   message,
    //   platformChannelSpecifics,
    // );
  }

  Future<String> _downloadAndSaveImage(String url, String fileName) async {
    final Directory directory = await getApplicationDocumentsDirectory();
    final String filePath = '${directory.path}/$fileName';
    final response = await http.get(Uri.parse(url));
    final File file = File(filePath);
    await file.writeAsBytes(response.bodyBytes);
    return filePath;
  }

  Future<void> generateNotification(
      String message, String title, String deeplinkData) async {
    try {
      String icon = 'ic_notification_launcher'; // Default icon
      String largeIconPath = 'ic_launcher_robomate'; // Default large icon

      if (title.toLowerCase() == 'test') {
        icon = 'ic_notification_test';
        largeIconPath = 'ic_product_test';
      } else if (title.toLowerCase() == 'lecture') {
        icon = 'ic_notification_lecture_schedule.png';
        largeIconPath = 'ic_lecture_details';
      } else if (title.toLowerCase() == 'contentstructure') {
        icon = 'ic_notification_content_structure';
        largeIconPath = 'ic_product_content_master';
      } else if (title.toLowerCase() == 'testunlocked') {
        icon = 'ic_notification_test_activate';
        largeIconPath = 'ic_test_activation_details';
      }

      // final BigTextStyleInformation bigTextStyleInformation =
      //     BigTextStyleInformation(message);

      // final AndroidNotificationDetails androidPlatformChannelSpecifics =
      //     AndroidNotificationDetails(
      //   'com.mteducare.mtrobomateplus.notifications',
      //   'AppNotification',
      //   styleInformation: bigTextStyleInformation,
      //   importance: Importance.max,
      //   priority: Priority.high,
      //   playSound: true,
      //   largeIcon: DrawableResourceAndroidBitmap(largeIconPath),
      //   icon: icon,
      // );

      // final NotificationDetails platformChannelSpecifics = NotificationDetails(
      //   android: androidPlatformChannelSpecifics,
      //   iOS: const DarwinNotificationDetails(
      //       presentSound: true, presentAlert: true, presentBadge: true),
      // );

      /*   final launchIntent = deeplinkData.isEmpty
        ? await flutterLocalNotificationsPlugin
        .getNotificationAppLaunchDetails()
        : deeplinkData;*/

      // await flutterLocalNotificationsPlugin.show(
      //   0,
      //   title,
      //   message,
      //   platformChannelSpecifics,
      //   payload: deeplinkData.isEmpty
      //       ? 'notification_payload'
      //       : deeplinkData, // Pass deeplink data as payload if available
      // );
    } catch (e) {
      print(e.toString());
    }
  }
}

import 'dart:io';
import 'dart:typed_data';
import 'dart:ui' as ui;

import 'package:robomate/helpers/app_common.dart';
import 'package:video_player/video_player.dart';
import 'package:video_thumbnail/video_thumbnail.dart';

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
}

import 'dart:io';
import 'dart:ui' as ui;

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

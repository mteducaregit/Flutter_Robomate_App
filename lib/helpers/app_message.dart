import 'package:flutter/material.dart';
import 'package:overlay_support/overlay_support.dart';
import 'package:responsive_sizer/responsive_sizer.dart';
import 'package:webview_flutter/webview_flutter.dart';

import '../theme/themes.dart';

class AppMessage {
  static errorMessage(String message) {
    showSimpleNotification(Text(message),
        leading: const Icon(Icons.warning_amber),
        background: Colors.red,
        position: NotificationPosition.top);
  }

  static successMessage(String message) {
    showSimpleNotification(Text(message),
        leading: const Icon(Icons.check),
        background: Colors.black,
        position: NotificationPosition.top);
  }

  static webViewDialog({
    required BuildContext context,
    required String url,
    required WebViewController webViewController,
    required String? buttonName,
    bool barrierDismissible = true,
    required VoidCallback onPressedCallback,
  }) {
    showDialog(
      context: context,
      barrierDismissible: barrierDismissible,
      builder: (BuildContext context) {
        return AlertDialog(
          content: Padding(
              padding: const EdgeInsets.all(2),
              child: Column(
                mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                mainAxisSize: MainAxisSize.min,
                children: [
                  SizedBox(
                    height: 40.h,
                    child: WebViewWidget(
                      controller: webViewController
                        ..loadRequest(Uri.parse(url)),
                    ),
                  ),
                  SizedBox(
                    height: 2.h,
                  ),
                  TextButton(
                      onPressed: () async {
                        onPressedCallback();
                      },
                      child: Text(buttonName.toString(),
                          style: const PoppinsTextStyle.semiBold().size14())),
                ],
              )),
        );
      },
    );
  }

  static void showAlertDialog(
    BuildContext context, {
    required String title,
    required String content,
    String? positiveButtonText,
    String? negativeButtonText,
    Function? onPositivePressed,
    Function? onNegativePressed,
  }) {
    showDialog(
      context: context,
      builder: (BuildContext context) {
        return AlertDialog(
          title: Text(title),
          content: Text(content),
          shape:
              RoundedRectangleBorder(borderRadius: BorderRadius.circular(15)),
          actions: <Widget>[
            if (negativeButtonText != null)
              TextButton(
                onPressed: () {
                  Navigator.of(context).pop();
                  if (onNegativePressed != null) onNegativePressed();
                },
                child: Text(negativeButtonText),
              ),
            if (positiveButtonText != null)
              TextButton(
                onPressed: () {
                  Navigator.of(context).pop();
                  if (onPositivePressed != null) onPositivePressed();
                },
                child: Text(positiveButtonText),
              ),
          ],
        );
      },
    );
  }
}

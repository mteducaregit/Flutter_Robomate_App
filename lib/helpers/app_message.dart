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
}

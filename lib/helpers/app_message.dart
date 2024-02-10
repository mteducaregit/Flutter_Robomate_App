import 'dart:async';

import 'package:flutter/material.dart';
import 'package:overlay_support/overlay_support.dart';
import 'package:responsive_sizer/responsive_sizer.dart';
import 'package:robomate/helpers/app_common.dart';
import 'package:webview_flutter/webview_flutter.dart';
import 'package:flutter/services.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../bloc/home_bloc.dart';
import '../theme/themes.dart';

class AppMessage {
  static errorMessage(String message) {
    AppLogger.log(message);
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
    webViewController.setBackgroundColor(Colors.white);
    showDialog(
      context: context,
      barrierDismissible: barrierDismissible,
      builder: (BuildContext context) {
        return PopScope(
          canPop: false, // prevent back
          child: AlertDialog(
            backgroundColor: Colors.white,
            contentPadding:
                const EdgeInsets.symmetric(vertical: 10, horizontal: 10),
            surfaceTintColor: Colors.white,
            content: Column(
              mainAxisAlignment: MainAxisAlignment.spaceEvenly,
              mainAxisSize: MainAxisSize.min,
              children: [
                SizedBox(
                  height: 40.h,
                  width: double.maxFinite,
                  child: WebViewWidget(
                    controller: webViewController..loadRequest(Uri.parse(url)),
                  ),
                ),
                SizedBox(
                  height: 1.h,
                ),
                TextButton(
                    onPressed: () async {
                      Navigator.pop(context);
                      onPressedCallback();
                    },
                    child: Text(buttonName.toString(),
                        style: const PoppinsTextStyle.semiBold().size14())),
              ],
            ),
          ),
        );
      },
    );
  }

  static void showAlertDialog(
    BuildContext context, {
    required String title,
    required String content,
    required String positiveButtonText,
    String? negativeButtonText,
    Function? onPositivePressed,
    Function? onNegativePressed,
  }) {
    showDialog(
      context: context,
      barrierDismissible: false,
      builder: (BuildContext context) {
        return PopScope(
          canPop: false, // prevent back
          child: AlertDialog(
            surfaceTintColor: Colors.white,
            backgroundColor: Colors.white,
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
              TextButton(
                onPressed: () {
                  Navigator.of(context).pop();
                  if (onPositivePressed != null) onPositivePressed();
                },
                child: Text(positiveButtonText),
              ),
            ],
          ),
        );
      },
    );
  }

  static void showSingleButtonWithIconAlertDialog(
    BuildContext context, {
    required String title,
    required String content,
    required String iconText,
    String? buttonText,
    Function? onPositivePressed,
  }) {
    showDialog(
      context: context,
      builder: (BuildContext context) {
        return PopScope(
          child: AlertDialog(
            surfaceTintColor: Colors.white,
            backgroundColor: Colors.white,
            icon: Center(
              child: Text(
                iconText,
                style: TextStyle(fontFamily: 'Robo', fontSize: 50),
              ),
            ),
            title: Text(title),
            content: Text(content),
            shape:
                RoundedRectangleBorder(borderRadius: BorderRadius.circular(15)),
            actions: <Widget>[
              if (buttonText != null)
                TextButton(
                  onPressed: () {
                    Navigator.of(context).pop();
                    if (onPositivePressed != null) onPositivePressed();
                  },
                  child: Text(
                    buttonText,
                    style: PoppinsTextStyle.medium(color: Colors.greenAccent)
                        .size14(),
                  ),
                ),
            ],
          ),
        );
      },
    );
  }

  static void showMySubscriptionAlertDialog(
    BuildContext context, {
    required String title,
    required String? content1,
    required String? content2,
    String? content3,
    required String iconText,
    String? buttonText,
    Function? onPositivePressed,
  }) {
    showDialog(
      context: context,
      builder: (BuildContext context) {
        return Dialog(
          shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(20.0)), //this right here
          child: Container(
            height: 250,
            padding: EdgeInsets.all(10),
            child: Column(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                  children: [
                    Text(
                      title,
                      style: PoppinsTextStyle.medium().size18(),
                    ),
                    Spacer(),
                    InkWell(
                      onTap: () {
                        Navigator.pop(context);
                      },
                      child: Text(
                        iconText,
                        style: TextStyle(fontFamily: 'Robo', fontSize: 20),
                      ),
                    )
                  ],
                ),
                Text(
                  content1 ?? "",
                  style: PoppinsTextStyle.medium().size16(),
                ),
                Text(
                  content2 ?? "",
                  style: PoppinsTextStyle.medium().size16(),
                ),
                content3 != null
                    ? Text(
                        content3,
                        style: PoppinsTextStyle.medium().size16(),
                      )
                    : SizedBox(height: 0),
                Center(
                  child: MaterialButton(
                      minWidth: 150,
                      height: 50,
                      onPressed: () {
                        Navigator.of(context).pop();
                        if (onPositivePressed != null) onPositivePressed();
                      },
                      child: Text(
                        buttonText!,
                        style: TextStyle(color: Colors.white),
                      ),
                      color: Colors.green),
                )
              ],
            ),
          ),
        );
      },
    );
  }
}

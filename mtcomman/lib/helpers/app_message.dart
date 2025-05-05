import 'package:calendar_date_picker2/calendar_date_picker2.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_spinkit/flutter_spinkit.dart';
import 'package:mtcomman/helpers/widgets/information_dialog.dart';
import 'package:overlay_support/overlay_support.dart';
import 'package:mtcomman/helpers/app_common.dart';
import 'package:mtcomman/helpers/widgets/app_textfield.dart';
import 'package:mtcomman/helpers/widgets/checkBox.dart';
import 'package:mtcomman/models/VNoteModel.dart';
import 'package:mtcomman/utils/enums/state_types.dart';
import 'package:sprintf/sprintf.dart';
import 'package:webview_flutter/webview_flutter.dart';


class AppMessage {
  static errorMessage(String message) {
    // AppLogger.log(message);
    showSimpleNotification(Text(message),
        leading: const Icon(Icons.warning_amber),
        background: Colors.red,
        position: NotificationPosition.top);
  }

  static successMessage(String message) {
    showSimpleNotification(Text(message),
        leading: const Icon(Icons.check),
        background: Colors.green,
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
                style: const TextStyle(fontFamily: 'Robo', fontSize: 50),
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
                    style:
                        const PoppinsTextStyle.medium(color: Colors.greenAccent)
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
            padding: const EdgeInsets.all(10),
            child: SingleChildScrollView(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                    children: [
                      Text(
                        title,
                        style: const PoppinsTextStyle.medium().size18(),
                      ),
                      const Spacer(),
                      InkWell(
                        onTap: () {
                          Navigator.pop(context);
                        },
                        child: Text(
                          iconText,
                          style:
                              const TextStyle(fontFamily: 'Robo', fontSize: 20),
                        ),
                      )
                    ],
                  ),
                  Text(
                    content1 ?? "",
                    style: const PoppinsTextStyle.medium().size16(),
                  ),
                  Text(
                    content2 ?? "",
                    style: const PoppinsTextStyle.medium().size16(),
                  ),
                  content3 != null
                      ? Text(
                          content3,
                          style: const PoppinsTextStyle.medium().size16(),
                        )
                      : const SizedBox(height: 0),
                  Center(
                    child: MaterialButton(
                        minWidth: 150,
                        height: 50,
                        onPressed: () {
                          Navigator.of(context).pop();
                          if (onPositivePressed != null) onPositivePressed();
                        },
                        color: Colors.green,
                        child: Text(
                          buttonText!,
                          style: const TextStyle(color: Colors.white),
                        )),
                  )
                ],
              ),
            ),
          ),
        );
      },
    );
  }

  static void showTimePicker(BuildContext context,
      {required initValue,
      required config,
      required Function(List<DateTime?> dates) valueChanged}) {
    showDialog(
        context: context,
        builder: (BuildContext context) {
          return Dialog(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                CalendarDatePicker2WithActionButtons(
                  config: config,
                  value: initValue,
                  onValueChanged: (dates) {
                    valueChanged(dates);
                  },
                  onOkTapped: () {
                    Navigator.pop(context);
                  },
                  onCancelTapped: () {
                    Navigator.pop(context);
                  },
                ),
              ],
            ),
          );
        });
  }







  static Future<void> showInformationDialog(
      String? info, BuildContext context) async {
    await showDialog(
        context: context,
        barrierDismissible: false,
        builder: (BuildContext context) {
          return InformationDialog(info: info);
        });
  }

  static showSDCardAlert(BuildContext context, String appName,
      Function? onlinePressed, Function? sdCartPressed) async {
    return await showDialog(
        context: context,
        builder: (BuildContext context) {
          return PopScope(
              child: AlertDialog(
                  surfaceTintColor: Colors.white,
                  backgroundColor: Colors.white,
                  content: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          const Text('Message',
                              style: PoppinsTextStyle.medium(
                                  fontSize: 12, color: Colors.black54)),
                          GestureDetector(
                            onTap: () {
                              Navigator.pop(context);
                            },
                            child: Container(
                              width: 40.0,
                              height: 40.0,
                              alignment: Alignment.center,
                              child: const Text(
                                'X',
                                style: TextStyle(
                                  color: Colors.black,
                                  fontSize: 20.0, // Adjust text size as needed
                                ),
                              ),
                            ),
                          ),
                        ],
                      ),
                      SizedBox(height: 16.0), // Adjust spacing as needed
                      Text(
                          '${appName} is unable to locate the SDcard. Please ensure R+ SDCard is inserted in the device.\nSelect an apropriate action to continue.',
                          style: PoppinsTextStyle.medium(
                              fontSize: 12, color: Colors.black87)),
                      SizedBox(height: 16.0), // Adjust spacing as needed
                      Column(
                        mainAxisAlignment: MainAxisAlignment.end,
                        crossAxisAlignment: CrossAxisAlignment.end,
                        children: [
                          TextButton(
                            onPressed: () {
                              if (onlinePressed != null) onlinePressed();
                            },
                            child: Text('Go Online',
                                style: PoppinsTextStyle.medium(
                                    fontSize: 14,
                                    color: HexColor.fromHex("#E68E24"))),
                          ),
                          SizedBox(
                              width:
                                  16.0), // Adjust spacing between buttons as needed
                          TextButton(
                            onPressed: () async {
                              if (sdCartPressed != null) sdCartPressed();
                            },
                            child: Text(
                                'Browse & Locate "sdcardloc.txt" in SDCard',
                                style: PoppinsTextStyle.medium(
                                    fontSize: 14,
                                    color: HexColor.fromHex("#E68E24"))),
                          ),
                        ],
                      ),
                    ],
                  )));
        });
  }

  static showSDCardAlertWithOutCancel(BuildContext context, String appName,
      Function? onlinePressed, Function? sdCartPressed) async {
    return await showDialog(
      context: context,
      builder: (BuildContext context) {
        return PopScope(
          child: AlertDialog(
            surfaceTintColor: Colors.white,
            backgroundColor: Colors.white,
            content: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              mainAxisSize: MainAxisSize.min,
              children: [
                const Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Text('Message',
                        style: PoppinsTextStyle.medium(
                            fontSize: 12, color: Colors.black54)),
                  ],
                ),
                const SizedBox(height: 16.0), // Adjust spacing as needed
                Text(
                  '$appName is unable to locate the SDcard. Please ensure R+ SDCard is inserted in the device.\nSelect an apropriate action to continue.',
                  style: const PoppinsTextStyle.medium(
                      fontSize: 12, color: Colors.black87),
                ),
                const SizedBox(height: 16.0), // Adjust spacing as needed
                Column(
                  mainAxisAlignment: MainAxisAlignment.end,
                  crossAxisAlignment: CrossAxisAlignment.end,
                  children: [
                    TextButton(
                      onPressed: () {
                        if (onlinePressed != null) onlinePressed();
                      },
                      child: Text(
                        'Go Online',
                        style: PoppinsTextStyle.medium(
                          fontSize: 14,
                          color: HexColor.fromHex("#E68E24"),
                        ),
                      ),
                    ),
                    const SizedBox(
                        width:
                            16.0), // Adjust spacing between buttons as needed
                    TextButton(
                      onPressed: () async {
                        if (sdCartPressed != null) sdCartPressed();
                      },
                      child: Text(
                        'Browse & Locate "sdcardloc.txt" in SDCard',
                        style: PoppinsTextStyle.medium(
                          fontSize: 14,
                          color: HexColor.fromHex("#E68E24"),
                        ),
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
        );
      },
    );
  }

  static Future showAlert(
      {required BuildContext context, String? message, StateType? stateType}) {
    IconData? showIcon;
    Color iconColor = Colors.black;
    if (stateType == StateType.success) {
      showIcon = Icons.check_circle_outline_outlined;
      iconColor = Colors.green;
    } else if (stateType == StateType.warning) {
      showIcon = Icons.warning_amber_outlined;
      iconColor = Colors.orange;
    } else {
      showIcon = Icons.clear_rounded;
      iconColor = Colors.red;
    }
    return showDialog(
      barrierDismissible: true,
      context: context,
      builder: (BuildContext context) {
        return AlertDialog(
          elevation: 10,
          icon: (showIcon != null)
              ? Icon(showIcon, size: 80, color: iconColor)
              : SpinKitCircle(
                  color: Colors.amber.shade700,
                ),
          title: (message != null) ? Text(message) : null,
          titleTextStyle: Theme.of(context).textTheme.bodyLarge,
          actionsAlignment: MainAxisAlignment.center,
          actions: (stateType != StateType.loader)
              ? [
                  ElevatedButton(
                    style: const ButtonStyle(
                      backgroundColor: WidgetStatePropertyAll(Colors.black),
                    ),
                    child: const Text(
                      "OK",
                      style: TextStyle(color: Colors.white),
                    ),
                    onPressed: () {
                      Navigator.pop(context);
                    },
                  ),
                ]
              : null,
        );
      },
    );
  }

  static void showResumeDialog(
      BuildContext context,
      String answered,
      String unanswered,
      String timeRemaining,
      bool startButtonISVisible,
      Function resume,
      Function start) {
    showDialog(
      context: context,
      builder: (BuildContext context) {
        return PopScope(
          child: AlertDialog(
            contentPadding: EdgeInsets.all(16),
            content: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  "You can resume unsubmitted test.",
                  style: PoppinsTextStyle.bold(),
                ),
                SizedBox(height: 16),
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Text("Answered",
                        style: PoppinsTextStyle.medium(color: Colors.green)),
                    Text(answered,
                        style: PoppinsTextStyle.medium(color: Colors.green)),
                  ],
                ),
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Text("Un Answered",
                        style: PoppinsTextStyle.medium(color: Colors.red)),
                    Text(unanswered,
                        style: PoppinsTextStyle.medium(color: Colors.red)),
                  ],
                ),
                SizedBox(height: 16),
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Text("Time Remaining", style: PoppinsTextStyle.medium()),
                    Text(timeRemaining, style: PoppinsTextStyle.medium()),
                  ],
                ),
                SizedBox(height: 16),
                Text(
                    "Once you start New Test, you will not be able to attempt unsubmitted tests.",
                    style: PoppinsTextStyle.medium(color: Colors.blue)),
              ],
            ),
            actions: [
              TextButton(
                onPressed: () {
                  Navigator.pop(context);
                  resume();
                },
                child: const Text("Resume", style: PoppinsTextStyle.medium()),
              ),
              if (startButtonISVisible == true)
                TextButton(
                  onPressed: () {
                    Navigator.pop(context);
                    start();
                  },
                  child: const Text("Start Over",
                      style: PoppinsTextStyle.medium(color: Colors.green)),
                ),
            ],
          ),
        );
      },
    );
  }

  static void showTransactionSuccessDialog(
      BuildContext context, String? message) {
    WidgetsBinding.instance.addPostFrameCallback((_) {
      showGeneralDialog(
        context: context,
        barrierDismissible: false,
        barrierColor: Colors.black54,
        transitionDuration: const Duration(milliseconds: 200),
        pageBuilder: (BuildContext buildContext, Animation<double> animation,
            Animation<double> secondaryAnimation) {
          return PopScope(
            canPop: false,
            child: Align(
              alignment: Alignment.center,
              child: Material(
                type: MaterialType.card,
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(12.0),
                ),
                child: Padding(
                  padding: const EdgeInsets.all(24.0),
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    children: <Widget>[
                      const Icon(
                        Icons.check_circle_outline,
                        size: 64,
                        color: Colors.green,
                      ),
                      const SizedBox(height: 16),
                      const Text(
                        "Your request has been submitted successfully.",
                        textAlign: TextAlign.center,
                        style: TextStyle(color: Colors.black87, fontSize: 16),
                      ),
                      const SizedBox(height: 8),
                      const Text(
                        "We'll send you a confirmation email shortly.",
                        textAlign: TextAlign.center,
                        style: TextStyle(color: Colors.black54, fontSize: 14),
                      ),
                      const SizedBox(height: 8),
                      Text(
                        "For your reference, your transaction ID is ${message ?? ''}",
                        textAlign: TextAlign.center,
                        style: const TextStyle(color: Colors.black54, fontSize: 14),
                      ),
                      const SizedBox(height: 24),
                      SizedBox(
                        width: 100,
                        child: TextButton(
                          onPressed: () {
                            if (context.mounted && Navigator.canPop(context)) {
                              Navigator.of(context).pop();
                            }
                          },
                          style: TextButton.styleFrom(
                            foregroundColor: Colors.black,
                            backgroundColor: Colors.transparent,
                          ),
                          child: const Text("OK", style: TextStyle(fontSize: 16)),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ),
          );
        },
        transitionBuilder: (context, animation, secondaryAnimation, child) {
          return ScaleTransition(
            scale: CurvedAnimation(
              parent: animation,
              curve: Curves.easeOutBack,
            ),
            child: child,
          );
        },
      );
    });
  }


  static void showTransactionFailerDialog(BuildContext context) {
    WidgetsBinding.instance.addPostFrameCallback((_) {
    showGeneralDialog(
      context: context,
      barrierDismissible: false,
      barrierColor: Colors.black54,
      transitionDuration: const Duration(milliseconds: 200),
      pageBuilder: (BuildContext buildContext, Animation<double> animation,
          Animation<double> secondaryAnimation) {
        return Column(
          mainAxisSize: MainAxisSize.min,
          mainAxisAlignment: MainAxisAlignment.center,
          children: <Widget>[
            // Error icon
            const Image(
              image: AssetImage('assets/images/payement_failer.png'),
              width: 48.0,
              height: 48.0,
              semanticLabel: 'payment failer icon',
            ),
            const SizedBox(height: 16.0),

            // Payment Declined Message
            Text(
              'Sorry your payment has been declined.',
              style: PoppinsTextStyle.medium(color: Colors.black54).size16(),
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: 8.0),

            // Error message description
            Text(
              'Due to some error has occurred.\nPlease try again in some time.',
              style: PoppinsTextStyle.regular(color: Colors.black54).size14(),
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: 24.0),

            // Buttons
            Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: <Widget>[
                // Cancel button
                TextButton(
                  onPressed: () {
                    if (context.mounted && Navigator.canPop(context)) {
                      Navigator.of(context).pop();
                    }
                  },
                  style: TextButton.styleFrom(
                    foregroundColor: Colors.black,
                  ),
                  child: const Text('Cancel'),
                ),
                const SizedBox(width: 16.0),

                // Try Again button
                ElevatedButton(
                  onPressed: () {
                    if (context.mounted && Navigator.canPop(context)) {
                      Navigator.of(context).pop();
                    }

                  },
                  style: ElevatedButton.styleFrom(
                    backgroundColor: Colors.red,
                    foregroundColor: Colors.white,
                  ),
                  child: const Text('Try Again'),
                ),
              ],
            ),
          ],
        );
      },
      transitionBuilder: (context, animation, secondaryAnimation, child) {
        return ScaleTransition(
          scale: CurvedAnimation(
            parent: animation,
            curve: Curves.easeOutBack,
          ),
          child: child,
        );
      },
    );
    });
  }
}

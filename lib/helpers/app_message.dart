import 'package:flutter/material.dart';
import 'package:overlay_support/overlay_support.dart';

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
}

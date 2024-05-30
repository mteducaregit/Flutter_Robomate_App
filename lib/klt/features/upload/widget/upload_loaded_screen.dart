import 'package:flutter/cupertino.dart';
import 'package:webview_flutter/webview_flutter.dart';

class UploadLoadedScreen extends StatelessWidget {
  final WebViewController controller;

  const UploadLoadedScreen({super.key, required this.controller});

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: double.maxFinite,
      height: double.maxFinite,
      child: WebViewWidget(controller: controller),
    );
  }
}

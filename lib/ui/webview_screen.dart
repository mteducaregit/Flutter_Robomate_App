import 'package:flutter/services.dart';
import 'package:webview_flutter/webview_flutter.dart';

import '../../helpers/app_common.dart';

class WebViewScreen extends StatefulWidget {
  const WebViewScreen({super.key});

  @override
  State<WebViewScreen> createState() => _WebViewState();
}

class _WebViewState extends State<WebViewScreen> {
  WebViewController webViewController = WebViewController();

  @override
  void initState() {

    webViewController.enableZoom(false);
    webViewController.setJavaScriptMode(JavaScriptMode.unrestricted);
    webViewController.addJavaScriptChannel("Android",
        onMessageReceived: (JavaScriptMessage message) {
            print('Message received from JavaScript: ${message.message}');
        });
    SystemChrome.setSystemUIOverlayStyle(
        const SystemUiOverlayStyle(statusBarColor: Colors.red));
    super.initState();
  }

  @override
  Widget build(BuildContext context) {
    final arg = context.arguments as Map;
    return Scaffold(
        appBar: AppBar(
          shadowColor: Colors.red,
          elevation: 0,
          backgroundColor: Colors.red,
          leading: IconButton(
            icon: const Icon(Icons.arrow_back_ios_new, color: Colors.white),
            onPressed: () => Navigator.of(context).pop(),
          ),
          title: Text(
            arg['title'] ?? "",
            style:
                const PoppinsTextStyle.semiBold(color: Colors.white).size16(),
          ),
        ),
        body: WebViewWidget(
          controller: webViewController
            ..loadRequest(Uri.parse(arg['url'] ?? "")),
        ));
  }
}

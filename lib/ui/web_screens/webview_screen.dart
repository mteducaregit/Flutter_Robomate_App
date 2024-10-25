import 'package:flutter/services.dart';
import 'package:webview_flutter/webview_flutter.dart';

import '../../helpers/app_common.dart';

class WebViewScreen extends StatefulWidget {
  const WebViewScreen({super.key});

  @override
  State<WebViewScreen> createState() => _WebViewState();
}

class _WebViewState extends State<WebViewScreen> {
 late   WebViewController webViewController ;

  @override
  void initState() {
    SystemChrome.setSystemUIOverlayStyle(
        const SystemUiOverlayStyle(statusBarColor: Colors.red));
    webViewController = WebViewController()
      ..setJavaScriptMode(JavaScriptMode.unrestricted)
      ..setBackgroundColor(Colors.white);
    webViewController.enableZoom(true);
    super.initState();
  }

  @override
  Widget build(BuildContext context) {
    final arg = context.arguments as Map;
    return Scaffold(
        appBar: AppBar(
          shadowColor: Colors.red,
          elevation: 0,
          backgroundColor: Colors.redAccent[700],
          leading: IconButton(
            icon: const Icon(Icons.arrow_back_ios_new, color: Colors.white),
            onPressed: () => Navigator.of(context).pop(),
          ),
          title: Text(
            arg['title'] ?? "",
            style:
                const PoppinsTextStyle.semiBold(color: Colors.white).size17(),
          ),
        ),
        body: WebViewWidget(
          controller: webViewController
            ..loadRequest(Uri.parse(arg['url'] ?? "")),
        ));
  }
}

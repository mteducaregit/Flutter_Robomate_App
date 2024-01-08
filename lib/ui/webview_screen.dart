import 'package:flutter/services.dart';
import 'package:webview_flutter/webview_flutter.dart';

import '../helpers/app_common.dart';

class WebViewScreen extends StatefulWidget {
  WebViewScreen({super.key});
  String? webUrl = null;
  String? title = null;
  @override
  State<WebViewScreen> createState() => _WebViewState();
}

class _WebViewState extends State<WebViewScreen> {
  WebViewController webViewController = WebViewController();
  @override
  void initState() {
    webViewController.enableZoom(false);
    print(widget.webUrl.toString());
    super.initState();
  }

  @override
  Widget build(BuildContext context) {
    SystemChrome.setSystemUIOverlayStyle(
        SystemUiOverlayStyle(statusBarColor: Colors.red));
    final arg = ModalRoute.of(context)!.settings.arguments as Map;
    widget.webUrl = arg['url'];
    widget.title = arg['title'];
    return Scaffold(
        appBar: AppBar(
          shadowColor: Colors.red,
          elevation: 0,
          backgroundColor: Colors.red,
          leading: IconButton(
            icon: const Icon(Icons.arrow_back_ios_new, color: Colors.black),
            onPressed: () => Navigator.of(context).pop(),
          ),
          title: Text(
            widget.title ?? "",
            /*   style: TextStyle(
              color: Colors.black38,
              fontStyle: PoppinsTextStyle.semiBold().fontStyle,
              fontSize: PoppinsTextStyle().fontSize,
            ),*/
            style: PoppinsTextStyle.semiBold().size14(),
          ),
        ),
        body: WebViewWidget(
          controller: webViewController
            ..loadRequest(Uri.parse(widget.webUrl ?? "")),
        ));
  }
}

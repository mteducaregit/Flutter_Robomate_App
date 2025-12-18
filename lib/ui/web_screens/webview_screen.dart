import 'package:flutter/services.dart';
import 'package:webview_flutter/webview_flutter.dart';

import 'package:mtcomman/helpers/app_common.dart';

class WebViewScreen extends StatefulWidget {
   WebViewScreen({super.key});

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
      ..setBackgroundColor(Colors.white)
    ..setNavigationDelegate(
    NavigationDelegate(
        onProgress:(_)=>
        {
          webViewController.runJavaScript("document.body.style.zoom = '2.5';"),

        },
    onPageStarted: (_) =>
    {
      AppLogger.log("onPageStarted"),
      webViewController.runJavaScript("document.body.style.zoom = '2.5';"),
      hideLoader(context)
    },
    onWebResourceError: (_) =>
        {
    AppLogger.log("onWebResourceError"),
          webViewController.runJavaScript("document.body.style.zoom = '2.5';"),

          hideLoader(context)
        },
    ),
    );
    webViewController.enableZoom(true);
    super.initState();
  }

  @override
  Widget build(BuildContext context) {
    final arg = context.arguments as Map;
    if (arg['isFile'] ==true) {
      webViewController.loadHtmlString(arg['url']??"");
    } else if (arg['isFile'] ==false) {
      webViewController.loadRequest(Uri.parse(arg['url']??""));
    }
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
        body: WebViewWidget(controller: webViewController));
  }
}

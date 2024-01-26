import 'package:flutter/services.dart';
import 'package:webview_flutter/webview_flutter.dart';

import '../../helpers/app_common.dart';


class AppStoreScreen extends StatefulWidget {
  const AppStoreScreen({super.key});

  @override
  State<AppStoreScreen> createState() => _AppStoreState();
}

class _AppStoreState extends State<AppStoreScreen> {
  WebViewController webViewController = WebViewController();

  @override
  void initState() {
    setupWebController();
    SystemChrome.setSystemUIOverlayStyle(
        const SystemUiOverlayStyle(statusBarColor: Colors.red));
    super.initState();
  }

  @override
  Widget build(BuildContext context) {
    final arg = context.arguments as Map;
    return SafeArea(
      child: Scaffold(
          body: WebViewWidget(
            controller: webViewController..loadRequest(Uri.parse(arg['url'] ?? "")),
          )),
    );
  }

  setupWebController() {
    webViewController.enableZoom(false);
    webViewController.setJavaScriptMode(JavaScriptMode.unrestricted);

    webViewController.setNavigationDelegate(
      NavigationDelegate(
        onPageStarted: (String url) {
          showLoader(context);
        },
        onProgress: (int progress) {
          hideLoader(context);
        },
        onPageFinished: (String url) {
          hideLoader(context);
        },
        onWebResourceError: (WebResourceError error) {
          hideLoader(context);
        },
      ),
    );
  }
}

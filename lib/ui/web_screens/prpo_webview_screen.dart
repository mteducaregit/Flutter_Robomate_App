import 'package:flutter/services.dart';
import 'package:webview_flutter/webview_flutter.dart';

import 'package:mtcomman/helpers/app_common.dart';

class PrPoWebViewScreen extends StatefulWidget {
  const PrPoWebViewScreen({super.key});

  @override
  State<PrPoWebViewScreen> createState() => _PrPoWebViewState();
}

class _PrPoWebViewState extends State<PrPoWebViewScreen> {
 late   WebViewController webViewController ;

  @override
  void initState() {
    SystemChrome.setSystemUIOverlayStyle(
        const SystemUiOverlayStyle(statusBarColor: Colors.red));
    webViewController = WebViewController()
      ..setJavaScriptMode(JavaScriptMode.unrestricted)
      ..setNavigationDelegate(
        NavigationDelegate(
          onPageStarted: (_) =>
          {
            webViewController.runJavaScript("document.body.style.zoom = '2.5';")
          },
          onWebResourceError: (_) => hideLoader(context),
        ),
      )
      ..setBackgroundColor(Colors.white);
    webViewController.enableZoom(true);

    super.initState();
  }

  @override
  Widget build(BuildContext context) {
    final arg = context.arguments as Map;
    return Scaffold(
        body: Column(
          children: [
            Container(
              height: 80,
              width: 100.w,
              color:  Colors.red,
              padding: EdgeInsets.all(10),
              child:   Align(
                alignment: Alignment.bottomLeft,
                child: Text(
                  arg['title'] ?? "",
                  style:
                  const PoppinsTextStyle.medium(color: Colors.white).size16(),
                ),
              ),
            ),Expanded(
          child: Stack(
              children: [
                WebViewWidget(
                  controller: webViewController
                    ..loadRequest(Uri.parse(arg['url'] ?? "")),
                ),

                Align(
                  alignment: Alignment.bottomCenter,
                  child: Padding(
                    padding: const EdgeInsets.all(16.0), // Add some padding to avoid edge clipping
                    child: ElevatedButton(
                      onPressed: () => Navigator.of(context).pop(),
                      style: ElevatedButton.styleFrom(
                        backgroundColor: Colors.red, // Button background color set to red
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(35), // Rounded corners
                        ),
                        padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 12),
                      ),
                      child: const Text(
                        "Accept Terms and\n Conditions",
                        textAlign: TextAlign.center,
                          style: PoppinsTextStyle.light(color: Colors.white,fontSize: 12)
                      ),
                    ),
                  ),
                ),
              ],
            )),
          ],
        ));
  }
}

import 'package:flutter/material.dart';
import 'package:flutter_widget_from_html/flutter_widget_from_html.dart';
import 'package:webview_flutter/webview_flutter.dart';

import 'package:mtcomman/theme/themes.dart';

class KTDynamicPromptDialog extends StatefulWidget {
  final String content;
  final String btnText;
  final VoidCallback onClick;

  const KTDynamicPromptDialog(
      {super.key,
      required this.content,
      required this.onClick,
      required this.btnText});

  @override
  State<KTDynamicPromptDialog> createState() => _KTDynamicPromptDialogState();
}

class _KTDynamicPromptDialogState extends State<KTDynamicPromptDialog> {
  late  WebViewController _controller;
   @override
  void initState() {
     _controller=WebViewController()
     ..setBackgroundColor(Colors.white)
     ..setJavaScriptMode(JavaScriptMode.unrestricted)
     ..addJavaScriptChannel(
     'Flutter',
     onMessageReceived: (JavaScriptMessage message) {
     },
     )
     ..setNavigationDelegate(
     NavigationDelegate(
     onPageFinished: (String url) {},
     ),
     );
     _controller.loadHtmlString(widget.content);

     super.initState();
  }
  @override
  Widget build(BuildContext context) {
    return AlertDialog(
        content:
        Container(
          height: 500,
          width:500,
          child: Column(children: [
            Container(
                height: 450,
                child: WebViewWidget(controller: _controller)),
            TextButton(
                onPressed: widget.onClick,
                child: Text(widget.btnText,
                    style: const PoppinsTextStyle.medium().size16().copyWith(
                      color: Colors.black,
                    )))
          ]),
        )
       );
  }
}

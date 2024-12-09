import 'dart:io';

import 'package:flutter/src/widgets/framework.dart';
import 'package:path_provider/path_provider.dart';
import 'package:robomate/utils/utils.dart';
import 'package:webview_flutter/webview_flutter.dart';

import '../../helpers/app_common.dart';
import '../../utils/html_datas.dart';
import '../base/base_page.dart';

class InformationDialog extends BasePage {
  String? info;
  InformationDialog({super.key, required this.info});

  @override
  State<InformationDialog> createState() => _InformationDialogState();
}

class _InformationDialogState extends BaseState<InformationDialog> {
  final WebViewController _webViewController = WebViewController();

  String stringData = "";
  @override
  void initState() {
    bool isScreenTypeMobile =
        context.deviceType() == ScreenType.mobile ? true : false;
    stringData = HTMLDatas.loadInfo(widget.info ?? "", isScreenTypeMobile);
    HTMLDatas.createTestHtmlFile(stringData, "dynInfo.html");
    _loadWebViewContent(stringData, _webViewController);
    super.initState();
  }

  @override
  Widget build(BuildContext context) {
    return PopScope(
        canPop: false, // prevent back
        child: AlertDialog(
          backgroundColor: Colors.white,
          contentPadding:
              const EdgeInsets.symmetric(vertical: 10, horizontal: 10),
          surfaceTintColor: Colors.white,
          content: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Align(
                alignment: Alignment.centerRight,
                child: InkWell(
                    onTap: () {
                      Navigator.pop(context);
                    },
                    child: const Text(
                      "x",
                      style: TextStyle(fontFamily: "Robo", fontSize: 25),
                    )),
              ),
              SizedBox(
                height: 40.h,
                width: double.maxFinite,
                child: WebViewWidget(controller: _webViewController),
              ),
            ],
          ),
        ));
  }

  Future<void> _loadWebViewContent(
      String content, WebViewController webViewController) async {
    if (Platform.isAndroid) {
      final directory = await getExternalPath();
      final filePath = '$directory/TEST/dynInfo.html';
      await webViewController.loadFile('file://$filePath');
    } else {
      await webViewController.loadHtmlString(content);
    }
  }
}

import 'package:flutter/cupertino.dart';
import 'package:webview_flutter/webview_flutter.dart';

import '../../../../helpers/app_common.dart';

class UploadLoadedScreen extends StatelessWidget {
  final WebViewController controller;
final String? freeSpace;
  final String? diskSpace;

  const UploadLoadedScreen({super.key, required this.controller ,required this.freeSpace,required this. diskSpace });

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: double.maxFinite,
      height: double.maxFinite,
      child: Column(
        children: [
       Expanded(child: WebViewWidget(controller: controller)),
          _build()
        ],
      ),
    );
  }
  Widget _build() {
    return  Container(
      color: Colors.grey[200],
      padding: EdgeInsets.symmetric(horizontal: 8, vertical: 8),
      child: Row(
        children: [
         Text("Upload",style: const PoppinsTextStyle.bold().size12()),
          const SizedBox(width: 8),
          Expanded(
            child: Text(
              'Total Usable Space: ${diskSpace} GB\nFree Space: ${freeSpace} GB',
              style: TextStyle(fontSize: 12, color: Colors.black87),
            ),
          ),
          const Spacer(),
          Icon(Icons.settings, color: Colors.grey),
        ],
      ),
    );
  }

}

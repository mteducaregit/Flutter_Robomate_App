import 'dart:async';
import 'package:animate_do/animate_do.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:robomate/helpers/app_common.dart';
import 'package:robomate/utils/session_manager.dart';
import 'package:webview_flutter/webview_flutter.dart';
import '../../bloc/home_bloc.dart';
import '../../models/live_stats_model.dart';

class GamificationScreen extends BasePage {
  const GamificationScreen({Key? key}) : super(key: key);

  @override
  State<GamificationScreen> createState() => _LiveStatusScreenState();
}

class _LiveStatusScreenState extends BaseState<GamificationScreen> {
  WebViewController webViewController = WebViewController();

  String url =
      "http://roboassess.robomateplus.com/Student/RewardPoint?uc=${SessionManager.instance.userModel.userCode}&pd=${SessionManager.instance.selectedProduct?.productCode}&type=m";

  @override
  void initState() {
    AppLogger.log("initState :");
    setupWebController();
    super.initState();
  }

  @override
  void dispose() {
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    AppLogger.log("url: ===>  ${url}");
    return Container(
      height: 50.h,
      child: WebViewWidget(
        controller: webViewController..loadRequest(Uri.parse(url)),
      ),
    );
  }

  setupWebController() {
    webViewController.enableZoom(false);
  }
}

import 'dart:async';
import 'dart:io';

import 'package:connectivity_plus/connectivity_plus.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:mtcomman/helpers/app_logger.dart';
import '../../storage/app_shared_pref.dart';

abstract class BasePage extends StatefulWidget {
  const BasePage({super.key});
}

abstract class BaseState<Page extends BasePage> extends State<Page> {
  AppSharedPref pref = AppSharedPref.instance;
  final Connectivity _connectivity = Connectivity();

  late StreamSubscription<List<ConnectivityResult>> _connectivitySubscription;

  /// the internet connectivity status
  bool isConnectionAvailable = true;

  @override
  void initState() {
    super.initState();
    initConnectivity();
    _connectivitySubscription = _connectivity.onConnectivityChanged.listen(
          (List<ConnectivityResult> results) async {
        bool isConnected = results.contains(ConnectivityResult.mobile) ||
            results.contains(ConnectivityResult.wifi) ||
            results.contains(ConnectivityResult.ethernet);

        // Additional network check (optional)
        if (isConnected) {
          isConnected = await _updateConnectionStatus();
        }

        setState(() {
          isConnectionAvailable = isConnected;
        });
      },
    );
  }

  @override
  void dispose() {
    _connectivitySubscription.cancel();
    super.dispose();
  }

  bool isEmpty(String? str) {
    return str == null || str.isEmpty;
  }

  Future<bool> _updateConnectionStatus() async {
    try {
      final List<InternetAddress> result =
          await InternetAddress.lookup('google.com');
      if (result.isNotEmpty && result[0].rawAddress.isNotEmpty) {
        return true;
      }
    } on SocketException catch (_) {
      return false;
    }
    return false;
  }

  /// initialize connectivity checking
  /// Platform messages are asynchronous, so we initialize in an async method.
  Future<void> initConnectivity() async {
    // Platform messages may fail, so we use a try/catch PlatformException.
    try {
      await _connectivity.checkConnectivity();
    } on PlatformException catch (e) {
      AppLogger.error(e.toString());
    }

    // If the widget was removed from the tree while the asynchronous platform
    // message was in flight, we want to discard the reply rather than calling
    // setState to update our non-existent appearance.
    if (!mounted) {
      return;
    }

    await _updateConnectionStatus().then((bool isConnected) => setState(() {
          isConnectionAvailable = isConnected;
        }));
  }

  hideKeyboard() {
    FocusScope.of(context).unfocus();
  }

  Widget vSpace(double height) {
    return SizedBox(
      height: height,
    );
  }

  Widget hSpace(double width) {
    return SizedBox(
      width: width,
    );
  }
}

import 'package:flutter/material.dart';
import '../../storage/app_shared_pref.dart';

abstract class BasePage extends StatefulWidget {
  const BasePage({super.key});
}

abstract class BaseState<Page extends BasePage> extends State<Page> {
  AppSharedPref pref = AppSharedPref.instance;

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

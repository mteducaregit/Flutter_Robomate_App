import 'package:flutter/material.dart';
import 'package:responsive_sizer/responsive_sizer.dart';

extension BuildContextExt on BuildContext {
  MediaQueryData get mediaQuery => MediaQuery.of(this);
  // Theme
  ThemeData get theme => Theme.of(this);
  Color get primaryColor => theme.primaryColor;
  Color get primaryColorDark => theme.primaryColorDark;
  Color get backgroundColor => theme.colorScheme.background;
  TextTheme get textTheme => theme.textTheme;

  Object? get arguments => ModalRoute.of(this)!.settings.arguments;
  T? asArguments<T>() {
    final arguments = this.arguments;
    return arguments is T ? arguments : null;
  }

  ScreenType deviceType() {
    final data = MediaQueryData.fromWindow(WidgetsBinding.instance.window);
    return data.size.shortestSide < 550 ? ScreenType.mobile : ScreenType.tablet;
  }
}

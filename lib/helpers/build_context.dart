import 'package:flutter/material.dart';

extension BuildContextExt on BuildContext {

  MediaQueryData get mediaQuery => MediaQuery.of(this);
  Size get size => mediaQuery.size;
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
}

import 'package:flutter/material.dart';
import 'package:robomate/helpers/app_common.dart';

ThemeData createTheme(BuildContext context, {Brightness? brightness}) =>
    ThemeData(
      brightness: brightness,
      primaryColor: primaryColor,
      primaryColorDark: primaryColorDark,
      primaryColorLight: primaryColorLight,
      fontFamily: "Poppins",
      dividerColor: Colors.grey,
      visualDensity: VisualDensity.comfortable,
      textTheme: const TextTheme(labelLarge: PoppinsTextStyle.semiBold(fontSize: 14)),
      textButtonTheme: TextButtonThemeData(
          style: TextButton.styleFrom(
              foregroundColor: brightness == Brightness.dark ? Colors.white : Colors.black)),
      elevatedButtonTheme: ElevatedButtonThemeData(
          style: ElevatedButton.styleFrom(backgroundColor: primaryColorDark)),
    );

ThemeData createDarkTheme(BuildContext context) => createTheme(
      context,
      brightness: Brightness.dark,
    ).copyWith(
      primaryColor: primaryColor,
      primaryColorDark: primaryColorDark,
      scaffoldBackgroundColor: Colors.black,
      backgroundColor: Colors.black,
      cardColor: cardBackgroundColor,
    );

const Color primaryColor = Color(0xFFBD424A);
const Color primaryColorDark = Color(0xff3E46E0);
const Color primaryColorLight = Color(0xff1E9EFF);
const Color cardBackgroundColor = Color(0xff272643);


class PoppinsTextStyle extends TextStyle {
  static const String family = "Poppins";

  const PoppinsTextStyle({double? fontSize, Color? color, double? height})
      : super(
          fontFamily: family,
          fontSize: fontSize,
          color: color,
          height: height,
        );

  const PoppinsTextStyle.semiLight({double? fontSize, Color? color, double? height})
      : super(
          fontFamily: family,
          fontWeight: FontWeight.w100,
          fontSize: fontSize,
          color: color,
          height: height,
        );

  const PoppinsTextStyle.regular({double? fontSize, Color? color, double? height})
      : super(
          fontFamily: family,
          fontWeight: FontWeight.w400,
          fontSize: fontSize,
          color: color,
          height: height,
        );

  const PoppinsTextStyle.light({double? fontSize, Color? color, double? height})
      : super(
          fontFamily: family,
          fontWeight: FontWeight.w300,
          fontSize: fontSize,
          color: color,
          height: height,
        );

  const PoppinsTextStyle.lightItalic({double? fontSize, Color? color, double? height})
      : super(
          fontFamily: family,
          fontWeight: FontWeight.w300,
          fontSize: fontSize,
          fontStyle: FontStyle.italic,
          color: color,
          height: height,
        );

  const PoppinsTextStyle.semiBold({double? fontSize, Color? color, double? height})
      : super(
          fontFamily: family,
          fontWeight: FontWeight.w600,
          fontSize: fontSize,
          color: color,
          height: height,
        );

  const PoppinsTextStyle.bold({double? fontSize, Color? color, double? height})
      : super(
          fontFamily: family,
          fontWeight: FontWeight.bold,
          fontSize: fontSize,
          color: color,
          height: height,
        );

  const PoppinsTextStyle.medium({double? fontSize, Color? color, double? height})
      : super(
          fontFamily: family,
          fontWeight: FontWeight.w500,
          fontSize: fontSize,
          color: color,
          height: height,
        );
}

extension TextStyleExt on TextStyle {
  TextStyle size10() => copyWith(fontSize: 10);

  TextStyle size12() => copyWith(fontSize: 12);

  TextStyle size14() => copyWith(fontSize: 14);

  TextStyle size16() => copyWith(fontSize: 16);

  TextStyle size18() => copyWith(fontSize: 18);

  TextStyle size24() => copyWith(fontSize: 24);

  TextStyle size32() => copyWith(fontSize: 32);

  TextStyle size48() => copyWith(fontSize: 48);

  TextStyle underline() => copyWith(decoration: TextDecoration.underline);

  TextStyle colorWhite() => copyWith(color: Colors.white);

  TextStyle colorBlack() => copyWith(color: Colors.black);

  TextStyle colorBlue() => copyWith(color: Colors.blueAccent);

  TextStyle fw300() => copyWith(fontWeight: FontWeight.w300);

  TextStyle fw500() => copyWith(fontWeight: FontWeight.w500);
}

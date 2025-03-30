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
      textTheme:
          const TextTheme(labelLarge: PoppinsTextStyle.semiBold(fontSize: 14)),
      textButtonTheme: TextButtonThemeData(
          style: TextButton.styleFrom(
              foregroundColor:
                  brightness == Brightness.dark ? Colors.white : Colors.black)),
      elevatedButtonTheme: ElevatedButtonThemeData(
          style: ElevatedButton.styleFrom(backgroundColor: primaryColorDark)),
      appBarTheme: const AppBarTheme(
        iconTheme: IconThemeData(color: Colors.white),
      ),
    );

ThemeData createDarkTheme(BuildContext context) => createTheme(
      context,
      brightness: Brightness.dark,
    ).copyWith(
      primaryColor: primaryColor,
      primaryColorDark: primaryColorDark,
      scaffoldBackgroundColor: Colors.black,
      // backgroundColor: Colors.black,
      cardColor: cardBackgroundColor,
    );

const Color primaryColor = Color(0xFFBD424A);
const Color primaryColorDark = Color(0xff3E46E0);
const Color primaryColorLight = Color(0xff1E9EFF);
const Color cardBackgroundColor = Color(0xff272643);
const Color redDarkColor = Color(0xffcc3644);
const Color lightYellow = Color(0xfffff4bb);
const Color greenTrail = Color(0xff60bf86);
const Color expiredColor = Color(0xffb8b8b7);
const Color brownColor = Color(0xff7f3b25);
const Color lightBrownColor = Color(0xffb17b56);

const Color loginButtonColor = Colors.orange;
Color loginButtonDisableColor = Colors.orange.shade200;
const Color createAccountButtonColor = Color(0xFFEF1F57);

const Color logInTopColor = Color(0xff2596be);

const Color resendButtonColor = Color(0xff2596be);
const Color resendButtonDisableColor = Color(0xa12596be);
const Color darkPinkColor = Color(0xffC11E54);

Color calendarBackground = HexColor.fromHex("#909CB2");
Color testTopBackground = HexColor.fromHex("#1BB899");
Color dynReportProgressBackColor = HexColor.fromHex("#60bf86");
Color dynQuestionText = HexColor.fromHex("#b8b8b7");

class PoppinsTextStyle extends TextStyle {
  static const String family = "Poppins";

  const PoppinsTextStyle({double? fontSize, Color? color, double? height , TextOverflow? overflow})
      : super(
          fontFamily: family,
          fontSize: fontSize,
          color: color,
          height: height,
    overflow: overflow ,
        );

  const PoppinsTextStyle.semiLight(
      {double? fontSize, Color? color, double? height , TextOverflow? overflow})
      : super(
          fontFamily: family,
          fontWeight: FontWeight.w100,
          fontSize: fontSize,
          color: color,
          height: height,
    overflow: overflow ,
        );

  const PoppinsTextStyle.regular(
      {double? fontSize, Color? color, double? height , TextOverflow? overflow })
      : super(
          fontFamily: family,
          fontWeight: FontWeight.w400,
          fontSize: fontSize,
          color: color,
          height: height,
    overflow: overflow ,
        );

  const PoppinsTextStyle.light({double? fontSize, Color? color, double? height , TextOverflow? overflow })
      : super(
          fontFamily: family,
          fontWeight: FontWeight.w300,
          fontSize: fontSize,
          color: color,
          height: height,
    overflow: overflow ,
        );

  const PoppinsTextStyle.lightItalic(
      {double? fontSize, Color? color, double? height , TextOverflow? overflow })
      : super(
          fontFamily: family,
          fontWeight: FontWeight.w300,
          fontSize: fontSize,
          fontStyle: FontStyle.italic,
          color: color,
          height: height,
    overflow: overflow ,
        );

  const PoppinsTextStyle.semiBold(
      {double? fontSize, Color? color, double? height , TextOverflow? overflow })
      : super(
          fontFamily: family,
          fontWeight: FontWeight.w600,
          fontSize: fontSize,
          color: color,
          height: height,
    overflow: overflow ,
        );

  const PoppinsTextStyle.bold({double? fontSize, Color? color, double? height , TextOverflow? overflow })
      : super(
          fontFamily: family,
          fontWeight: FontWeight.bold,
          fontSize: fontSize,
          color: color,
          height: height,
    overflow: overflow ,
        );

  const PoppinsTextStyle.medium(
      {double? fontSize, Color? color, double? height , TextOverflow? overflow , })
      : super(
          fontFamily: family,
          fontWeight: FontWeight.w500,
          fontSize: fontSize,
          color: color,
          height: height,
    overflow: overflow ,
        );
}

extension TextStyleExt on TextStyle {
  TextStyle size10() => copyWith(fontSize: 10.sp);

  TextStyle size12() => copyWith(fontSize: 12.sp);

  TextStyle size13() => copyWith(fontSize: 13.sp);

  TextStyle size14() => copyWith(fontSize: 14.sp);

  TextStyle size15() => copyWith(fontSize: 15.sp);

  TextStyle size16() => copyWith(fontSize: 16.sp);

  TextStyle size17() => copyWith(fontSize: 17.sp);

  TextStyle size18() => copyWith(fontSize: 18.sp);

  TextStyle size20() => copyWith(fontSize: 20.sp);

  TextStyle size22() => copyWith(fontSize: 22.sp);

  TextStyle size24() => copyWith(fontSize: 24.sp);

  TextStyle size32() => copyWith(fontSize: 32.sp);

  TextStyle size48() => copyWith(fontSize: 48.sp);

  TextStyle underline() => copyWith(decoration: TextDecoration.underline);

  TextStyle colorWhite() => copyWith(color: Colors.white);

  TextStyle colorBlack() => copyWith(color: Colors.black);

  TextStyle colorBlue() => copyWith(color: Colors.blueAccent);

  TextStyle fw300() => copyWith(fontWeight: FontWeight.w300);

  TextStyle fw500() => copyWith(fontWeight: FontWeight.w500);
}

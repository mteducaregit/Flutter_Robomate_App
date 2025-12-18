import 'dart:ui';

import 'package:intl/intl.dart';
import 'package:mtcomman/helpers/app_common.dart';
import 'package:mtcomman/utils/enums/notification_type.dart';

import '../utils/enums/content_location.dart';
import '../utils/enums/dynamic_test_filter.dart';
import '../utils/enums/performance_test_filter.dart';
import '../utils/enums/question_type.dart';
import '../utils/enums/sub_scription_type.dart';
import '../utils/enums/switch_test.dart';

extension MapExtension on Map<String, dynamic> {
  Map<String, dynamic> encodeMap() {
    return Map<String, dynamic>.from(this)
      ..forEach((key, value) {
        if (value is bool) {
          this[key] = value ? 1 : 0;
        }
      });
  }
}

extension BoolExtensions on bool {
  int toInt() {
    return this ? 1 : 0;
  }
}

extension IntExtensions on int {
  bool toBool() {
    return this == 1 ? true : false;
  }
}

extension StringQuealIgnoreCase on String {
  bool equalsIgnoreCase(String? string2) {
    return this?.toLowerCase() == string2?.toLowerCase();
  }
}

extension DaysBetweenExtension on DateTime {
  int getDateDiff(String strOneDate, String strTwoDate, String format) {
    DateFormat dateFormat = DateFormat("yyyy-MM-dd");
    DateTime dtOne, dtTwo;
    try {
      dtOne = dateFormat.parse(strOneDate);
      dtTwo = dateFormat.parse(strTwoDate);
      if (dtOne.compareTo(dtTwo) > 0) {
        return 0;
      }
    } catch (e) {
      return 0;
    }

    final Duration difference = dtTwo.difference(dtOne);
    final int delta = difference.inDays;
    return delta.abs();
  }

  int getSingleDateDiff(String strRefDate) {
    DateFormat dateFormat = DateFormat("yyyy-MM-dd HH:mm", "en_US");
    DateTime today, refDate;
    try {
      today = dateFormat.parse(dateFormat.format(DateTime.now()));
      refDate = dateFormat.parse(strRefDate);
    } catch (e) {
      print(e.toString());
      return 0;
    }

    int timeOne = today.millisecondsSinceEpoch;
    int timeTwo = refDate.millisecondsSinceEpoch;
    int oneDay = 1000 * 60 * 60 * 24;
    int delta = ((timeTwo - timeOne) / oneDay).round();

    return delta.abs();
  }
}

extension ListDynamicToMapExtension on List<dynamic> {
  List<Map> convertToMapList() {
    return map((element) {
      if (element is Map<String, dynamic>) {
        return element;
      } else {
        // Handle the case where the element is not a Map
        // In this example, we return an empty Map, but you can adjust it based on your requirements.
        return {};
      }
    }).toList();
  }
}

extension StrExt on String {
  bool isStringURL() {
    // Regular expression for a basic URL pattern
    RegExp urlRegExp = RegExp(
      r'^(http|https)?://([\w-]+\.)+[\w-]+(/[\w- ;,./?%&=]*)?$',
      caseSensitive: false,
    );

    return urlRegExp.hasMatch(this);
  }
}

extension SubScriptionTypeExtension on SubScriptionType {
  int? get getValue {
    switch (this) {
      case SubScriptionType.PRIMIUM:
        return 2;
      case SubScriptionType.PRIMIUMPLUS:
        return 3;
      case SubScriptionType.MTCLASSROOM:
        return 0;
      default:
        return null;
    }
  }

  String? get getStringName {
    switch (this) {
      case SubScriptionType.PRIMIUM:
        return 'Premium';
      case SubScriptionType.PRIMIUMPLUS:
        return 'Premium+';
      case SubScriptionType.MTCLASSROOM:
        return 'Flipped Classroom';
      default:
        return null;
    }
  }
}

extension SwitchTestExtension on SwitchTest {
  String? get getString {
    switch (this) {
      case SwitchTest.DYNAMICTEST:
        return "DynamicTest";
      case SwitchTest.TESTOMANIA:
        return "Testtomania";
      case SwitchTest.NORMAL:
        return "Normal";
      default:
        return "Normal";
    }
  }
}

extension ContentLocationExtension on ContentLocation {
  String? get getString {
    switch (this) {
      case ContentLocation.HOME:
        return "Home";
      case ContentLocation.CLASS:
        return "Class";
      default:
        return "Home";
    }
  }
}

extension DynamicTestFilterExtension on DynamicTestFilter {
  String get getString {
    switch (this) {
      case DynamicTestFilter.ALL:
        return "1";
      case DynamicTestFilter.ATTEMPTED:
        return "2";
      case DynamicTestFilter.UNATTEMPTED:
        return "3";
      case DynamicTestFilter.OBJECTIVE:
        return "4";
      case DynamicTestFilter.SUBJECTIVE:
        return "5";
      case DynamicTestFilter.CUSTOM:
        return "6";
      case DynamicTestFilter.LASTWEEK:
        return "7";
      case DynamicTestFilter.LASTMONTH:
        return "8";
      case DynamicTestFilter.CUSTOM:
        return "9";
      default:
        return "1";
    }
  }

  String? get getName {
    switch (this) {
      case DynamicTestFilter.ALL:
        return "All";
      case DynamicTestFilter.ATTEMPTED:
        return "Attempted";
      case DynamicTestFilter.UNATTEMPTED:
        return "Unattempted";
      case DynamicTestFilter.OBJECTIVE:
        return "Objective";
      case DynamicTestFilter.SUBJECTIVE:
        return "Subjective";
      case DynamicTestFilter.CUSTOM:
        return "Custom Dates";
      case DynamicTestFilter.LASTWEEK:
        return "Last Week";
      case DynamicTestFilter.LASTMONTH:
        return "Last Month";
      default:
        return "1";
    }
  }
}

extension PerformanceTestFilterExtension on PerformanceTestFilter {
  String? get getName {
    switch (this) {
      case PerformanceTestFilter.TILLDATE:
        return "Till Date";
      case PerformanceTestFilter.TODAY:
        return "Today";
      case PerformanceTestFilter.LAST7DAYS:
        return "Last 7 Days";
      case PerformanceTestFilter.LAST30DAYS:
        return "Last 30 Days";
      case PerformanceTestFilter.CUSTOMDATES:
        return "Custom Dates";
      default:
        return "Till Date";
    }
  }
}

extension NotificationTypeExtension on NotificationType {
  String? get getName {
    switch (this) {
      case NotificationType.APP:
        return "App";

      case NotificationType.MARKETING:
        return "Market";
      case NotificationType.BANNER:
        return "banner";

      case NotificationType.DEEPLINK:
        return "DeepLink";

      case NotificationType.ROBOCONNECT:
        return "RoboConnect";
    }
  }
}

extension QuestionTypeExtension on QuestionType {
  String? get getName {
    switch (this) {
      case QuestionType.SINGLECHOICE:
        return "QTY001";

      case QuestionType.MULTICHOICE:
        return "QTY002";
      case QuestionType.MATCHCOLUMN:
        return "QTY003";

      case QuestionType.BOOLEANCHOICE:
        return "QTY004";

      case QuestionType.FIB:
        return "QTY005";

      case QuestionType.ORDER:
        return "QTY006";
    }
  }
}

extension HexColor on Color {
  /// String is in the format "aabbcc" or "ffaabbcc" with an optional leading "#".
  static Color fromHex(String hexString) {
    try {
      final buffer = StringBuffer();
      if (hexString.length == 6 || hexString.length == 7) buffer.write('ff');
      buffer.write(hexString.replaceFirst('#', ''));
      return Color(int.parse(buffer.toString(), radix: 16));
    } catch (e) {
      return Colors.pinkAccent.shade200;
    }
  }

  /// Prefixes a hash sign if [leadingHashSign] is set to `true` (default is `true`).
  String toHex({bool leadingHashSign = true}) => '${leadingHashSign ? '#' : ''}'
      '${alpha.toRadixString(16).padLeft(2, '0')}'
      '${red.toRadixString(16).padLeft(2, '0')}'
      '${green.toRadixString(16).padLeft(2, '0')}'
      '${blue.toRadixString(16).padLeft(2, '0')}';
}

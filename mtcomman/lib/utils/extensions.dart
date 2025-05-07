import 'dart:ui';

import 'package:intl/intl.dart';

import 'enums/content_location.dart';
import 'enums/dynamic_test_filter.dart';
import 'enums/performance_test_filter.dart';
import 'enums/question_type.dart';
import 'enums/sub_scription_type.dart';
import 'enums/switch_test.dart';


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




import 'day.dart';

class Month {
  int? mMonth;
  String? mMonthName;
  List<Day>? mDayList;
  int? mTotalDays;

  int? get month => mMonth;

  set month(int? month) {
    mMonth = month;
  }

  String? get monthName => mMonthName;

  set monthName(String? monthName) {
    mMonthName = monthName;
  }

  List<Day>? get dayList => mDayList;

  set dayList(List<Day>? dayList) {
    mDayList = dayList;
  }

  int? get totalDays => mTotalDays;

  set totalDays(int? totalDays) {
    mTotalDays = totalDays;
  }

  Month({
    this.mMonth,
    this.mMonthName,
    this.mDayList,
    this.mTotalDays,
  });

  factory Month.fromJson(Map<String, dynamic> json) {
    return Month(
      mMonth: json['Month'],
      mMonthName: json['MonthName'],
      mDayList: (json['DayList'] as List<dynamic>?)
          ?.map((dayJson) => Day.fromJson(dayJson))
          .toList(),
      mTotalDays: json['TotalDays'],
    );
  }

  Map<String, dynamic> toJson() {
    final Map<String, dynamic> data = Map<String, dynamic>();
    data['Month'] = this.mMonth;
    data['MonthName'] = this.mMonthName;
    data['DayList'] = this.mDayList?.map((day) => day.toJson()).toList();
    data['TotalDays'] = this.mTotalDays;
    return data;
  }
}

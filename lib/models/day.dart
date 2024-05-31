class Day {
  int? day;
  String? dayName;
  String? dayMonthYear;
  String? monthName;
  String? lectureScheduled;
  bool? isCompleted;

  Day({
    this.day,
    this.dayName,
    this.dayMonthYear,
    this.monthName,
    this.lectureScheduled,
    this.isCompleted,
  });

  factory Day.fromJson(Map<String, dynamic> json) {
    return Day(
      day: json['Day'],
      dayName: json['DayName'],
      dayMonthYear: json['DayMonthYear'],
      monthName: json['MonthName'],
      lectureScheduled: json['LectureScheduled'],
      isCompleted: json['isCompleted'],
    );
  }

  Map<String, dynamic> toJson() {
    final Map<String, dynamic> data = Map<String, dynamic>();
    data['Day'] = this.day;
    data['DayName'] = this.dayName;
    data['DayMonthYear'] = this.dayMonthYear;
    data['MonthName'] = this.monthName;
    data['LectureScheduled'] = this.lectureScheduled;
    data['isCompleted'] = this.isCompleted;
    return data;
  }
}

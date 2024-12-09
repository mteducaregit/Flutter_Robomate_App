class FreeCourseModel {
  FreeCourseModel({
    required this.courses,
    required this.ToDay,
  });
  late final List<Courses>? courses;
  late final String? ToDay;

  FreeCourseModel.fromJson(var json) {
    courses =
        List.from(json['courses']).map((e) => Courses.fromJson(e)).toList();
    ToDay = json['ToDay'];
  }

  Map<String, dynamic> toJson() {
    final _data = <String, dynamic>{};
    _data['courses'] = courses?.map((e) => e.toJson()).toList();
    _data['ToDay'] = ToDay;
    return _data;
  }
}

class Courses {
  Courses({
    required this.courseCode,
    required this.startDate,
    required this.endDate,
    required this.FreeVideo,
    required this.FreeTest,
    required this.ValidateOn,
    required this.isQrScannerShow,
  });
  late final String? courseCode;
  late final String? startDate;
  late final String? endDate;
  late final int? FreeVideo;
  late final int? FreeTest;
  late final String? ValidateOn;
  late final bool? isQrScannerShow;

  Courses.fromJson(var json) {
    courseCode = json['courseCode'];
    startDate = json['startDate'];
    endDate = json['endDate'];
    FreeVideo = json['FreeVideo'];
    FreeTest = json['FreeTest'];
    ValidateOn = json['ValidateOn'];
    isQrScannerShow = json['is_qr_scanner_show'];
  }

  Map<String, dynamic> toJson() {
    final _data = <String, dynamic>{};
    _data['courseCode'] = courseCode;
    _data['startDate'] = startDate;
    _data['endDate'] = endDate;
    _data['FreeVideo'] = FreeVideo;
    _data['FreeTest'] = FreeTest;
    _data['ValidateOn'] = ValidateOn;
    _data['is_qr_scanner_show'] = isQrScannerShow;
    return _data;
  }
}

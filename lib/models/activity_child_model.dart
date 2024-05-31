class ActivityChildModel {
  String? moduleName;
  String? testCode;
  String? testName;
  String? avLectureCount;
  String? obtainedMarks;
  String? totalMarks;
  String? activityPercentage;
  bool? isExpanded;
  String? testCategoryName;
  String? testSolutionStatus;
  String? contentTypeCode;
  String? productContentCode;
  String? moduleCode;
  String? avDate;
  String? testDate;

  ActivityChildModel({
    this.moduleName,
    this.testCode,
    this.testName,
    this.avLectureCount,
    this.obtainedMarks,
    this.totalMarks,
    this.activityPercentage,
    this.isExpanded,
    this.testCategoryName,
    this.testSolutionStatus,
    this.contentTypeCode,
    this.productContentCode,
    this.moduleCode,
    this.avDate,
    this.testDate,
  });

  factory ActivityChildModel.fromJson(Map<String, dynamic> json) {
    return ActivityChildModel(
      moduleName: json['ModuleDisplayName'],
      testCode: json['TestCode'],
      testName: json['TestName'],
      avLectureCount: json['ContentAccessCount'],
      obtainedMarks: json['MarksObtained'],
      totalMarks: json['TestTotalMarks'],
      activityPercentage: json['ActvityPercentage'],
      isExpanded: json['IsExpanded'],
      testCategoryName: json['TestCategoryName'],
      testSolutionStatus: json['SolutionStatus'],
      contentTypeCode: json['ContentTypeCode'],
      productContentCode: json['ProductContentCode'],
      moduleCode: json['ModuleCode'],
      avDate: json['AvDate'],
      testDate: json['TestDate'],
    );
  }

  Map<String, dynamic> toJson() {
    final Map<String, dynamic> data = new Map<String, dynamic>();
    data['ModuleDisplayName'] = this.moduleName;
    data['TestCode'] = this.testCode;
    data['TestName'] = this.testName;
    data['ContentAccessCount'] = this.avLectureCount;
    data['MarksObtained'] = this.obtainedMarks;
    data['TestTotalMarks'] = this.totalMarks;
    data['ActvityPercentage'] = this.activityPercentage;
    data['IsExpanded'] = this.isExpanded;
    data['TestCategoryName'] = this.testCategoryName;
    data['SolutionStatus'] = this.testSolutionStatus;
    data['ContentTypeCode'] = this.contentTypeCode;
    data['ProductContentCode'] = this.productContentCode;
    data['ModuleCode'] = this.moduleCode;
    data['AvDate'] = this.avDate;
    data['TestDate'] = this.testDate;
    return data;
  }
}

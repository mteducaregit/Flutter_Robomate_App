class CourseListModel {
  final int courseId;
  final String courseCategoryCode;
  final String boardCode;
  final String mediumCode;
  final String divisionCode;
  final String courseCode;
  final String courseName;
  final String courseDisplayName;
  final String courseShortName;
  final String courseDescription;
  final int courseSequenceNo;
  final String courseHierarchyCode;
  final bool isOnline;
  final String createdOn;
  final String createdBy;
  final String modifiedOn;
  final String? modifiedBy;
  final bool isActive;
  final bool isDeleted;
  final int freeDuration;
  final String? freeVideo;
  final String? freeTest;
  final String? version;
  final String? referenceCourse;
  final String? coursePromoCode;
  final String? shareQuestionCourse;
  final String courseURLName;
  final String? cName;

  CourseListModel({
    required this.courseId,
    required this.courseCategoryCode,
    required this.boardCode,
    required this.mediumCode,
    required this.divisionCode,
    required this.courseCode,
    required this.courseName,
    required this.courseDisplayName,
    required this.courseShortName,
    required this.courseDescription,
    required this.courseSequenceNo,
    required this.courseHierarchyCode,
    required this.isOnline,
    required this.createdOn,
    required this.createdBy,
    required this.modifiedOn,
    this.modifiedBy,
    required this.isActive,
    required this.isDeleted,
    required this.freeDuration,
    this.freeVideo,
    this.freeTest,
    this.version,
    this.referenceCourse,
    this.coursePromoCode,
    this.shareQuestionCourse,
    required this.courseURLName,
    this.cName,
  });

  factory CourseListModel.fromJson(Map<String, dynamic> json) {
    return CourseListModel(
      courseId: json['CourseId'] ?? 0,
      courseCategoryCode: json['CourseCategoryCode'] ?? '',
      boardCode: json['BoardCode'] ?? '',
      mediumCode: json['MediumCode'] ?? '',
      divisionCode: json['DivisionCode'] ?? '',
      courseCode: json['CourseCode'] ?? '',
      courseName: json['CourseName'] ?? '',
      courseDisplayName: json['CourseDisplayName'] ?? '',
      courseShortName: json['CourseShortName'] ?? '',
      courseDescription: json['CourseDescription'] ?? '',
      courseSequenceNo: json['CourseSequenceNo'] ?? 0,
      courseHierarchyCode: json['CourseHierarchyCode'] ?? '',
      isOnline: json['Is_Online'] ?? false,
      createdOn: json['CreatedOn'] ?? '',
      createdBy: json['CreatedBy'] ?? '',
      modifiedOn: json['ModifiedOn'] ?? '',
      modifiedBy: json['ModifiedBy'],
      isActive: json['IsActive'] ?? false,
      isDeleted: json['IsDeleted'] ?? false,
      freeDuration: json['FreeDuration'] ?? 0,
      freeVideo: json['FreeVideo'],
      freeTest: json['FreeTest'],
      version: json['Version'],
      referenceCourse: json['Reference_Course'],
      coursePromoCode: json['CoursePromoCode'],
      shareQuestionCourse: json['ShareQuestionCourse'],
      courseURLName: json['CourseURLName'] ?? '',
      cName: json['CName'],
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'CourseId': courseId,
      'CourseCategoryCode': courseCategoryCode,
      'BoardCode': boardCode,
      'MediumCode': mediumCode,
      'DivisionCode': divisionCode,
      'CourseCode': courseCode,
      'CourseName': courseName,
      'CourseDisplayName': courseDisplayName,
      'CourseShortName': courseShortName,
      'CourseDescription': courseDescription,
      'CourseSequenceNo': courseSequenceNo,
      'CourseHierarchyCode': courseHierarchyCode,
      'Is_Online': isOnline,
      'CreatedOn': createdOn,
      'CreatedBy': createdBy,
      'ModifiedOn': modifiedOn,
      'ModifiedBy': modifiedBy,
      'IsActive': isActive,
      'IsDeleted': isDeleted,
      'FreeDuration': freeDuration,
      'FreeVideo': freeVideo,
      'FreeTest': freeTest,
      'Version': version,
      'Reference_Course': referenceCourse,
      'CoursePromoCode': coursePromoCode,
      'ShareQuestionCourse': shareQuestionCourse,
      'CourseURLName': courseURLName,
      'CName': cName,
    };
  }
}

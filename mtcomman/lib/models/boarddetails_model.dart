class BoardDetailsModel {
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
  final DateTime createdOn;
  final String? createdBy;
  final DateTime? modifiedOn;
  final String? modifiedBy;
  final bool isActive;
  final bool isDeleted;
  final int freeDuration;
  final dynamic freeVideo;
  final dynamic freeTest;
  final dynamic version;
  final dynamic referenceCourse;
  final dynamic coursePromoCode;
  final dynamic shareQuestionCourse;
  final String courseURLName;
  final dynamic cName;

  BoardDetailsModel({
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
    this.createdBy,
    this.modifiedOn,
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

  factory BoardDetailsModel.fromJson(Map<String, dynamic> json) {
    return BoardDetailsModel(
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
      createdOn: DateTime.parse(json['CreatedOn']),
      createdBy: json['CreatedBy'],
      modifiedOn: json['ModifiedOn'] != null
          ? DateTime.tryParse(json['ModifiedOn'])
          : null,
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
      'CreatedOn': createdOn.toIso8601String(),
      'CreatedBy': createdBy,
      'ModifiedOn': modifiedOn?.toIso8601String(),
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

class CoursePathModel {
  final int? code;
  final String? message;
  final String? courseDbPath;
  final String? lastUpdateTime;

  CoursePathModel({
    required this.code,
    required this.message,
    required this.courseDbPath,
    this.lastUpdateTime,
  });

  // Factory method to create an instance from JSON
  factory CoursePathModel.fromJson(Map<String, dynamic> json) {
    return CoursePathModel(
      code: json['code'],
      message: json['coursedbpath'],
      courseDbPath: json['coursedbpath'],
      lastUpdateTime: json.containsKey('ludt') ? json['ludt'] : null,
    );
  }

  // Method to convert an instance to JSON
  Map<String, dynamic> toJson() {
    final data = <String, dynamic>{};
    data['code'] = code;
    data['coursedbpath'] = message;
    data['coursedbpath'] = courseDbPath;
    if (lastUpdateTime != null) {
      data['ludt'] = lastUpdateTime;
    }
    return data;
  }
}
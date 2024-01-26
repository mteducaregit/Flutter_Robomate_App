import 'dart:convert';

CourseCategoryResponse courseCategoryResponseFromJson(String str) =>
    CourseCategoryResponse.fromJson(json.decode(str));

String courseCategoryResponseToJson(CourseCategoryResponse data) =>
    json.encode(data.toJson());

class CourseCategoryResponse {
  List<CourseCategory>? add;
  DateTime? ludt;

  CourseCategoryResponse({
    this.add,
    this.ludt,
  });

  factory CourseCategoryResponse.fromJson(Map<String, dynamic> json) =>
      CourseCategoryResponse(
        add: json["add"] == null
            ? []
            : List<CourseCategory>.from(
                json["add"]!.map((x) => CourseCategory.fromJson(x))),
        ludt: json["ludt"] == null ? null : DateTime.parse(json["ludt"]),
      );

  Map<String, dynamic> toJson() => {
        "add":
            add == null ? [] : List<dynamic>.from(add!.map((x) => x.toJson())),
        "ludt": ludt?.toIso8601String(),
      };
}

class CourseCategory {
  String? name;
  String? id;
  List<CourseBoardModel>? board;

  CourseCategory({
    this.name,
    this.id,
    this.board,
  });

  factory CourseCategory.fromJson(Map<String, dynamic> json) => CourseCategory(
        name: json["courseCategory"]["name"],
        id: json["courseCategory"]["id"],
        board: json["board"] == null
            ? null
            : List<CourseBoardModel>.from(
                json["board"]!.map((x) => CourseBoardModel.fromJson(x))),
      );

  Map<String, dynamic> toJson() => {
        "courseCategory": {
          "name": name,
          "id": id,
        },
        "board": board == null
            ? []
            : List<dynamic>.from(board!.map((x) => x.toJson())),
      };
}

class CourseBoardModel {
  int? boardId;
  String? boardCode;
  String? boardName;
  List<CourseModel>? course;

  CourseBoardModel({
    this.boardId,
    this.boardCode,
    this.boardName,
    this.course,
  });

  factory CourseBoardModel.fromJson(Map<String, dynamic> json) =>
      CourseBoardModel(
        boardId: json["BoardId"],
        boardCode: json["BoardCode"],
        boardName: json["BoardName"],
        course: json["course"] == null
            ? []
            : List<CourseModel>.from(
                json["course"]!.map((x) => CourseModel.fromJson(x))),
      );

  Map<String, dynamic> toJson() => {
        "BoardId": boardId,
        "BoardCode": boardCode,
        "BoardName": boardName,
        "course": course == null
            ? []
            : List<dynamic>.from(course!.map((x) => x.toJson())),
      };
}

class CourseModel {
  int? courseId;
  String? courseCode;
  String? courseName;

  CourseModel({
    this.courseId,
    this.courseCode,
    this.courseName,
  });

  factory CourseModel.fromJson(Map<String, dynamic> json) => CourseModel(
        courseId: json["CourseId"],
        courseCode: json["CourseCode"],
        courseName: json["CourseName"],
      );

  Map<String, dynamic> toJson() => {
        "CourseId": courseId,
        "CourseCode": courseCode,
        "CourseName": courseName,
      };
}

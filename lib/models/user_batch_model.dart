// To parse this JSON data, do
//
//     final userBatchModel = userBatchModelFromJson(jsonString);

import 'dart:convert';

UserBatchModelResponse userBatchModelFromJson(String str) =>
    UserBatchModelResponse.fromJson(json.decode(str));

class UserBatchModelResponse {
  List<UserBatchModel>? addList;
  List<UserBatchModel>? deleteList;
  List<UserBatchModel>? updateList;
  DateTime? ludt;

  UserBatchModelResponse({
    this.addList,
    this.deleteList,
    this.updateList,
    this.ludt,
  });

  factory UserBatchModelResponse.fromJson(Map<String, dynamic> json) =>
      UserBatchModelResponse(
        addList: json["add"] == null
            ? []
            : List<UserBatchModel>.from(
                json["add"]!.map((x) => UserBatchModel.fromJson(x))),
        deleteList: json["del"] == null
            ? []
            : List<UserBatchModel>.from(
                json["add"]!.map((x) => UserBatchModel.fromJson(x))),
        updateList: json["upd"] == null
            ? []
            : List<UserBatchModel>.from(
                json["add"]!.map((x) => UserBatchModel.fromJson(x))),
        ludt: json["ludt"] == null ? null : DateTime.parse(json["ludt"]),
      );
}

class UserBatchModel {
  String? userCode;
  String? centerCode;
  String? centerName;
  String? batchCode;
  String? batchName;
  String? productCode;
  String? classRoomProductCode;

  UserBatchModel({
    this.userCode,
    this.centerCode,
    this.centerName,
    this.batchCode,
    this.batchName,
    this.productCode,
    this.classRoomProductCode,
  });

  factory UserBatchModel.fromJson(Map<String, dynamic> json) => UserBatchModel(
        userCode: json["UserCode"],
        centerCode: json["CenterCode"],
        centerName: json["CenterName"],
        batchCode: json["BatchCode"],
        batchName: json["BatchName"],
        productCode: json["ProductCode"],
        classRoomProductCode: json["ClassRoomProductCode"],
      );

  Map<String, dynamic> toJson() => {
        "UserCode": userCode,
        "CenterCode": centerCode,
        "CenterName": centerName,
        "BatchCode": batchCode,
        "BatchName": batchName,
        "ProductCode": productCode,
        "ClassRoomProductCode": classRoomProductCode,
      };
}

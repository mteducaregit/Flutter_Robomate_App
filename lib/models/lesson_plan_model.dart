import 'package:robomate/models/product_content_details_model.dart';

class LessonPlanModel {
  String? lessonPlanCode;
  String? lessonPlanName;
  String? lessonPlanDisplayName;
  String? lessonPlanDesc;
  bool? isEoc;
  List<ProductContentDetailModel>? homeModuleList;
  List<ProductContentDetailModel>? classModuleList;
  String? moduleJson;

  LessonPlanModel({
    this.lessonPlanCode,
    this.lessonPlanName,
    this.lessonPlanDisplayName,
    this.lessonPlanDesc,
    this.isEoc,
    this.homeModuleList,
    this.classModuleList,
    this.moduleJson,
  });

  factory LessonPlanModel.fromJson(Map<String, dynamic> json) {
    return LessonPlanModel(
      lessonPlanCode: json['LessonPlanCode'],
      lessonPlanName: json['LessonPlanName'],
      lessonPlanDisplayName: json['LessonPlanDisplayName'],
      lessonPlanDesc: json['LessonPlanDescription'],
      isEoc: json['EOC'],
      homeModuleList: json['mHomeModuleList'] != null
          ? (json['mHomeModuleList'] as List)
              .map((e) => ProductContentDetailModel.fromJson(e))
              .toList()
          : null,
      classModuleList: json['mClassModuleList'] != null
          ? (json['mClassModuleList'] as List)
              .map((e) => ProductContentDetailModel.fromJson(e))
              .toList()
          : null,
      moduleJson: json['mModuleJson'],
    );
  }

  Map<String, dynamic> toJson() {
    final Map<String, dynamic> data = new Map<String, dynamic>();
    data['LessonPlanCode'] = this.lessonPlanCode;
    data['LessonPlanName'] = this.lessonPlanName;
    data['LessonPlanDisplayName'] = this.lessonPlanDisplayName;
    data['LessonPlanDescription'] = this.lessonPlanDesc;
    data['EOC'] = this.isEoc;
    if (this.homeModuleList != null) {
      data['mHomeModuleList'] =
          this.homeModuleList!.map((e) => e.toJson()).toList();
    }
    if (this.classModuleList != null) {
      data['mClassModuleList'] =
          this.classModuleList!.map((e) => e.toJson()).toList();
    }
    data['mModuleJson'] = this.moduleJson;
    return data;
  }
}

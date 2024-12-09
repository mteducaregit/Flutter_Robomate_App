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
  factory LessonPlanModel.fromMap(Map<String, dynamic> json) {
    return LessonPlanModel(
      lessonPlanCode: json['LessonPlanCode'],
      lessonPlanName: json['LessonPlanName'],
      lessonPlanDisplayName: json['LessonPlanDisplayName'],
      lessonPlanDesc: json['LessonPlanDescription'],
      isEoc: int.tryParse(json['EOC'])==1?true:false,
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
    final Map<String, dynamic> data = <String, dynamic>{};
    data['LessonPlanCode'] = lessonPlanCode;
    data['LessonPlanName'] = lessonPlanName;
    data['LessonPlanDisplayName'] = lessonPlanDisplayName;
    data['LessonPlanDescription'] = lessonPlanDesc;
    data['EOC'] = isEoc;
    if (homeModuleList != null) {
      data['HomeModuleList'] = homeModuleList!.map((e) => e.toJson()).toList();
    }
    if (classModuleList != null) {
      data['ClassModuleList'] =
          classModuleList!.map((e) => e.toJson()).toList();
    }
    data['ModuleJson'] = moduleJson;
    return data;
  }
}

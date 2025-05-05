import 'package:mtcomman/models/chapter_model.dart';
import 'package:mtcomman/models/chapter_module_model.dart';
import 'package:mtcomman/models/lesson_plan_model.dart';
import 'package:mtcomman/models/product_content_details_model.dart';
import 'package:mtcomman/models/sub_topic_model.dart';
import 'package:mtcomman/models/subject_list_model.dart';
import 'package:mtcomman/models/topic_model.dart';

class ContentStructureDeleteModel {
  final List<ProductContentDetailModel>? productContentDetail;
  final List<SubjectListModel>? subject;
  final List<ChapterModel>? chapter;
  final List<TopicModel>? topic;
  final List<SubTopicModel>? subTopic;
  final List<ChapterModuleModel>? module;
  final List<LessonPlanModel>? lessonPlan;

  ContentStructureDeleteModel({
    required this.productContentDetail,
    required this.subject,
    required this.chapter,
    required this.topic,
    required this.subTopic,
    required this.module,
    required this.lessonPlan,
  });

  factory ContentStructureDeleteModel.fromJson(Map<String, dynamic> json) {
    return ContentStructureDeleteModel(
      productContentDetail: (json['contentstructure'] as List<dynamic>)
          .map((e) =>
              ProductContentDetailModel.fromJson(e as Map<String, dynamic>))
          .toList(),
      subject: (json['subjects'] as List<dynamic>)
          .map((e) => SubjectListModel.fromJson(e as Map<String, dynamic>))
          .toList(),
      chapter: (json['chapters'] as List<dynamic>)
          .map((e) => ChapterModel.fromJson(e as Map<String, dynamic>))
          .toList(),
      topic: (json['topics'] as List<dynamic>)
          .map((e) => TopicModel.fromJson(e as Map<String, dynamic>))
          .toList(),
      subTopic: (json['subTopics'] as List<dynamic>)
          .map((e) => SubTopicModel.fromJson(e as Map<String, dynamic>))
          .toList(),
      module: (json['modules'] as List<dynamic>)
          .map((e) => ChapterModuleModel.fromJson(e as Map<String, dynamic>))
          .toList(),
      lessonPlan: (json['lessonplan'] as List<dynamic>)
          .map((e) => LessonPlanModel.fromJson(e as Map<String, dynamic>))
          .toList(),
    );
  }

  Map<String, dynamic> toJson() => {
        'contentstructure':
            productContentDetail?.map((e) => e.toJson()).toList(),
        'subjects': subject?.map((e) => e.toJson()).toList(),
        'chapters': chapter?.map((e) => e.toJson()).toList(),
        'topics': topic?.map((e) => e.toJson()).toList(),
        'subTopics': subTopic?.map((e) => e.toJson()).toList(),
        'modules': module?.map((e) => e.toJson()).toList(),
        'lessonplan': lessonPlan?.map((e) => e.toJson()).toList(),
      };
}

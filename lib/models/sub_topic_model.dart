import 'package:robomate/models/chapter_module_model.dart';

class SubTopicModel {
  final String subTopicCode;
  final String subTopicName;
  final String subTopicDisplayName;
  final String subTopicSeqNum;
  final List<ChapterModuleModel> moduleVoCol;
  bool isClicked;

  SubTopicModel({
    required this.subTopicCode,
    required this.subTopicName,
    required this.subTopicDisplayName,
    required this.subTopicSeqNum,
    required this.moduleVoCol,
    this.isClicked = false,
  });

  factory SubTopicModel.fromJson(Map<String, dynamic> json) {
    return SubTopicModel(
      subTopicCode: json['SubTopicCode'] as String,
      subTopicName: json['SubTopicName'] as String,
      subTopicDisplayName: json['SubTopicDisplayName'] as String,
      subTopicSeqNum: json['SubTopicSequenceNo'] as String,
      moduleVoCol: (json['modules'] as List<dynamic>)
          .map((e) => ChapterModuleModel.fromJson(e as Map<String, dynamic>))
          .toList(),
      isClicked: json['IsClicked'] as bool? ?? false,
    );
  }

  Map<String, dynamic> toJson() => {
        'SubTopicCode': subTopicCode,
        'SubTopicName': subTopicName,
        'SubTopicDisplayName': subTopicDisplayName,
        'SubTopicSequenceNo': subTopicSeqNum,
        'modules': moduleVoCol.map((e) => e.toJson()).toList(),
        'IsClicked': isClicked,
      };
}

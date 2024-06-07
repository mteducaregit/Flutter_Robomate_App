import 'package:robomate/models/chapter_module_model.dart';

class SubTopicModel {
   String? subTopicCode;
   String? subTopicName;
   String? subTopicDisplayName;
   String? subTopicSeqNum;
  List<ChapterModuleModel>? module;
  bool? isClicked;

  SubTopicModel({
     this.subTopicCode,
     this.subTopicName,
     this.subTopicDisplayName,
     this.subTopicSeqNum,
     this.module,
    this.isClicked = false,
  });

  factory SubTopicModel.fromJson(Map<String, dynamic> json) {
    return SubTopicModel(
      subTopicCode: json['SubTopicCode'] as String,
      subTopicName: json['SubTopicName'] as String,
      subTopicDisplayName: json['SubTopicDisplayName'] as String,
      subTopicSeqNum: json['SubTopicSequenceNo'] as String,
      module: (json['modules'] as List<dynamic>)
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
        'modules': module?.map((e) => e.toJson()).toList(),
        'IsClicked': isClicked,
      };
}

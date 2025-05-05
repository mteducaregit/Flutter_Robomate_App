import 'package:mtcomman/models/topic_model.dart';

import 'chapter_module_model.dart';

class ChapterModel {
  String? chapterCode;
  String? chapterName;
  String? chapterDisplayName;
  String? chapterSequenceNo;
  List<ChapterModuleModel>? chapterModuleList = [];
  List<TopicModel>? topicList = [];
 bool? isLock;
  double? avPercentage;
  double? testPercentage;

  ChapterModel(
      {this.chapterCode,
      this.chapterName,
      this.chapterDisplayName,
      this.chapterSequenceNo});

  ChapterModel.fromJson(Map<String, dynamic> json) {
    chapterCode = json['ChapterCode'];
    chapterName = json['ChapterName'];
    chapterDisplayName = json['ChapterDisplayName'];
    chapterSequenceNo = json['ChapterSequenceNo'];
    isLock=json["Status"]==1?true:false;
  }

  Map<String, dynamic> toJson() {
    final _data = <String, dynamic>{};
    _data['ChapterCode'] = chapterCode;
    _data['ChapterName'] = chapterName;
    _data['ChapterDisplayName'] = chapterDisplayName;
    _data['ChapterSequenceNo'] = chapterSequenceNo;

    return _data;
  }

}
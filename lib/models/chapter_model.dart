import 'chapter_module_model.dart';

class ChapterModel {
  String? chapterCode;
  String? chapterName;
  String? chapterDisplayName;
  String? chapterSequenceNo;
  List<ChapterModuleModel>? chapterModuleList = [];

  double? avPercentage;
  double? testPercentage;

  ChapterModel(
      {required this.chapterCode,
      required this.chapterName,
      required this.chapterDisplayName,
      required this.chapterSequenceNo});

  ChapterModel.fromJson(Map<String, dynamic> json) {
    chapterCode = json['ChapterCode'];
    chapterName = json['ChapterName'];
    chapterDisplayName = json['ChapterDisplayName'];
    chapterSequenceNo = json['ChapterSequenceNo'];
  }

  Map<String, dynamic> toJson() {
    final _data = <String, dynamic>{};
    _data['ChapterCode'] = chapterCode;
    _data['ChapterName'] = chapterName;
    _data['ChapterDisplayName'] = chapterDisplayName;
    _data['ChapterSequenceNo'] = chapterSequenceNo;

    return _data;
  }

  addChapterModule(List<ChapterModuleModel>? chapterModuleLists) {
    chapterModuleList = chapterModuleLists;
  }
}

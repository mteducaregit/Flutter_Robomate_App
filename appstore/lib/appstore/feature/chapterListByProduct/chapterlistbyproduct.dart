class ChapterListByProduct {
  final int rowNum;
  final int chapterId;
  final String chapterCode;
  final String chapterName;
  final String chapterDisplayName;
  final String chapterDescription;
  final int chapterSequenceNo;
  final String subjectCode;
  final String subjectDisplayName;

  ChapterListByProduct({
    required this.rowNum,
    required this.chapterId,
    required this.chapterCode,
    required this.chapterName,
    required this.chapterDisplayName,
    required this.chapterDescription,
    required this.chapterSequenceNo,
    required this.subjectCode,
    required this.subjectDisplayName,
  });

  factory ChapterListByProduct.fromJson(Map<String, dynamic> json) {
    return ChapterListByProduct(
      rowNum: json['RowNum'],
      chapterId: json['ChapterId'],
      chapterCode: json['ChapterCode'],
      chapterName: json['ChapterName'],
      chapterDisplayName: json['ChapterDisplayName'],
      chapterDescription: json['ChapterDescription'],
      chapterSequenceNo: json['ChapterSequenceNo'],
      subjectCode: json['SubjectCode'],
      subjectDisplayName: json['SubjectDisplayName'],
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'RowNum': rowNum,
      'ChapterId': chapterId,
      'ChapterCode': chapterCode,
      'ChapterName': chapterName,
      'ChapterDisplayName': chapterDisplayName,
      'ChapterDescription': chapterDescription,
      'ChapterSequenceNo': chapterSequenceNo,
      'SubjectCode': subjectCode,
      'SubjectDisplayName': subjectDisplayName,
    };
  }

  static List<ChapterListByProduct> fromJsonList(List<dynamic> jsonList) {
    return jsonList.map((json) => ChapterListByProduct.fromJson(json)).toList();
  }
}

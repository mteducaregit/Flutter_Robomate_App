class SubjectListModel {
  String? subjectCode;
  String? subjectName;
  String? subjectDisplayName;
  int? subjectSequenceNo;
  String? subjectIconText;
  String? subjectColor;
  double? percentage;
  String? isDeleted;
  String? isNew;
  SubjectListModel(
      {required this.subjectCode,
      required this.subjectName,
      required this.subjectDisplayName,
      required this.subjectSequenceNo,
      required this.subjectIconText,
      required this.subjectColor,
      required this.percentage,
      required this.isDeleted,
      required this.isNew});
  SubjectListModel.fromJson(Map<String, dynamic> json) {
    subjectCode = json['SubjectCode'];
    subjectName = json['SubjectName'];
    subjectDisplayName = json['SubjectDisplayName'];
    subjectSequenceNo = json['SubjectSequenceNo'];
    subjectIconText = json['SubjectIconText'];
    subjectColor = json['SubjectbgColor'];
    isDeleted = json['IsDeleted'];
    isNew = json['IsNew'];
  }
  SubjectListModel.fromMap(Map<String, dynamic> json) {
    subjectCode = json['SubjectCode'];
    subjectName = json['SubjectName'];
    subjectDisplayName = json['SubjectDisplayName'];
    subjectSequenceNo =int.tryParse(json['SubjectSequenceNo']);
    subjectIconText = json['SubjectIconText'];
    subjectColor = json['SubjectbgColor'];
    isDeleted = json['IsDeleted'];
    isNew = json['IsNew'];
  }

  Map<String, dynamic> toJson() {
    final json = <String, dynamic>{};
    json['SubjectCode'] = subjectCode;
    json['SubjectName'] = subjectName;
    json['SubjectDisplayName'] = subjectDisplayName;
    json['SubjectSequenceNo'] = subjectSequenceNo;
    json['SubjectIconText'] = subjectIconText;
    json['SubjectbgColor'] = subjectColor;
    json['IsDeleted'] = isDeleted == "true" ? '1' : '0';
    json['IsNew'] = isNew;
    return json;
  }
}

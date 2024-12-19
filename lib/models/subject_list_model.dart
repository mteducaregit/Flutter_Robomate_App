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
      {this.subjectCode,
      this.subjectName,
      this.subjectDisplayName,
      this.subjectSequenceNo,
      this.subjectIconText,
      this.subjectColor,
      this.percentage,
      this.isDeleted,
      this.isNew});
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

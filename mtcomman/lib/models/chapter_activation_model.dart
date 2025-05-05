class ChapterActivationModel {
  final List<ActivationDetails>? activationDetails;
  final String? ludt;

  ChapterActivationModel({this.activationDetails, this.ludt});

  ChapterActivationModel.fromJson(Map<String, dynamic> json)
      : activationDetails = (json['ActivationDetails'] as List?)
            ?.map((dynamic e) =>
                ActivationDetails.fromJson(e as Map<String, dynamic>))
            .toList(),
        ludt = json['ludt'] as String?;

  Map<String, dynamic> toJson() => {
        'ActivationDetails': activationDetails?.map((e) => e.toJson()).toList(),
        'ludt': ludt
      };
}

class ActivationDetails {
  final String? chapterCode;
  final bool? isLock;
  String? chapterDisplayName;
  String? subjectDisplayName;

  ActivationDetails(
      {this.chapterCode,
      this.isLock,
      this.chapterDisplayName,
      this.subjectDisplayName});

  ActivationDetails.fromJson(Map<String, dynamic> json)
      : chapterCode = json['ChapterCode'] as String?,
        isLock =
            (json['Status'] == "1" || json['Status'] == "true") ? true : false;

  Map<String, dynamic> toJson() =>
      {'ChapterCode': chapterCode, 'Status': isLock};

  setChapterDisplayName(String value) {
    chapterDisplayName = value;
  }

  setSubjectDisplayName(String value) {
    subjectDisplayName = value;
  }
}

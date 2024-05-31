class UserActivityContentDetailModel {
  String? userActivityIndividualID;
  String? userCode;
  String? centerCode;
  String? batchCode;
  String? productCode;
  String? productContentCode;
  String? accessDate;
  String? accessDuration;
  String? userActivitySummaryID;

  UserActivityContentDetailModel({
    this.userActivityIndividualID,
    this.userCode,
    this.centerCode,
    this.batchCode,
    this.productCode,
    this.productContentCode,
    this.accessDate,
    this.accessDuration,
    this.userActivitySummaryID,
  });

  factory UserActivityContentDetailModel.fromJson(Map<String, dynamic> json) {
    return UserActivityContentDetailModel(
      userActivityIndividualID: json['StudentContentActivityIndividualId'],
      userCode: json['UserCode'],
      centerCode: json['CenterCode'],
      batchCode: json['BatchCode'],
      productCode: json['ProductCode'],
      productContentCode: json['ProductContentCode'],
      accessDate: json['AccessDate'],
      accessDuration: json['AccessDuration'],
      userActivitySummaryID: json['StudentContentActivitySummaryId'],
    );
  }

  Map<String, dynamic> toJson() {
    final Map<String, dynamic> data = Map<String, dynamic>();
    data['StudentContentActivityIndividualId'] = this.userActivityIndividualID;
    data['UserCode'] = this.userCode;
    data['CenterCode'] = this.centerCode;
    data['BatchCode'] = this.batchCode;
    data['ProductCode'] = this.productCode;
    data['ProductContentCode'] = this.productContentCode;
    data['AccessDate'] = this.accessDate;
    data['AccessDuration'] = this.accessDuration;
    data['StudentContentActivitySummaryId'] = this.userActivitySummaryID;
    return data;
  }
}

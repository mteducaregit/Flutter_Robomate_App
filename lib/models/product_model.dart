import 'dart:convert';

import 'package:intl/intl.dart';

ProductModelResponse productModelResponseFromJson(String str) =>
    ProductModelResponse.fromJson(json.decode(str));

String productModelResponseToJson(ProductModelResponse data) =>
    json.encode(data.toJson());

class ProductModelResponse {
  List<ProductModel>? add;
  DateTime? ludt;
  bool? isUatUser;

  ProductModelResponse({
    this.add,
    this.ludt,
    this.isUatUser,
  });

  factory ProductModelResponse.fromJson(Map<String, dynamic> json) =>
      ProductModelResponse(
        add: json["add"] == null
            ? []
            : List<ProductModel>.from(
                json["add"]!.map((x) => ProductModel.fromJson(x))),
        ludt: json["ludt"] == null ? null : DateTime.parse(json["ludt"]),
        isUatUser: json["isUATUser"],
      );

  Map<String, dynamic> toJson() => {
        "add":
            add == null ? [] : List<dynamic>.from(add!.map((x) => x.toJson())),
        "ludt": ludt?.toIso8601String(),
        "isUATUser": isUatUser,
      };
}

class ProductModel {
  String? customerCode;
  String? userCode;
  String? productCode;
  String? productName;
  String? userProductCode;
  String? classProductCode;
  String? classProductName;
  String? assignedProductVersionId;
  DateTime? validityStartDate;
  DateTime? validityEndDateInitial;
  DateTime? validityEndDate;
  String? installationMedia;
  String? productPlatformCode;
  bool? isOnline;
  bool? isAssessment;
  String? courseCode;
  String? courseName;
  String? courseDisplayName;
  List<String>? subjectCodes;
  int? subscriptionType;
  bool? isSubScription;
  int? lectureScheduleType;
  bool? isGroupEnabled;
  bool? isStoreEnabled;
  bool? isDynamicTestEnabled;
  bool? isGroupNative;
  bool? isStoreNative;
  bool? isTestNative;
  bool? isShareShow;
  bool? isVideoSlowLoadingShow;
  bool? isBooksEnabled;
  bool? isPerformanceEnabled;
  bool? isSubjectivePaperUploadEnabled;
  bool? marketingAnalyticsAppsflyerEnabled;
  bool? isMessageEnabled;
  bool? isDownloadContentstructure;
  bool? isDownloadTest;
  bool? isDownloadLecture;
  bool? isDownloadTestActivation;
  bool? isReferalShow;
  int? savedvideoplayedcount;
  bool? isQrScannerShow;

  ProductModel({
    this.customerCode,
    this.userCode,
    this.productCode,
    this.productName,
    this.userProductCode,
    this.classProductCode,
    this.classProductName,
    this.assignedProductVersionId,
    this.validityStartDate,
    this.validityEndDateInitial,
    this.validityEndDate,
    this.installationMedia,
    this.productPlatformCode,
    this.isOnline,
    this.isAssessment,
    this.courseCode,
    this.courseName,
    this.courseDisplayName,
    this.subjectCodes,
    this.subscriptionType,
    this.isSubScription,
    this.lectureScheduleType,
    this.isGroupEnabled,
    this.isStoreEnabled,
    this.isDynamicTestEnabled,
    this.isGroupNative,
    this.isStoreNative,
    this.isTestNative,
    this.isShareShow,
    this.isVideoSlowLoadingShow,
    this.isBooksEnabled,
    this.isPerformanceEnabled,
    this.isSubjectivePaperUploadEnabled,
    this.marketingAnalyticsAppsflyerEnabled,
    this.isMessageEnabled,
    this.isDownloadContentstructure,
    this.isDownloadTest,
    this.isDownloadLecture,
    this.isDownloadTestActivation,
    this.isReferalShow,
    this.savedvideoplayedcount,
    this.isQrScannerShow,
  });

  factory ProductModel.fromJson(Map<String, dynamic> json) => ProductModel(
        customerCode: json["CustomerCode"],
        userCode: json["UserCode"],
        productCode: json["ProductCode"],
        productName: json["ProductName"],
        userProductCode: json["UserProductCode"],
        classProductCode: json["ClassProductCode"],
        classProductName: json["ClassProductName"],
        assignedProductVersionId: json["AssignedProductVersionId"],
        validityStartDate: json["ValidityStartDate"] == null
            ? null
            : DateFormat().parse(json["ValidityStartDate"]),
        validityEndDateInitial: json["ValidityEndDateInitial"] == null
            ? null
            : DateTime.parse(json["ValidityEndDateInitial"]),
        validityEndDate: json["ValidityEndDate"] == null
            ? null
            : DateTime.parse(json["ValidityEndDate"]),
        installationMedia: json["InstallationMedia"],
        productPlatformCode: json["ProductPlatformCode"],
        isOnline: json["IsOnline"],
        isAssessment: json["IsAssessment"],
        courseCode: json["CourseCode"],
        courseName: json["CourseName"],
        courseDisplayName: json["CourseDisplayName"],
        subjectCodes: json["SubjectCodes"] == null
            ? []
            : List<String>.from(json["SubjectCodes"]!.map((x) => x)),
        subscriptionType: json["SubscriptionType"],
        isSubScription: json["IsSubScription"],
        lectureScheduleType: json["lecture_schedule_type"],
        isGroupEnabled: json["isGroupEnabled"],
        isStoreEnabled: json["isStoreEnabled"],
        isDynamicTestEnabled: json["isDynamicTestEnabled"],
        isGroupNative: json["isGroupNative"],
        isStoreNative: json["isStoreNative"],
        isTestNative: json["isTestNative"],
        isShareShow: json["is_share_show"],
        isVideoSlowLoadingShow: json["is_video_slow_loading_show"],
        isBooksEnabled: json["isBooksEnabled"],
        isPerformanceEnabled: json["isPerformanceEnabled"],
        isSubjectivePaperUploadEnabled: json["isSubjectivePaperUploadEnabled"],
        marketingAnalyticsAppsflyerEnabled:
            json["marketing_analytics_appsflyer_enabled"],
        isMessageEnabled: json["isMessageEnabled"],
        isDownloadContentstructure: json["is_download_contentstructure"],
        isDownloadTest: json["is_download_test"],
        isDownloadLecture: json["is_download_lecture"],
        isDownloadTestActivation: json["is_download_test_activation"],
        isReferalShow: json["is_referal_show"],
        savedvideoplayedcount: json["savedvideoplayedcount"],
        isQrScannerShow: json["is_qr_scanner_show"],
      );

  Map<String, dynamic> toJson() => {
        "CustomerCode": customerCode,
        "UserCode": userCode,
        "ProductCode": productCode,
        "ProductName": productName,
        "UserProductCode": userProductCode,
        "ClassProductCode": classProductCode,
        "ClassProductName": classProductName,
        "AssignedProductVersionId": assignedProductVersionId,
        "ValidityStartDate": validityStartDate?.toIso8601String(),
        "ValidityEndDateInitial": validityEndDateInitial?.toIso8601String(),
        "ValidityEndDate": validityEndDate?.toIso8601String(),
        "InstallationMedia": installationMedia,
        "ProductPlatformCode": productPlatformCode,
        "IsOnline": isOnline,
        "IsAssessment": isAssessment,
        "CourseCode": courseCode,
        "CourseName": courseName,
        "CourseDisplayName": courseDisplayName,
        "SubjectCodes": subjectCodes == null
            ? []
            : List<dynamic>.from(subjectCodes!.map((x) => x)),
        "SubscriptionType": subscriptionType,
        "IsSubScription": isSubScription,
        "lecture_schedule_type": lectureScheduleType,
        "isGroupEnabled": isGroupEnabled,
        "isStoreEnabled": isStoreEnabled,
        "isDynamicTestEnabled": isDynamicTestEnabled,
        "isGroupNative": isGroupNative,
        "isStoreNative": isStoreNative,
        "isTestNative": isTestNative,
        "is_share_show": isShareShow,
        "is_video_slow_loading_show": isVideoSlowLoadingShow,
        "isBooksEnabled": isBooksEnabled,
        "isPerformanceEnabled": isPerformanceEnabled,
        "isSubjectivePaperUploadEnabled": isSubjectivePaperUploadEnabled,
        "marketing_analytics_appsflyer_enabled":
            marketingAnalyticsAppsflyerEnabled,
        "isMessageEnabled": isMessageEnabled,
        "is_download_contentstructure": isDownloadContentstructure,
        "is_download_test": isDownloadTest,
        "is_download_lecture": isDownloadLecture,
        "is_download_test_activation": isDownloadTestActivation,
        "is_referal_show": isReferalShow,
        "savedvideoplayedcount": savedvideoplayedcount,
        "is_qr_scanner_show": isQrScannerShow,
      };
}

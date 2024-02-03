import 'dart:convert';

import 'package:intl/intl.dart';
import 'package:robomate/helpers/app_common.dart';

import '../utils/enums/sub_scription_type.dart';

ProductModelResponse productModelResponseFromJson(String str) =>
    ProductModelResponse.fromJson(json.decode(str));

String productModelResponseToJson(ProductModelResponse data) =>
    json.encode(data.toJson());

class ProductModelResponse {
  List<ProductModel>? addList;
  List<ProductModel>? updateList;
  DateTime? ludt;
  bool? isUatUser;

  ProductModelResponse({
    this.addList,
    this.updateList,
    this.ludt,
    this.isUatUser,
  });

  factory ProductModelResponse.fromJson(Map<String, dynamic> json) =>
      ProductModelResponse(
        addList: json["add"] == null
            ? []
            : List<ProductModel>.from(
                json["add"]!.map((x) => ProductModel.fromJson(x))),
        updateList: json["upd"] == null
            ? []
            : List<ProductModel>.from(
                json["add"]!.map((x) => ProductModel.fromJson(x))),
        ludt: json["ludt"] == null
            ? null
            : DateFormat("yyyy-MM-dd HH:mm:ss").parse(json["ludt"]),
        isUatUser: json["isUATUser"],
      );

  Map<String, dynamic> toJson() => {
        "add": addList == null
            ? []
            : List<dynamic>.from(addList!.map((x) => x.toJson())),
        "upd": updateList == null
            ? []
            : List<dynamic>.from(updateList!.map((x) => x.toJson())),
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
  bool? isMonthlySubscription = false;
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
    this.isMonthlySubscription,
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
            : DateTime.parse(json["ValidityStartDate"]),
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
        isMonthlySubscription: json["IsSubScription"],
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
        "IsSubScription": isMonthlySubscription,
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

  // To fetch Data from local DB
  factory ProductModel.fromMap(Map<String, dynamic> json) => ProductModel(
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
            : DateFormat("yyyy-MM-dd HH:mm:ss")
                .parse(json["ValidityStartDate"]),
        validityEndDateInitial: json["ValidityEndDateInitial"] == null
            ? null
            : DateFormat("yyyy-MM-dd HH:mm:ss")
                .parse(json["ValidityEndDateInitial"]),
        validityEndDate: json["ValidityEndDate"] == null
            ? null
            : DateFormat("yyyy-MM-dd HH:mm:ss").parse(json["ValidityEndDate"]),
        installationMedia: json["InstallationMedia"],
        productPlatformCode: json["ProductPlatformCode"],
        isOnline: json["IsOnline"] == 1 ? true : false,
        isAssessment: json["IsAssessment"] == 1 ? true : false,
        courseCode: json["CourseCode"],
        courseName: json["CourseName"],
        courseDisplayName: json["CourseDisplayName"],
        subjectCodes: json["SubjectCodes"] == null
            ? []
            : List<String>.from(
                jsonDecode(json["SubjectCodes"]!).map((x) => x)),
        subscriptionType: json["SubscriptionType"],
        isMonthlySubscription: json["IsSubScription"] == 1 ? true : false,
        lectureScheduleType: json["lecture_schedule_type"],
        isGroupEnabled: json["isGroupEnabled"] == 1 ? true : false,
        isStoreEnabled: json["isStoreEnabled"] == 1 ? true : false,
        isDynamicTestEnabled: json["isDynamicTestEnabled"] == 1 ? true : false,
        isGroupNative: json["isGroupNative"] == 1 ? true : false,
        isStoreNative: json["isStoreNative"] == 1 ? true : false,
        isTestNative: json["isTestNative"] == 1 ? true : false,
        isShareShow: json["is_share_show"] == 1 ? true : false,
        isVideoSlowLoadingShow:
            json["is_video_slow_loading_show"] == 1 ? true : false,
        isBooksEnabled: json["isBooksEnabled"] == 1 ? true : false,
        isPerformanceEnabled: json["isPerformanceEnabled"] == 1 ? true : false,
        isSubjectivePaperUploadEnabled:
            json["isSubjectivePaperUploadEnabled"] == 1 ? true : false,
        marketingAnalyticsAppsflyerEnabled:
            json["marketing_analytics_appsflyer_enabled"] == 1 ? true : false,
        isMessageEnabled: json["isMessageEnabled"] == 1 ? true : false,
        isDownloadContentstructure:
            json["is_download_contentstructure"] == 1 ? true : false,
        isDownloadTest: json["is_download_test"] == 1 ? true : false,
        isDownloadLecture: json["is_download_lecture"] == 1 ? true : false,
        isDownloadTestActivation:
            json["is_download_test_activation"] == 1 ? true : false,
        isReferalShow: json["is_referal_show"] == 1 ? true : false,
        savedvideoplayedcount: json["savedvideoplayedcount"],
        isQrScannerShow: json["is_qr_scanner_show"] == 1 ? true : false,
      );

  Map<String, dynamic> toMap() => {
        "CustomerCode": customerCode,
        "UserCode": userCode,
        "ProductCode": productCode,
        "ProductName": productName,
        "UserProductCode": userProductCode,
        "ClassProductCode": classProductCode,
        "ClassProductName": classProductName,
        "AssignedProductVersionId": assignedProductVersionId,
        "ValidityStartDate": validityStartDate != null
            ? DateFormat("yyyy-MM-dd HH:mm:ss").format(validityStartDate!)
            : null,
        "ValidityEndDateInitial": validityEndDateInitial != null
            ? DateFormat("yyyy-MM-dd HH:mm:ss").format(validityEndDateInitial!)
            : null,
        "ValidityEndDate": validityEndDate != null
            ? DateFormat("yyyy-MM-dd HH:mm:ss").format(validityEndDate!)
            : null,
        "InstallationMedia": installationMedia,
        "ProductPlatformCode": productPlatformCode,
        "IsOnline": isOnline != null ? isOnline!.toInt() : 0,
        "IsAssessment": isAssessment != null ? isAssessment!.toInt() : 0,
        "CourseCode": courseCode,
        "CourseName": courseName,
        "CourseDisplayName": courseDisplayName,
        "SubjectCodes": subjectCodes == null
            ? []
            : jsonEncode(List<dynamic>.from(subjectCodes!.map((x) => x))),
        "SubscriptionType": subscriptionType,
        "IsSubScription":
            isMonthlySubscription != null ? isMonthlySubscription!.toInt() : 0,
        "lecture_schedule_type": lectureScheduleType,
        "isGroupEnabled": isGroupEnabled != null ? isGroupEnabled!.toInt() : 0,
        "isStoreEnabled": isStoreEnabled != null ? isStoreEnabled!.toInt() : 0,
        "isDynamicTestEnabled":
            isDynamicTestEnabled != null ? isDynamicTestEnabled!.toInt() : 0,
        "isGroupNative": isGroupNative != null ? isGroupNative!.toInt() : 0,
        "isStoreNative": isStoreNative != null ? isStoreNative!.toInt() : 0,
        "isTestNative": isTestNative != null ? isTestNative!.toInt() : 0,
        "is_share_show": isShareShow != null ? isShareShow!.toInt() : 0,
        "is_video_slow_loading_show": isVideoSlowLoadingShow,
        "isBooksEnabled": isBooksEnabled != null ? isBooksEnabled!.toInt() : 0,
        "isPerformanceEnabled":
            isPerformanceEnabled != null ? isPerformanceEnabled!.toInt() : 0,
        "isSubjectivePaperUploadEnabled": isSubjectivePaperUploadEnabled != null
            ? isSubjectivePaperUploadEnabled!.toInt()
            : 0,
        "marketing_analytics_appsflyer_enabled":
            marketingAnalyticsAppsflyerEnabled != null
                ? marketingAnalyticsAppsflyerEnabled!.toInt()
                : 0,
        "isMessageEnabled":
            isMessageEnabled != null ? isMessageEnabled!.toInt() : 0,
        "is_download_contentstructure": isDownloadContentstructure != null
            ? isDownloadContentstructure!.toInt()
            : 0,
        "is_download_test":
            isDownloadTest != null ? isDownloadTest!.toInt() : 0,
        "is_download_lecture":
            isDownloadLecture != null ? isDownloadLecture!.toInt() : 0,
        "is_download_test_activation": isDownloadTestActivation != null
            ? isDownloadTestActivation!.toInt()
            : 0,
        "is_referal_show": isReferalShow != null ? isReferalShow!.toInt() : 0,
        "savedvideoplayedcount": savedvideoplayedcount,
        "is_qr_scanner_show":
            isQrScannerShow != null ? isQrScannerShow!.toInt() : 0,
      };

  String? getSubscriptionType() {
    if (SubScriptionType != null) {
      return SubScriptionType.MTCLASSROOM.getValue == subscriptionType
          ? SubScriptionType.MTCLASSROOM.getStringName
          : SubScriptionType.PRIMIUM.getValue == subscriptionType
              ? SubScriptionType.PRIMIUM.getStringName
              : SubScriptionType.PRIMIUMPLUS.getValue == subscriptionType
                  ? SubScriptionType.PRIMIUMPLUS.getStringName
                  : SubScriptionType.PRIMIUM.getStringName;
    }
    return SubScriptionType.PRIMIUM.getStringName;
  }
}

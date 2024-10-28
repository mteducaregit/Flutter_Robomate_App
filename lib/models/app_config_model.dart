import 'dart:convert';

AppConfigurationResponse appConfigurationResponseFromJson(String str) =>
    AppConfigurationResponse.fromJson(json.decode(str));

String appConfigurationResponseToJson(AppConfigurationResponse data) =>
    json.encode(data.toJson());

class AppConfigurationResponse {
  AppConfigurationModel? config;

  AppConfigurationResponse({
    this.config,
  });

  factory AppConfigurationResponse.fromJson(Map<String, dynamic> json) =>
      AppConfigurationResponse(
        config: json["config"] == null
            ? null
            : AppConfigurationModel.fromJson(json["config"]),
      );

  Map<String, dynamic> toJson() => {
        "config": config?.toJson(),
      };
}

class AppConfigurationModel {
  String? apiRootUrl;
  bool? isEbookEnable;
  bool? isEStoreEnable;
  bool? isDummyEbookEnable;
  bool? eStoreNative;
  String? storeUrl;
  String? storeUrlRenew;
  String? storeUrlDynamicTest;
  bool? groupNative;
  String? groupUrl;
  bool? dynamicTestNative;
  String? dynamicTestUrl;
  String? noOfDaysAttendanceAllowed;
  String? vNotesMinimumPosition;
  String? externalTestSolutionPath;
  String? otpWaitingTime;
  bool? isDownloadContentStructure;
  bool? isDownloadTest;
  bool? isDownloadLecture;
  bool? isDownloadTestActivation;
  String? lectureScheduleType;
  bool? isReferralShow;
  int? savedVideoPlayedCount;
  DateTime? today;
  bool? portraitMode;

  AppConfigurationModel({
    this.apiRootUrl,
    this.isEbookEnable,
    this.isEStoreEnable,
    this.isDummyEbookEnable,
    this.eStoreNative,
    this.storeUrl,
    this.storeUrlRenew,
    this.storeUrlDynamicTest,
    this.groupNative,
    this.groupUrl,
    this.dynamicTestNative,
    this.dynamicTestUrl,
    this.noOfDaysAttendanceAllowed,
    this.vNotesMinimumPosition,
    this.externalTestSolutionPath,
    this.otpWaitingTime,
    this.isDownloadContentStructure,
    this.isDownloadTest,
    this.isDownloadLecture,
    this.isDownloadTestActivation,
    this.lectureScheduleType,
    this.isReferralShow,
    this.savedVideoPlayedCount,
    this.today,
    this.portraitMode,
  });

  factory AppConfigurationModel.fromJson(Map<String, dynamic> json) =>
      AppConfigurationModel(
        apiRootUrl: json["apirooturl"],
        isEbookEnable: json["is_ebook_enable"],
        isEStoreEnable: json["is_estore_enable"],
        isDummyEbookEnable: json["is_dummy_ebook_enable"],
        eStoreNative: json["estore_native"],
        storeUrl: json["store_url"],
        storeUrlRenew: json["store_url_renew"],
        storeUrlDynamicTest: json["store_url_dynamic_test"],
        groupNative: json["group_native"],
        groupUrl: json["group_url"],
        dynamicTestNative: json["dynamic_test_native"],
        dynamicTestUrl: json["dynamic_test_url"],
        noOfDaysAttendanceAllowed: json["no_of_days_attendance_allowed"],
        vNotesMinimumPosition: json["vnotes_minimum_position"],
        externalTestSolutionPath: json["external_test_solution_path"],
        otpWaitingTime: json["otp_waiting_time"],
        isDownloadContentStructure: json["is_download_contentstructure"],
        isDownloadTest: json["is_download_test"],
        isDownloadLecture: json["is_download_lecture"],
        isDownloadTestActivation: json["is_download_test_activation"],
        lectureScheduleType: json["lecture_schedule_type"],
        isReferralShow: json["is_referal_show"],
        savedVideoPlayedCount: json["saved_video_played_count"],
        today: json.containsKey("today") && json["today"] != null
            ? DateTime.tryParse(json["today"])
            : null,
        portraitMode: json["portrait_mode"],
      );

  Map<String, dynamic> toJson() => {
        "apirooturl": apiRootUrl,
        "is_ebook_enable": isEbookEnable,
        "is_estore_enable": isEStoreEnable,
        "is_dummy_ebook_enable": isDummyEbookEnable,
        "estore_native": eStoreNative,
        "store_url": storeUrl,
        "store_url_renew": storeUrlRenew,
        "store_url_dynamic_test": storeUrlDynamicTest,
        "group_native": groupNative,
        "group_url": groupUrl,
        "dynamic_test_native": dynamicTestNative,
        "dynamic_test_url": dynamicTestUrl,
        "no_of_days_attendance_allowed": noOfDaysAttendanceAllowed,
        "vnotes_minimum_position": vNotesMinimumPosition,
        "external_test_solution_path": externalTestSolutionPath,
        "otp_waiting_time": otpWaitingTime,
        "is_download_contentstructure": isDownloadContentStructure,
        "is_download_test": isDownloadTest,
        "is_download_lecture": isDownloadLecture,
        "is_download_test_activation": isDownloadTestActivation,
        "lecture_schedule_type": lectureScheduleType,
        "is_referal_show": isReferralShow,
        "saved_video_played_count": savedVideoPlayedCount,
        "today": today?.toIso8601String(),
        "portrait_mode": portraitMode,
      };
}

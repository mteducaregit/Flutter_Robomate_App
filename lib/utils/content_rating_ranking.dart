// ignore_for_file: public_member_api_docs, sort_constructors_first
import 'dart:convert';
import 'dart:io';

import 'package:connectivity_plus/connectivity_plus.dart';
import 'package:flutter/foundation.dart';
import 'package:intl/intl.dart';
import 'package:path_provider/path_provider.dart';
import 'package:robomate/helpers/db_helper/course_db_helper.dart';
import 'package:robomate/ui/workmanager/work_manager_service.dart';
import 'package:sprintf/sprintf.dart';

import 'package:robomate/bloc/home_bloc.dart';
import 'package:robomate/helpers/app_common.dart';
import 'package:robomate/models/free_course_model.dart';
import 'package:robomate/repository/home_repo.dart';
import 'package:robomate/storage/app_shared_pref.dart';
import 'package:robomate/utils/enums/sub_scription_type.dart';
import 'package:robomate/utils/session_manager.dart';
import 'package:robomate/utils/utils.dart';
import 'package:sqflite/sqflite.dart';

class ContentRatingRanking {
  ContentRatingRanking({required this.pref, required this.homeRepository});
  bool subscribeButton = false;
  String courseName = "-";
  String subscribeButtonText = "BUY";
  String? subscriptionRemaining = "Freemium";
  bool isSubscriptionExpired = false;
  bool qrScannerEnable = false;
  HomeStatus status = HomeStatus.invalid;
  DateTime now = DateTime.now();
  DateFormat formatter = DateFormat('yyyy-MM-dd');
  DateFormat formateYYYYMMDDHHMMSS = DateFormat('yyyy-MM-ddTHH:mm:ss');

  final AppSharedPref pref;
  final HomeRepository homeRepository;

  Future<void> getContentRatingAndTestRanking() async {
    bool isSubscriptionExpired = false;
    String subscriptionRemaining = "Freemium";
    try {
      isSubscriptionExpired = false;
      pref.isProductSubScripted = false;
      subscriptionRemaining = "Freemium";
      final connectivityResult = await (Connectivity().checkConnectivity());
      if (connectivityResult != ConnectivityResult.none) {
        if (SessionManager.instance.selectedProduct.getSubscriptionType() !=
            SubScriptionType.MTCLASSROOM.getStringName) {
          if (SessionManager.instance.selectedProduct.getSubscriptionType() ==
              SubScriptionType.PRIMIUM.getStringName) {
            await getFreeCourseList(
                    SessionManager.instance.userModel.userCode.toString())
                .then((value) {
              checkAndChangeStartEndProductDate();
            });
          } else {
            var strToday = formatter.format(now);
            try {
              DateTime? date = (pref.productEndDate?.contains('T') ?? false)
                  ? formateYYYYMMDDHHMMSS.parse(pref.productEndDate!)
                  : formatter.parse(pref.productEndDate!);
              var difference = now.getDateDiff(
                  strToday, formatter.format(date), "yyyy-MM-dd");
              subscribeButton = true;
              difference > 1
                  ? (difference < 16
                      ? subscriptionRemaining = sprintf(
                          "Your subscription ends in  %1\$s days.",
                          [difference])
                      : subscribeButton = false)
                  : {
                      if (difference == 1)
                        {
                          subscriptionRemaining =
                              "Your subscription ends today."
                        }
                      else
                        {
                          isSubscriptionExpired = true,
                          pref.isProductSubScripted = true,
                          subscriptionRemaining =
                              "Your subscription has Expired."
                        }
                    };
              pref.subscribeButtonText = subscribeButtonText;

              if (pref.selectedProduct != null) {
                courseName = pref.selectedProduct!.courseName!;
              }
              status = HomeStatus.valid;
              subscribeButton = subscribeButton;
              subscriptionRemaining = subscriptionRemaining;
              isSubscriptionExpired = isSubscriptionExpired;
            } catch (e) {
              if (kDebugMode) {
                AppLogger.log(e.toString());
              }
            }
          }
        } else {
          takeActionAccordingToNotificationData();
          pref.isProductSubScripted = false;

          status = HomeStatus.valid;
          subscribeButton = false;
          isSubscriptionExpired = false;
          subscriptionRemaining =
              SessionManager.instance.selectedProduct.getSubscriptionType()!;
        }
        bool? isReferal = SessionManager.instance.selectedProduct.productCode ==
                SessionManager.instance.selectedProduct.courseCode
            ? pref.appConfiguration?.config?.isReferralShow
            : pref.selectedProduct?.isReferalShow;
        if (isReferal != null && isReferal) {
          // service call for getting referal code and count
          // Referal Code Api Call here
          uploadUserActivityData();
          takeActionAccordingToNotificationData();
        }
      } else {
        if (SessionManager.instance.selectedProduct.getSubscriptionType() !=
            SubScriptionType.MTCLASSROOM.getStringName) {
          var totalSavedVideoCount =
              pref.appConfiguration?.config?.savedVideoPlayedCount ?? 10;
          var savedVideoCount =
              pref.selectedProduct?.savedvideoplayedcount ?? 0;
          if ((pref.selectedProduct?.isMonthlySubscription ?? false) &&
              savedVideoCount > totalSavedVideoCount) {
            //no internet container visible
            //hide MainScroller
            //hide SubjectScroller
            // FIXME : alert
            // showSingleButtonWithIconAlertDialog(context);
          } else {
            try {
              var strToday = formatter.format(now);
              DateTime? date;
              date = (pref.productEndDate?.contains('T') ?? false)
                  ? formateYYYYMMDDHHMMSS.parse(pref.productEndDate!)
                  : formatter.parse(pref.productEndDate!);
              var difference = now.getDateDiff(
                  strToday, formatter.format(date), "yyyy-MM-dd");
              subscribeButton = true;
              difference > 1
                  ? (difference < 16
                      ? subscriptionRemaining = sprintf(
                          "Your subscription ends in  %1\$s days.",
                          [difference])
                      : subscribeButton = false)
                  : {
                      if (difference == 1)
                        {
                          subscriptionRemaining =
                              "Your subscription ends today."
                        }
                      else
                        {
                          isSubscriptionExpired = true,
                          pref.isProductSubScripted = true,
                          subscriptionRemaining =
                              "Your subscription has Expired."
                        }
                    };

              status = HomeStatus.valid;
              subscribeButton = subscribeButton;
              subscriptionRemaining = subscriptionRemaining;
              isSubscriptionExpired = isSubscriptionExpired;
            } catch (e) {
              if (kDebugMode) {
                AppLogger.log(e.toString());
              }
            }
          }
        }
      }
      try {
        if (pref.isProductSubScripted == true) {
          var emailId = pref.userEmail;

          Map<String, dynamic> eventValue = {
            "af_customer_user_id": pref.userModel?.userCode,
            "user_email": "xxxx${emailId?.substring(4)}",
            "category_name": pref.selectedCourseCategory?.name,
            "course_selected": pref.selectedProduct?.courseDisplayName
          };
          Utils.AFLogEvent("trial_period_expired", eventValue);
          Utils.FALogEvent("trial_period_expired", eventValue);
        }
      } catch (e) {}
    } catch (e) {
      if (kDebugMode) {
        AppLogger.log(e.toString());
      }
      rethrow;
    }
  }

  Future<bool> getFreeCourseList(String userCode) async {
    try {
      return await homeRepository.getFreeCourseList().then((response) async {
        pref.freeCourseListData = json.encode(response.data);
        return true;
      });
    } catch (e) {
      if (kDebugMode) {
        AppLogger.log(e.toString());
      }
      rethrow;
    }
  }

  Future<void> checkAndChangeStartEndProductDate() async {
    bool isQRScannerEnabled = false;
    var strFreeCourseData = pref.freeCourseListData;
    try {
      if (strFreeCourseData != null) {
        final data = json.decode(strFreeCourseData);
        FreeCourseModel freeCourse = FreeCourseModel.fromJson(data);

        var strToday = formatter.format(now);
        var videoViewCount = 0;
        var testViewCount = 0;
        var strValidityFilter = "D";
        if (freeCourse.ToDay != null) {
          strToday = freeCourse.ToDay!;
        }
        if (freeCourse.courses != null) {
          bool isFreemiumProduct = false;
          for (var course in freeCourse.courses!) {
            String? courseCode, startDate, endDate;
            bool isQrScannerShow = false;
            if (course.courseCode != null) {
              courseCode = course.courseCode;
            }
            if (course.endDate != null) {
              endDate = course.endDate;
            }
            if (course.startDate != null) {
              startDate = course.startDate;
            }
            if (course.FreeVideo != null) {
              videoViewCount = course.FreeVideo!;
            }
            if (course.FreeTest != null) {
              testViewCount = course.FreeTest!;
            }
            if (course.ValidateOn != null) {
              strValidityFilter = course.ValidateOn!;
            }
            if (course.isQrScannerShow != null) {
              isQrScannerShow = course.isQrScannerShow!;
              // write a logic for qr code enable
            }

            if (courseCode != null) {
              if (SessionManager.instance.selectedProduct.productCode ==
                  courseCode) {
                if (isQrScannerShow) {
                  isQRScannerEnabled = true;
                } else {
                  isQRScannerEnabled = false;
                }

                isFreemiumProduct = true;
                pref.userTestCount = testViewCount;
                pref.userVideoViewCount = videoViewCount;
                pref.productStartDate = startDate;
                pref.productEndDate = endDate;
                pref.courseValidityFilter = strValidityFilter;

                productAndCourseSame(
                  strValidityFilter,
                  strToday,
                  startDate,
                  endDate,
                  videoViewCount,
                  testViewCount,
                );
                break;
              }
            }
          }
          if (!isFreemiumProduct &&
              (SessionManager.instance.selectedProduct.getSubscriptionType() !=
                  SubScriptionType.MTCLASSROOM.getStringName)) {
            isNotFreemiumProduct(
              strValidityFilter,
              strToday,
              videoViewCount,
              testViewCount,
            );
          }
        } else {
          if (SessionManager.instance.selectedProduct.getSubscriptionType() !=
              SubScriptionType.MTCLASSROOM.getStringName) {
            isNotMtClassRoomProduct(
              strValidityFilter,
              strToday,
              videoViewCount,
              testViewCount,
            );
          }
        }
        pref.subscribeButtonText = subscribeButtonText;

        status = HomeStatus.valid;
        subscribeButton = subscribeButton;
        subscribeButtonText = subscribeButtonText;
        subscriptionRemaining = subscriptionRemaining;
        isSubscriptionExpired = isSubscriptionExpired;
        qrScannerEnable = isQRScannerEnabled;
      }
    } catch (e) {
      AppLogger.log("Error in checkAndChangeStartEndProductDate: $e");
    }
  }

  productAndCourseSame(
      String strValidityFilter,
      String strToday,
      String? startDate,
      String? endDate,
      int videoViewCount,
      int testViewCount) {
    try {
      if (strValidityFilter.equalsIgnoreCase("D")) {
        if (endDate == null) {
          subscribeButton = false;
          if (SessionManager.instance.selectedProduct.productCode ==
              SessionManager.instance.selectedProduct.courseCode) {
            subscriptionRemaining = "Freemium";
          } else {
            subscriptionRemaining =
                SessionManager.instance.selectedProduct.getSubscriptionType()!;
          }
        } else {
          var dateDifference = now.getDateDiff(strToday, endDate, "yyyy-MM-dd");
          subscribeButton = true;
          if (dateDifference > 1) {
            if (dateDifference < 16) {
              subscriptionRemaining = sprintf(
                  "Trial period ends in  %1\$s days.", [dateDifference]);
            } else {
              subscribeButton = false;
            }
          } else {
            if (dateDifference == 1) {
              subscriptionRemaining = "Trial period ends today.";
            } else {
              isSubscriptionExpired = true;
              pref.isProductSubScripted = true;
              subscriptionRemaining = "Trial period has expired.";
            }
          }
          subscribeButtonText = "BUY";
        }
      } else {
        subscribeButton = true;
        if (videoViewCount > 0 || testViewCount > 0) {
          isSubscriptionExpired = false;
          pref.isProductSubScripted = true;
          subscriptionRemaining = sprintf(
              "Trial videos (%1\$s) \n Tests (%2\$s) remaining",
              [videoViewCount, testViewCount]);
        } else {
          isSubscriptionExpired = true;
          pref.isProductSubScripted = true;
          subscriptionRemaining = "Your trial videos and tests have expired.";
        }
      }
    } catch (e) {
      AppLogger.log("Error in productAndCourseSame: $e");
    }
  }

  isNotFreemiumProduct(String strValidityFilter, String strToday,
      int videoViewCount, int testViewCount) {
    try {
      if (!(pref.selectedProduct?.isMonthlySubscription ?? false)) {
        subscribeButton = false;
      } else {
        subscribeButton = true;
      }
      strValidityFilter = "D";
      pref.courseValidityFilter = strValidityFilter;
      if (strValidityFilter.equalsIgnoreCase("D")) {
        try {
          var strDate = pref.productEndDate;
          if (strDate == null) {
            subscribeButton = false;
            if (pref.selectedProduct?.userCode ==
                pref.selectedProduct?.productCode) {
              subscriptionRemaining = "Freemium";
            } else {
              subscriptionRemaining = SessionManager.instance.selectedProduct
                  .getSubscriptionType()!;
            }
          } else {
            subscriptionRemaining =
                SessionManager.instance.selectedProduct.getSubscriptionType()!;

            DateTime date = (pref.productEndDate?.contains('T') ?? false)
                ? formateYYYYMMDDHHMMSS.parse(pref.productEndDate.toString())
                : formatter.parse(pref.productEndDate.toString());
            DateTime startDate = (pref.productStartDate?.contains('T') ?? false)
                ? formateYYYYMMDDHHMMSS.parse(pref.productStartDate.toString())
                : formatter.parse(pref.productStartDate.toString());

            var difference = now.getDateDiff(
                strToday.toString(), formatter.format(date), "yyyy-MM-dd");
            if (difference > 1) {
              if (difference < 16) {
                subscriptionRemaining = sprintf(
                    "Your subscription ends in  %1\$s days", [difference]);
              } else {
                subscribeButton = false;
              }
            } else {
              if (difference == 1) {
                subscriptionRemaining = "Your subscription ends today.";
              } else {
                isSubscriptionExpired = true;
                pref.isProductSubScripted = true;
                pref.productStartDate = formatter.format(date);
                pref.productEndDate = formatter.format(startDate);
                subscriptionRemaining = "Your subscription has Expired.";
              }
            }
            subscribeButtonText = "Renew";
          }
        } catch (e) {
          if (kDebugMode) {
            AppLogger.log(e.toString());
          }
        }
      } else {
        if (videoViewCount > 0 || testViewCount > 0) {
          isSubscriptionExpired = false;
          pref.isProductSubScripted = false;
          subscriptionRemaining = sprintf(
              "Trial videos (%1\$s) \n Tests (%2\$s) remaining",
              [videoViewCount, testViewCount]);
        } else {
          isSubscriptionExpired = true;
          pref.isProductSubScripted = true;
          subscriptionRemaining = "Your trial videos and tests have expired.";
        }
      }
    } catch (e) {
      AppLogger.log("Error in isNotFreemiumProduct: $e");
    }
  }

  isNotMtClassRoomProduct(String strValidityFilter, String strToday,
      int videoViewCount, int testViewCount) {
    try {
      if (!(SessionManager.instance.selectedProduct.isMonthlySubscription ??
          false)) {
        subscribeButton = false;
      } else {
        subscribeButton = true;
      }
      strValidityFilter = "D";
      pref.courseValidityFilter = strValidityFilter;
      if (strValidityFilter.equalsIgnoreCase("D")) {
        try {
          String? strDate = pref.productEndDate;
          if (strDate == null) {
            subscribeButton = false;
            subscriptionRemaining =
                SessionManager.instance.selectedProduct.getSubscriptionType()!;
          } else {
            DateTime date = (strDate.contains('T'))
                ? formateYYYYMMDDHHMMSS.parse(strDate)
                : formatter.parse(strDate);

            DateTime startdate = (pref.productStartDate?.contains('T') ?? false)
                ? formateYYYYMMDDHHMMSS.parse(pref.productStartDate!)
                : formatter.parse(pref.productStartDate!);

            DateTime filter = DateTime.now();
            var difference = filter.getDateDiff(
                strToday, formatter.format(date), "yyyy-MM-dd");
            if (difference > 1) {
              if (difference < 16) {
                subscriptionRemaining = sprintf(
                    "Your subscription ends in  %1\$s days", [difference]);
              } else {
                subscribeButton = false;
              }
            } else {
              if (difference == 1) {
                subscriptionRemaining = "Your subscription ends today.";
              } else {
                isSubscriptionExpired = true;
                pref.isProductSubScripted = true;
                pref.productStartDate = formatter.format(startdate);
                pref.productEndDate = formatter.format(date);
                subscriptionRemaining = "Your subscription has Expired.";
              }
            }
          }
        } catch (e) {
          if (kDebugMode) {
            AppLogger.log(e.toString());
          }
        }
      } else {
        if (videoViewCount > 0 || testViewCount > 0) {
          isSubscriptionExpired = false;
          pref.isProductSubScripted = true;
          subscriptionRemaining = sprintf(
              "Trial videos (%1\$s) \n Tests (%2\$s) remaining",
              [videoViewCount, testViewCount]);
        } else {
          isSubscriptionExpired = true;
          pref.isProductSubScripted = true;
          subscriptionRemaining = "Your trial videos and tests have expired.";
        }
      }
    } catch (e) {
      AppLogger.log("Error in isNotMtClassRoomProduct: $e");
    }
  }

  void takeActionAccordingToNotificationData() {}

  void uploadUserActivityData() {
    fetchActivityData();
  }

  Future<void> fetchActivityData() async {
    CourseDBHelper.dbPath = await getProductDatabasePath() ?? '';
    CourseDBHelper.dbName =
        '${SessionManager.instance.selectedProduct.productCode}.db';

    await CourseDBHelper.checkAndClearUnwantedActivityData();
    AppLogger.log("fetchActivityData");
    getStudentActivityDataUploadStatus();
  }

  Future<String?> getProductDatabasePath() async {
    // try {
    String? externalDir = await getDatabasesPath();
    if (Platform.isIOS) {
      externalDir = (await getApplicationSupportDirectory()).path;
    }
    String directory =
        "$externalDir${Platform.pathSeparator}${SessionManager.instance.selectedProduct.productCode}";
    AppLogger.log("getProductDatabasePath directory:$directory");
    return directory;
    // } catch (e) {
    //   AppLogger.log(e.toString());
    //   return null;
    // }
  }

  getStudentActivityDataUploadStatus() async {
    List<bool> activityStatus =
        await CourseDBHelper.getStudentActivityDataUploadStatus(
            SessionManager.instance.userModel.userCode ?? "");
    bool isUploadActivityStatus = activityStatus.elementAtOrNull(0) ?? false;
    bool testUploadStatus = activityStatus.elementAtOrNull(1) ?? false;
    bool lectureUploadStatus = activityStatus.elementAtOrNull(2) ?? false;
    bool vNoteUploadStatus = activityStatus.elementAtOrNull(3) ?? false;

    AppLogger.log("getStudentActivityDataUploadStatus");
    if (isUploadActivityStatus) {
      WorkManagerService.instance.handleActionUploadUserActivity(
        productContentCode: "",
        productCode: SessionManager.instance.selectedProduct.productCode,
        userCode: SessionManager.instance.userModel.userCode,
      );
    }
    if (testUploadStatus) {
      WorkManagerService.instance.handleActionUploadUserTest(
        testCode: "",
        userCode: SessionManager.instance.userModel.userCode,
      );
    }
    if (lectureUploadStatus) {
      WorkManagerService.instance.handleActionUploadUserLecture(
        lectureCode: "",
        userCode: SessionManager.instance.userModel.userCode,
      );
    }
    if (vNoteUploadStatus) {
      WorkManagerService.instance.handleActionVNoteUpload(
        courseCode: SessionManager.instance.selectedProduct.courseCode,
        productCode: "",
        userCode: SessionManager.instance.userModel.userCode,
      );
    }

    bool isUserContentStructureDownload =
        SessionManager.instance.selectedProduct.isDownloadContentstructure ??
            false;
    bool isUserTestDownload =
        SessionManager.instance.selectedProduct.isDownloadTest ?? false;
    bool isUserTestActivationDownload =
        SessionManager.instance.selectedProduct.isDownloadTestActivation ??
            false;
    bool isUserLectureScheduleDownload =
        SessionManager.instance.selectedProduct.isDownloadLecture ?? false;

    if (isUserContentStructureDownload) {
      WorkManagerService.instance.handleActionDownloadContentStructure(
        courseCode: SessionManager.instance.selectedProduct.courseCode,
        productCode: "",
        userCode: SessionManager.instance.userModel.userCode,
      );
    }

    if (isUserTestDownload) {
      WorkManagerService.instance.handleActionDownloadTest(
        courseCode: SessionManager.instance.selectedProduct.courseCode,
        productCode: SessionManager.instance.selectedProduct.productCode,
        userCode: SessionManager.instance.userModel.userCode,
      );
    }
    if (isUserLectureScheduleDownload) {
      WorkManagerService.instance.handleActionDownloadTest(
        courseCode: SessionManager.instance.selectedProduct.courseCode,
        productCode: SessionManager.instance.selectedProduct.productCode,
        userCode: SessionManager.instance.userModel.userCode,
      );
    }
    if (isUserTestActivationDownload) {
      WorkManagerService.instance.handleActionTestActivation(
        courseCode: SessionManager.instance.selectedProduct.courseCode,
        productCode: SessionManager.instance.selectedProduct.productCode,
        userCode: SessionManager.instance.userModel.userCode,
      );
    }
  }
}

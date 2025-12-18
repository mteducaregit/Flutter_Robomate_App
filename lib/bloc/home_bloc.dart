import 'dart:async';
import 'dart:convert';
import 'dart:io';

import 'package:app_settings/app_settings.dart';
import 'package:archive/archive.dart';
import 'package:connectivity_plus/connectivity_plus.dart';
import 'package:dio/dio.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';
import 'package:intl/intl.dart';
import 'package:mtcomman/helpers/db_helper/db_helper.dart';
import 'package:path/path.dart' as path;
import 'package:path_provider/path_provider.dart';
import 'package:mtcomman/helpers/app_common.dart';
import 'package:mtcomman/helpers/db_helper/course_db_helper.dart';
import 'package:mtcomman/models/banner_model.dart';
import 'package:mtcomman/models/course_model.dart';
import 'package:mtcomman/models/course_path_model.dart';
import 'package:mtcomman/models/demo_video_model.dart';
import 'package:mtcomman/models/live_stats_model.dart';
import 'package:robomate/repository/home_repo.dart';
import 'package:robomate/ui/workmanager/work_manager_service.dart';
import 'package:mtcomman/utils/enums/sub_scription_type.dart';
import 'package:mtcomman/utils/mt_constants.dart';
import 'package:mtcomman/utils/session_manager.dart';
import 'package:mtcomman/utils/utils.dart';
import 'package:sprintf/sprintf.dart';
import 'package:sqflite/sqflite.dart';
import 'package:mtcomman/helpers/app_message.dart';
import 'package:mtcomman/models/book_category_model.dart';
import 'package:mtcomman/models/book_list_model.dart';
import 'package:mtcomman/models/chapter_activation_model.dart';
import 'package:mtcomman/models/free_course_model.dart';
import 'package:mtcomman/models/product_model.dart';
import 'package:mtcomman/models/request_content_model.dart';
import 'package:mtcomman/models/subject_list_model.dart';
import 'package:mtcomman/network/endpoints.dart';
import '../repository/auth_repo.dart';
import 'package:mtcomman/utils/course_db_table_column.dart';
import 'package:mtcomman/bloc/base_bloc.dart';

enum HomeStatus {
  invalid,
  valid,
}

// State
class HomeState {
  HomeStatus status;
  final List<Tbcnt> tbcntList;
  final List<Tblst> tblistList;
  final List<SubjectListModel>? subjectList;
  int selectedTbListIndex = 0;
  int liveStatusBlinkCurrentIndex = 0;
  String? courseCode = '';
  String? productCode = '';
  bool subscribeButton = false;
  String? subscribeButtonText = "BUY";
  String? subscriptionRemaining = "N/A";
  bool isSubscriptionExpired = false;
  bool qrScannerEnabled = false;
  bool isReferal = false;
  bool syncCountIsVisible = false;
  String? syncCountValue;

  HomeState(
      {this.status = HomeStatus.invalid,
      this.tbcntList = const [],
      this.tblistList = const [],
      this.subjectList = const [],
      this.selectedTbListIndex = 0,
      this.liveStatusBlinkCurrentIndex = 0,
      this.courseCode = '',
      this.productCode = '',
      this.subscribeButton = false,
      this.subscribeButtonText = "N/A",
      this.subscriptionRemaining = "N/A",
      this.isSubscriptionExpired = false,
      this.qrScannerEnabled = false,
      this.isReferal = false,
      this.syncCountIsVisible = false,
      this.syncCountValue});

  HomeState copyWith(
      {HomeStatus? status,
      List<Tbcnt>? tbcntList,
      List<Tblst>? tblistList,
      List<SubjectListModel>? subjectList,
      int? selectedTbListIndex,
      int? liveStatusBlinkCurrentIndex,
      String? courseCode,
      String? productCode,
      bool? subscribeButton,
      String? subscribeButtonText,
      String? subscriptionRemaining,
      bool? isSubscriptionExpired,
      bool? qrScannerEnabled,
      bool? isReferal,
      bool? syncCountIsVisible,
      String? syncCountValue}) {
    return HomeState(
        status: status ?? this.status,
        tbcntList: tbcntList ?? this.tbcntList,
        tblistList: tblistList ?? this.tblistList,
        subjectList: subjectList ?? this.subjectList,
        selectedTbListIndex: selectedTbListIndex ?? this.selectedTbListIndex,
        liveStatusBlinkCurrentIndex:
            liveStatusBlinkCurrentIndex ?? this.liveStatusBlinkCurrentIndex,
        courseCode: courseCode ?? this.courseCode,
        productCode: productCode ?? this.productCode,
        subscribeButton: subscribeButton ?? this.subscribeButton,
        subscribeButtonText: subscribeButtonText ?? this.subscribeButtonText,
        subscriptionRemaining:
            subscriptionRemaining ?? this.subscriptionRemaining,
        isSubscriptionExpired:
            isSubscriptionExpired ?? this.isSubscriptionExpired,
        qrScannerEnabled: qrScannerEnabled ?? this.qrScannerEnabled,
        isReferal: isReferal ?? this.isReferal,
        syncCountIsVisible: syncCountIsVisible ?? this.syncCountIsVisible,
        syncCountValue: syncCountValue ?? this.syncCountValue);
  }

  @override
  String toString() {
    return 'HomeState { status: $status }';
  }
}

class HomeBloc extends BaseCubit<HomeState> {
  HomeBloc() : super(initialValue: HomeState());
  final HomeRepository _homeRepository = HomeRepository();
  final AuthRepository _authRepository = AuthRepository();
  final connectivityResult = Connectivity().checkConnectivity();

  LiveStatsModel? liveStatsData;
  bool isLiveDataReceive = false;
  bool subscribeButton = false;
  String subscribeButtonText = "BUY";
  String? subscriptionRemaining = "Freemium";
  bool isSubscriptionExpired = false;

  final DateTime now = DateTime.now();
  final DateFormat formatter = DateFormat('yyyy-MM-dd');
  final DateFormat formateYYYYMMDDHHMMSS = DateFormat('yyyy-MM-ddTHH:mm:ss');

  String assetName = "";
  String? assetId;
  String? locatorName;

  Future<BannerModelResponse?> getProductBanner() async {
    final productCode = SessionManager.instance.selectedProduct.productCode;

    try {
      return await _homeRepository
          .getProductBanner(productCode)
          .then((response) {
        return BannerModelResponse.fromJson(response.data);
      });
    } catch (e) {
      rethrow;
    }
  }

  Future getAllLMSCourseList() async {
    try {
      return await _homeRepository.getAllLMSCourseList().then((response) {
        final categoryResponse = CourseCategoryResponse.fromJson(response.data);
        final add = categoryResponse.add ?? [];
        SessionManager.instance.listCourseCategory = add;
      });
    } catch (e) {
      AppMessage.errorMessage(e.toString());
      rethrow;
    }
  }

  Future getProductDetils() async {
    List<ProductModel>? productDetails = await DBHelper.getUserProductDetails(
        SessionManager.instance.userModel.userCode);
    commit(state.copyWith(
      status: productDetails.first.courseCode!.isNotEmpty
          ? HomeStatus.valid
          : HomeStatus.invalid,
    ));
  }

  Future getLiveStats() async {
    try {
      return await _homeRepository.getLiveStats().then((response) {
        final datas = LiveStatsModel.fromJson(response.data);
        AppLogger.log("LiveStatsModel data : ${datas.toJson()}");
        liveStatsData = datas;
        isLiveDataReceive = true;
        commit(state.copyWith(status: HomeStatus.valid));
        return true;
      });
    } catch (e) {
      liveStatsData?.statData?.clear();
      rethrow;
    }
  }

  Future<bool> logout() async {
    try {
      return await _homeRepository.logout().then((response) async {
        //await deleteDemoYoutubeVideo();
        pref.isLoggedIn = false;
        pref.userModel = null;
        pref.clear();
        return true;
      });
    } catch (e) {
      AppMessage.errorMessage(e.toString());
      rethrow;
    }
  }

  getYoutubeTbcntList(int index) async {
    var code = state.tblistList.elementAtOrNull(index)?.code;
    AppLogger.log("getYoutubeTbcntList code:  $code");
    var tbcnt = await DBHelper.getYoutubeTbcntList(code!);
    AppLogger.log("getYoutubeTbcntList:  $tbcnt");
    commit(
      state.copyWith(
        status: HomeStatus.valid,
        tbcntList: tbcnt,
        selectedTbListIndex: index,
      ),
    );
    AppLogger.log("getYoutubeTbcntList index :$index");
  }

  Future<void> getYoutubeTblstList() async {
    var tblst = await DBHelper.getYoutubeTblstList();
    commit(state.copyWith(status: HomeStatus.valid, tblistList: tblst));
    if (tblst.isNotEmpty) {
      await getYoutubeTbcntList(0);
    }
  }

  deleteDemoYoutubeVideo() async {
    await DBHelper.deleteDemoYoutubeVideos();
  }

  Future<BannerModelResponse> loadBannerFromLocal() async {
    String data = await rootBundle.loadString('assets/banner_message.json');
    final banners = BannerModelResponse.fromJson(jsonDecode(data));
    return BannerModelResponse.fromJson(jsonDecode(data));
  }

  Future<void> initialiseData() async {
    pref.calenderSelectedDate = formatter.format(now);
    CourseDBHelper.dbPath = await getProductDatabasePath() ?? '';
    CourseDBHelper.dbName =
        '${SessionManager.instance.selectedProduct.productCode}.db';
    SessionManager.instance.userModel = pref.userModel!;
    if (SessionManager.instance.userModel.userCode != null) {
      await loadDataFromDB(SessionManager.instance.userModel.userCode!);
    }
    commit(state.copyWith(
      status: HomeStatus.valid,
      isReferal: pref.isReferalShow ?? false,
      qrScannerEnabled: pref.isQrScannerShow ?? false,
    ));
  }

  //load data from DB
  loadDataFromDB(String userCode) async {
    final listProductModel = await DBHelper.getUserProductDetails(userCode);
    final listBatchModel = await DBHelper.getUserBatchDetails(userCode);
    SessionManager.instance.listProductModel = listProductModel;
    SessionManager.instance.listBatchModel = listBatchModel;
    if (listProductModel.isNotEmpty) {
      SessionManager.instance.selectedProduct ??= listProductModel.first;
    }
  }

  Future<bool> onSignInRequest() async {
    try {
      return await _authRepository
          .onSignInRequest(
              email: pref.userEmail.toString(),
              password: pref.userPassword.toString())
          .then((response) {
        Map<String, List<String>> headers = response.headers.map;
        pref.token = headers["token"]?.first;
        return true;
      });
    } catch (e) {
      AppMessage.errorMessage(e.toString());
      rethrow;
    }
  }

  Future<bool> getFreeCourseList(String userCode) async {
    try {
      return await _homeRepository.getFreeCourseList().then((response) async {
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
  Future<void> getPinCodes() async {
    try {
       await _homeRepository.getPinCodes().then((response) async {
        pref.pinCodeListData = json.encode(response.data);

      });

 var token=pref.token;
       await _homeRepository.getAppStoreUserDetailsByToken(token :token).then((response) async {
         pref.appStoreUserDetails = json.encode(response.data);
       });


    } catch (e) {
      if (kDebugMode) {
        AppLogger.log(e.toString());
      }
      rethrow;
    }
  }
  Future<bool> getBookList() async {
    try {
      return await _homeRepository
          .getBookList(
              SessionManager.instance.selectedProduct.courseCode.toString())
          .then((response) async {
        BookListModel bookDetails = BookListModel.fromJson(response.data);
        List<BookCategoryModel> bookcategory = [];
        late List<Books> bookList = [];
        int categoryId = 1;
        await DBHelper.getBookAllCategoryList().then((value) {
          if (value.isNotEmpty) {
            categoryId = ((value.last.id ?? 0)) + 1;
          }
        });
        bookDetails.add?.subject?.forEach((subject) {
          bookcategory.add(BookCategoryModel(
              id: categoryId,
              code: subject.code,
              name: subject.name,
              bookCount: subject.books!.length,
              categoryCourseID:
                  SessionManager.instance.selectedProduct.courseCode));
          subject.books?.forEach((book) {
            bookList.add(Books(
                bookid: book.bookid,
                name: book.name,
                displayname: book.displayname,
                isbn: book.isbn,
                authorCount: book.authorCount,
                metadata: book.metadata,
                totalpages: book.totalpages,
                dburl: book.dburl,
                baseurl: book.baseurl,
                thumbnail: book.thumbnail,
                categoryId: categoryId,
                courseId: SessionManager.instance.selectedProduct.courseCode
                    .toString(),
                diStatus: 0));
          });
          categoryId++;
        });
        await DBHelper.saveBookCategoryList(bookcategory);
        await DBHelper.saveBookList(bookList);
        AppLogger.log("getBookCategory : $bookcategory");
        return true;
      });
    } catch (e) {
      if (kDebugMode) {
        AppLogger.log(e.toString());
      }
      return false;
    }
  }

  Future<bool> sendFreeCourseList() async {
    try {
      return await _homeRepository
          .sendFreeCourseList(
              usercode: SessionManager.instance.userModel.userCode,
              courseCode: SessionManager.instance.selectedProduct.courseCode,
              deviceCode: pref.deviceCode)
          .then((value) {
        return true;
      });
    } catch (e) {
      rethrow;
    }
  }

  Future<bool> getServiceData() async {
    bool isSuccess = false;
    try {
      var url = sprintf(
          "${SessionManager.instance.appConfigurationModel?.apiRootUrl ?? MtConstants.baseUrl}lmsService/getUserProductSyncConfigDetails?userCode=%1\$s&productCode=%2\$s",
          [
            SessionManager.instance.userModel.userCode,
            SessionManager.instance.selectedProduct.productCode
          ]);
      await _homeRepository.getServiceData(url).then((response) {
        String? contentMasterOldDate = pref.contentStructureLastDownloadDate;
        String? testMasterOldDate = pref.testLastDownloadDate;
        String? lectureDetailsOldDate = pref.lectureLastDownloadDate;
        String? testActivationOldDate = pref.testActivationLastDownloadDate;
        String? chapterActivationOldDate =
            pref.chapterActivationLastDownloadDate;
        isSuccess = true;
        if (response.data["ContentMaster"] != null &&
            contentMasterOldDate != null) {
          if (Utils.getDateTimeDiff(contentMasterOldDate,
                  response.data["ContentMaster"], "yyyy-MM-dd HH:mm:ss") >
              0) {
            pref.contentStructureDownloadDiff = 1;
          }
        } else {
          pref.contentStructureDownloadDiff = -1;
        }

        if (response.data["TestMaster"] != null && testMasterOldDate != null) {
          if (Utils.getDateTimeDiff(testMasterOldDate,
                  response.data["TestMaster"], "yyyy-MM-dd HH:mm:ss") >
              0) {
            pref.testDownloadDiff = 1;
          }
        } else {
          pref.testDownloadDiff = -1;
        }

        if (response.data["LectureDetails"] != null &&
            lectureDetailsOldDate != null) {
          if (Utils.getDateTimeDiff(lectureDetailsOldDate,
                  response.data["LectureDetails"], "yyyy-MM-dd HH:mm:ss") >
              0) {
            pref.lectureDownloadDiff = 1;
          }
        } else {
          pref.lectureDownloadDiff = -1;
        }

        if (response.data["TestActivation"] != null &&
            testActivationOldDate != null) {
          if (Utils.getDateTimeDiff(testActivationOldDate,
                  response.data["TestActivation"], "yyyy-MM-dd HH:mm:ss") >
              0) {
            pref.testActivationDownloadDiff = 1;
          }
        } else {
          pref.testActivationDownloadDiff = -1;
        }

        if (response.data["ChapterActivation"] != null &&
            chapterActivationOldDate != null) {
          if (Utils.getDateTimeDiff(chapterActivationOldDate,
                  response.data["TestActivation"], "yyyy-MM-dd HH:mm:ss") >
              0) {
            pref.chapterActivationDownloadDiff = 1;
          }
        } else {
          pref.chapterActivationDownloadDiff = -1;
        }
      });
    } catch (e) {
      isSuccess = false;
    }
    return isSuccess;
  }

  Future<bool> getCoursePath() async {
    try {
      final String? externalDir = await getUnZipTempDirectory();
      String directory =
          "$externalDir${Platform.pathSeparator}${SessionManager.instance.selectedProduct.productCode}.zip";

      return await _homeRepository.getCoursePath().then((value) async {
        AppLogger.log("getCoursePath :${value.data['coursedbpath']}");
        final coursePathModel = CoursePathModel.fromJson(value.data);

        var result = false;
        var coursePath = coursePathModel.courseDbPath;

        if (!isEmpty(coursePath) &&
            coursePath.toString().toLowerCase() != "na") {
          Directory? externalDir = await getExternalStorageDirectory();
          String destnUrl = externalDir != null
              ? path.join(externalDir.path, "temp")
              : "/temp"; // Default fallback if externalDir is null
          String downloadMessage = await Utils.downloadFile(
            stUrl: coursePath ?? "",
            destnUrl: destnUrl,
          );
          if (!downloadMessage.equalsIgnoreCase("fail")) {
            if (!downloadMessage.contains("db")) {
              var dbPath = await getDatabasePath(coursePath ?? "");
              result = await Utils.copyFileFromSourceToDestn(
                  downloadMessage, dbPath, true);
            } else {
              try {
                File zipFile = File(downloadMessage);
                Directory? externalDir =
                    await Utils.getExternalFilesDir('unziptemp');
                if (!(await externalDir?.exists() == true)) {
                  await externalDir?.create(recursive: true);
                }
                String unzipDirectory = externalDir!.path;
                if (await Utils.unZipFile(zipFile, unzipDirectory)) {
                  String fileName =
                      path.basename(coursePath ?? "").replaceAll(".zip", ".db");
                  Directory appDocDir =
                      await getApplicationDocumentsDirectory();
                  String dbPath = path.join(appDocDir.path,
                      '${SessionManager.instance.selectedProduct.productCode}.db');
                  String sourceFilePath = path.join(
                      unzipDirectory,
                      SessionManager.instance.selectedProduct.productCode,
                      fileName);
                  result = await Utils.copyFileFromSourceToDestn(
                      sourceFilePath, dbPath, true);
                } else {
                  result = false;
                }
              } catch (e) {
                result = false;
              }
            }
          }
          if (result) {
            pref.productDBCopySuccessFull = true;
            pref.contentStructureLastDownloadDate =
                coursePathModel.lastUpdateTime;
            pref.testLastDownloadDate = coursePathModel.lastUpdateTime;
          }
        }
        return await downloadCourse(
          url: coursePath ?? "",
          destinationFileName: directory,
        );
      });
    } catch (e) {
      rethrow;
    }
  }

  Future<String> getDatabasePath(String courseCode) async {
    Directory appDocDir = await getApplicationDocumentsDirectory();
    return "${appDocDir.path}/$courseCode";
  }

  Future<bool> downloadCourse({
    required String url,
    required String destinationFileName,
  }) async {
    try {
      var completer = Completer<bool>();
      String? externalDir = await getDatabasesPath();
      if (Platform.isIOS) {
        externalDir = (await getApplicationSupportDirectory()).path;
      }
      String directory = "$externalDir${Platform.pathSeparator}";

      double progress = 0;

      await _homeRepository.downloadCourseDB(url, destinationFileName,
          (received, total) async {
        if (total != -1) {
          progress = (received / total) * 100;
          AppLogger.log("${progress.toStringAsFixed(0)}%");
          if (progress == 100) {
            // Call the unzipAndDeleteFile method and complete the completer
            completer.complete(
                await unzipAndDeleteFile(destinationFileName, directory));
          }
        }
      });
      // Wait for the completer to complete and return its result
      return await completer.future;
    } catch (e) {
      AppLogger.log('Error downloading course: $e');
      // Rethrow the error to be handled elsewhere.
      rethrow;
    }
  }

  Future<bool> unzipAndDeleteFile(
      String zipFilePath, String extractToPath) async {
    try {
      final File zipFile = File(zipFilePath);
      final bytes = await zipFile.readAsBytes();
      final Archive archive = ZipDecoder().decodeBytes(bytes);

      for (final ArchiveFile file in archive) {
        final String filename = file.name;
        if (file.isFile) {
          final data = file.content as List<int>;
          File('$extractToPath/$filename')
            ..createSync(recursive: true)
            ..writeAsBytesSync(data);
        } else {
          Directory('$extractToPath/$filename').create(recursive: true);
        }
      }

      await zipFile.delete(); // Delete the zip file after extraction.
      return true;
    } catch (e) {
      AppLogger.log('Error unzipping and deleting file: $e');
      return false;
    }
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

  Future<bool?> checkProductDBExist(String? productCode) async {
    bool? isExistingPath = false;
    try {
      var directory = await getProductDatabasePath();
      if (directory != null) {
        AppLogger.log("checkProductDBExist directory: $directory");
        isExistingPath = await Directory(directory).exists();
        AppLogger.log("checkProductDBExist condition: $isExistingPath");
      }
    } catch (e) {
      AppLogger.log("Error in checkProductDBExist: $e");
    }
    isExistingPath =
        await CourseDBHelper.isContentStructureAvailable(productCode ?? "");

    return isExistingPath;
  }

  Future<String?> getUnZipTempDirectory() async {
    try {
      // Get the external storage directory
      Directory? externalDir = Platform.isAndroid
          ? await getExternalStorageDirectory()
          : await getApplicationSupportDirectory();

      String directory =
          "${externalDir?.path}${Platform.pathSeparator}unZipTemp${Platform.pathSeparator}";
      AppLogger.log('getUnZipTempDirectory Path: $directory');
      return directory;
    } catch (e) {
      AppLogger.log('Error creating getUnZipTempDirectory: $e');
      return null;
    }
  }

  Future<void> getContentRatingAndTestRanking(BuildContext context) async {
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
              commit(
                state.copyWith(
                  status: HomeStatus.valid,
                  subscribeButton: subscribeButton,
                  subscriptionRemaining: subscriptionRemaining,
                  isSubscriptionExpired: isSubscriptionExpired,
                ),
              );
            } catch (e) {
              if (kDebugMode) {
                AppLogger.log(e.toString());
              }
            }
          }
        } else {
          takeActionAccordingToNotificationData();
          pref.isProductSubScripted = false;
          commit(state.copyWith(
              status: HomeStatus.valid,
              subscribeButton: false,
              subscriptionRemaining:
                  SessionManager.instance.selectedProduct.getSubscriptionType(),
              isSubscriptionExpired: false));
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
            showSingleButtonWithIconAlertDialog(context);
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
              commit(state.copyWith(
                  status: HomeStatus.valid,
                  subscribeButton: subscribeButton,
                  subscriptionRemaining: subscriptionRemaining,
                  isSubscriptionExpired: isSubscriptionExpired));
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
 Future<int> getSubjectIndexFromSubjectList({ required String targetSubjectCode ,required String productCode} )async{
   CourseDBHelper.dbPath = await getProductDatabasePath() ?? '';
   CourseDBHelper.dbName =
   '${SessionManager.instance.selectedProduct.productCode}.db';
   List<SubjectListModel>? subjectList = [];
   int index=-1;
   subjectList = await CourseDBHelper.getSubjectListForCourse(productCode);
    index = subjectList.indexWhere((subject) => subject.subjectCode == targetSubjectCode);
     return index ;
 }
  showSingleButtonWithIconAlertDialog(BuildContext context) {
    AppMessage.showSingleButtonWithIconAlertDialog(
      context,
      title: "Oops",
      iconText: "ŋ",
      content:
          'Your device seems to have got disconnected.\nPlease check your connection.',
      buttonText: 'Enable Internet',
      onPositivePressed: handleWifiButton,
    );
  }

  handleWifiButton() {
    AppSettings.openAppSettings(type: AppSettingsType.wifi);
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

                productAndCourseSame(strValidityFilter, strToday, startDate,
                    endDate, videoViewCount, testViewCount);
                break;
              }
            }
          }
          if (!isFreemiumProduct &&
              (SessionManager.instance.selectedProduct.getSubscriptionType() !=
                  SubScriptionType.MTCLASSROOM.getStringName)) {
            isNotFreemiumProduct(
                strValidityFilter, strToday, videoViewCount, testViewCount);
          }
        } else {
          if (SessionManager.instance.selectedProduct.getSubscriptionType() !=
              SubScriptionType.MTCLASSROOM.getStringName) {
            isNotMtClassRoomProduct(
                strValidityFilter, strToday, videoViewCount, testViewCount);
          }
        }
        pref.subscribeButtonText = subscribeButtonText;

        commit(
          state.copyWith(
            status: HomeStatus.valid,
            subscribeButton: subscribeButton,
            subscribeButtonText: subscribeButtonText,
            subscriptionRemaining: subscriptionRemaining,
            isSubscriptionExpired: isSubscriptionExpired,
            qrScannerEnabled: isQRScannerEnabled,
          ),
        );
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

  Future<void> getSubjectList(String productCode) async {
    CourseDBHelper.dbPath = await getProductDatabasePath() ?? '';
    CourseDBHelper.dbName =
        '${SessionManager.instance.selectedProduct.productCode}.db';
    List<SubjectListModel>? subjectList = [];

    subjectList = await CourseDBHelper.getSubjectListForCourse(productCode);

    SessionManager.instance.listSubject = subjectList ?? [];
    AppLogger.debug(tag: "ranjith.1", message: subjectList.length);
    commit(state.copyWith(status: HomeStatus.valid, subjectList: subjectList));
  }

  getChapterActivation() async {
    CourseDBHelper.dbPath = await getProductDatabasePath() ?? '';
    CourseDBHelper.dbName =
        '${SessionManager.instance.selectedProduct.productCode}.db';
    try {
      var date = pref.chapterActivationLastDownloadDate;
      return await _homeRepository
          .getChapterActivation(
              userCode: SessionManager.instance.userModel.userCode,
              productCode: SessionManager.instance.selectedProduct.productCode,
              date: date)
          .then((response) async {
        List<ActivationDetails> chapterList = [];

        final chapterActivation =
            ChapterActivationModel.fromJson(response.data);

        if (chapterActivation.activationDetails != null) {
          for (var activationDetail in chapterActivation.activationDetails!) {
            List<String>? listString =
                await CourseDBHelper.getSubjectNameOfChapter(
                    activationDetail.chapterCode ?? "");

            activationDetail
                .setChapterDisplayName(listString.elementAtOrNull(0) ?? "");
            activationDetail
                .setSubjectDisplayName(listString.elementAtOrNull(1) ?? "");

            chapterList.add(activationDetail);
          }
        }
        pref.chapterActivationLastDownloadDate = chapterActivation.ludt;

        if (chapterList.isNotEmpty) {
          await CourseDBHelper.manipulateChapterActivation(
              chapterList,
              SessionManager.instance.userModel.userCode ?? "",
              SessionManager.instance.selectedProduct.productCode ?? "");
        }
      });
    } catch (e) {
      AppLogger.log(e.toString());
    }
  }

  Future<void> insertColumnInCourseDB() async {
    CourseDBHelper.dbPath = await getProductDatabasePath() ?? '';
    CourseDBHelper.dbName =
        '${SessionManager.instance.selectedProduct.productCode}.db';

    CourseDBHelper.insertColumnIfNotAvailableInTable(
        CourseDBTableColumn.tableQuestion,
        CourseDBTableColumn.columnQuestionInstruction,
        "TEXT");
    CourseDBHelper.insertColumnIfNotAvailableInTable(
        CourseDBTableColumn.tableQuestion,
        CourseDBTableColumn.columnQuestionMatchA,
        "TEXT");
    CourseDBHelper.insertColumnIfNotAvailableInTable(
        CourseDBTableColumn.tableQuestion,
        CourseDBTableColumn.columnQuestionMatchB,
        "TEXT");
    CourseDBHelper.insertColumnIfNotAvailableInTable(
        CourseDBTableColumn.tableQuestion,
        CourseDBTableColumn.columnQuestionMatchC,
        "TEXT");
    CourseDBHelper.insertColumnIfNotAvailableInTable(
        CourseDBTableColumn.tableEOLSubjAnswerSheetDetails,
        CourseDBTableColumn.columnSubjectAnswerSheetSequenceName,
        "TEXT");
    CourseDBHelper.insertColumnIfNotAvailableInTable(
        CourseDBTableColumn.tableEOCSubjAnswerSheetDetails,
        CourseDBTableColumn.columnSubjectAnswerSheetSequenceName,
        "TEXT");
    CourseDBHelper.insertColumnIfNotAvailableInTable(
        CourseDBTableColumn.tableTest,
        CourseDBTableColumn.columnTestUpdateStatus,
        "INTEGER DEFAULT 0");
    CourseDBHelper.insertColumnIfNotAvailableInTable(
        CourseDBTableColumn.tableSubject,
        CourseDBTableColumn.columnSubjectIsNew,
        "TEXT");
    CourseDBHelper.insertColumnIfNotAvailableInTable(
        CourseDBTableColumn.tableContentStructure,
        CourseDBTableColumn.columnContentAVChanged,
        "INTEGER DEFAULT 0");
    CourseDBHelper.insertColumnIfNotAvailableInTable(
        CourseDBTableColumn.tableContentStructure,
        CourseDBTableColumn.columnContentDownloadState,
        "INTEGER DEFAULT 0");
    CourseDBHelper.insertColumnIfNotAvailableInTable(
        CourseDBTableColumn.tableContentStructure,
        CourseDBTableColumn.columnContentVideoPlayResumePosition,
        "TEXT DEFAULT '0'");
    CourseDBHelper.insertColumnIfNotAvailableInTable(
        CourseDBTableColumn.tableContentStructure,
        CourseDBTableColumn.columnContentVideoPlayResumeWindow,
        "INTEGER DEFAULT 0");

    pref.isPerformanceRestoreAfterQRCode = true;
  }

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

  void takeActionAccordingToNotificationData() {}

  Future<void> callSyncSettingService() async {
    List<bool> activityUploadStatus =
        await CourseDBHelper.getStudentActivityDataUploadStatus(
            SessionManager.instance.userModel.userCode ?? "");
    bool isUploadActivityStatus =
        activityUploadStatus.elementAtOrNull(0) ?? false;
    bool testUploadStatus = activityUploadStatus.elementAtOrNull(1) ?? false;
    bool lectureUploadStatus = activityUploadStatus.elementAtOrNull(2) ?? false;
    bool vNoteUploadStatus = activityUploadStatus.elementAtOrNull(3) ?? false;

    if (isUploadActivityStatus) {
      pref.activityUploadDiff = 1;
    }
    if (testUploadStatus) {
      pref.testScoreUploadDiff = 1;
    }
    if (lectureUploadStatus) {
      pref.lectureUploadDiff = 1;
    }
    if (vNoteUploadStatus) {
      pref.activityUploadDiff = 1;
    }

    if (connectivityResult != ConnectivityResult.none) {
      await getServiceData().then((value) {
        if (value) {
          bool syncIsVisible = false;
          String? syncValue;
          if (Utils.getSyncCount() > 0) {
            syncIsVisible = true;
            syncValue = Utils.getSyncCount().toString();
          } else {
            syncIsVisible = false;
          }

          commit(
            state.copyWith(
                syncCountIsVisible: syncIsVisible, syncCountValue: syncValue),
          );
        }
      });
    } else {
      bool syncIsVisible = false;
      String? syncValue;
      if (Utils.getSyncCount() > 0) {
        syncIsVisible = true;
        syncValue = Utils.getSyncCount().toString();
      } else {
        syncIsVisible = false;
      }
      if ((pref.contentStructureDownloadDiff ?? 0) > 0) {
        WorkManagerService.instance.handleActionDownloadContentStructure(
          courseCode: SessionManager.instance.selectedProduct.courseCode,
          productCode: SessionManager.instance.selectedProduct.productCode,
          userCode: SessionManager.instance.userModel.userCode,
        );
      }
      commit(
        state.copyWith(
          syncCountIsVisible: syncIsVisible,
          syncCountValue: syncValue,
        ),
      );
    }
  }

  Future<bool> handleSyncActionBar() async {
    bool isSuccess = false;
    await getServiceData().then((value) {
      if (value) {
        isSuccess = true;
      }
    });
    return isSuccess;
  }

  Future<bool> handleSyncDrawer() async {
    return await getServiceData();
  }

  Future<bool> handleCourseProgressContainer(String? productCode) async {
    bool subjectIsNotEmpty = false;
    CourseDBHelper.dbPath = await getProductDatabasePath() ?? '';
    CourseDBHelper.dbName =
        '${SessionManager.instance.selectedProduct.productCode}.db';
    List<SubjectListModel>? subjectList = [];

    subjectList = await CourseDBHelper.getSubjectListForCourse(productCode);
    if (subjectList.isNotEmpty) {
      subjectIsNotEmpty = true;
    }
    return subjectIsNotEmpty;
  }

  Future<Response?> accessContentUrl(String path) async {
    try {
      return await _homeRepository.getAccessContentUrl(" ", path);
    } catch (e) {
      AppMessage.errorMessage("Unknown Error");
    }
    return null;
  }

  Future<Response> getVideoFlag() async {
    return await _homeRepository.getVideoFlag();
  }

  Future<RequestContentModel?> generateUrlWithAssetName(
      String path, String productContentCode) async {
    try {
      return await _homeRepository
          .getMKIOAssetName(path, productContentCode)
          .then((value) async {
        assetName = value.data["AssetName"];
        assetId = assetName.substring(assetName.length - 5);
        locatorName = "${assetId}_stream_locator";

        return await getStreamLocator(assetName);
      });
    } catch (e) {
      AppMessage.errorMessage("Unknown Error");
    }
    return null;
  }

  Future<RequestContentModel?> getStreamLocator(String assetName) async {
    try {
      return await _homeRepository
          .getStreamLocator(assetName)
          .then((value) async {
        List<dynamic> streamingLocators = value.data['streamingLocators'];

        if (streamingLocators.isNotEmpty) {
          return await getRetrieveTracksForISMInternal(assetName);
        } else {
          return await getRetrieveTracksForISM(assetName);
        }
      });
    } catch (e) {
      AppMessage.errorMessage("Unknown Error");
    }
    return null;
  }

  Future<RequestContentModel?> getRetrieveTracksForISMInternal(
      String assetName) async {
    try {
      return await _homeRepository
          .getRetrieveTracksForISM(assetName)
          .then((value) async {
// Accessing 'spec' object
        Map<String, dynamic> specObject = value.data['spec'];

// Parsing 'files'
        List<dynamic> filesArray = specObject['files'];
        List<String> filesNames = [];
        for (var fileObject in filesArray) {
          String fileName = fileObject['name'];
          int fileSize = fileObject['size'];
          filesNames.add(fileName);
        }

        bool hasismfile = false;
        String filename = '';

        for (int i = 0; i < filesNames.length - 1; i++) {
          filename = filesNames[i];
          if (filename.contains('.ism')) {
            hasismfile = true;
            break;
          }
        }
        return await getMP4URLFromStreamLocator(
            assetName, locatorName, hasismfile);
      });
    } catch (e) {
      AppMessage.errorMessage("Unknown Error");
    }
    return null;
  }

  Future<RequestContentModel?> getRetrieveTracksForISM(String assetName) async {
    try {
      await _homeRepository
          .getRetrieveTracksForISM(assetName)
          .then((value) async {
// Accessing 'spec' object
        Map<String, dynamic> specObject = value.data['spec'];

// Parsing 'files'
        List<dynamic> filesArray = specObject['files'];
        List<String> filesNames = [];
        for (var fileObject in filesArray) {
          String fileName = fileObject['name'];
          int fileSize = fileObject['size'];
          filesNames.add(fileName);
        }

        bool hasismfile = false;
        String filename = '';

        for (int i = 0; i < filesNames.length - 1; i++) {
          filename = filesNames[i];
          if (filename.contains('.ism')) {
            hasismfile = true;
            break;
          }
        }

        return await createLocator(assetName, locatorName, hasismfile);
        //    await getMP4URLFromStreamLocator(assetName, locatorName, hasismfile);
      });
    } catch (e) {
      AppMessage.errorMessage("Unknown Error");
    }
    return null;
  }

  Future<RequestContentModel?> getMP4URLFromStreamLocator(
      String assetName, String? locatorName, bool hasISMFile) async {
    try {
      RequestContentModel requestContentModel = RequestContentModel();

      return await _homeRepository
          .getMP4URLFromStreamLocator(locatorName)
          .then((value) async {
        String path = "";

        if (hasISMFile == true) {
          List<dynamic> streamingPathsArray = value.data['streamingPaths'];
          if (streamingPathsArray.isNotEmpty) {
            for (var streamingPathObject in streamingPathsArray) {
              if (streamingPathObject['streamingProtocol'] == "Hls") {
                List<dynamic> pathsArray = streamingPathObject['paths'];
                for (var pathItem in pathsArray) {
                  path = pathItem as String; // Assuming path is a String
                }
              }
            }
          } else {
            List<dynamic> downloadPathsArray = value.data['downloadPaths'];
            path = downloadPathsArray[0] as String; // Assuming path is a String
          }
        } else {
          List<dynamic> downloadPathsArray = value.data['downloadPaths'];
          path = downloadPathsArray[0] as String; // Assuming path is a String
        }

        if (isEmpty(path)) {
          await createLocator(assetName, locatorName, false);
        } else {
          var finalUrl = Endpoints.MKIOVideoUrl + path;

          var mPlayableURL = finalUrl;
          var authUrl = "";
          var mIsHasToken = true;
          var SubtitleUrl = "";
          requestContentModel.message = mPlayableURL;
          requestContentModel.hasToken = mIsHasToken;
          requestContentModel.subTitlePath = SubtitleUrl;

          return requestContentModel;
        }
        return null;
      });
    } catch (e) {
      AppMessage.errorMessage("Unknown Error");
    }
    return null;
  }

  Future<RequestContentModel?> createLocator(
      String assetName, String? locatorName, bool hasISMFile) async {
    try {
      return await _homeRepository
          .createLocator(assetName, locatorName, hasISMFile)
          .then((value) async {
        var locatorName = value.data["name"];
        return await getMP4URLFromStreamLocator(
            assetName, locatorName, hasISMFile);
      });
    } catch (e) {
      AppMessage.errorMessage("Unknown Error");
    }
    return null;
  }
}

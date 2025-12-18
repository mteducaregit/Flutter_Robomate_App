import 'dart:async';
import 'dart:io';

import 'package:archive/archive.dart';
import 'package:connectivity_plus/connectivity_plus.dart';
import 'package:dio/dio.dart';
import 'package:intl/intl.dart';
import 'package:path_provider/path_provider.dart';
import 'package:mtcomman/bloc/base_bloc.dart';
import 'package:robomate/bloc/home_bloc.dart';
import 'package:mtcomman/helpers/app_common.dart';
import 'package:mtcomman/helpers/app_message.dart';
import 'package:mtcomman/helpers/db_helper/course_db_helper.dart';
import 'package:mtcomman/helpers/db_helper/db_helper.dart';
import 'package:mtcomman/models/banner_model.dart';
import 'package:mtcomman/models/course_model.dart';
import 'package:mtcomman/models/course_path_model.dart';
import 'package:mtcomman/models/demo_video_model.dart';
import 'package:mtcomman/models/product_model.dart';
import 'package:mtcomman/models/subject_list_model.dart';
import 'package:robomate/repository/auth_repo.dart';
import 'package:robomate/repository/home_repo.dart';
import 'package:robomate/ui/workmanager/work_manager_service.dart';
import 'package:robomate/utils/content_rating_ranking.dart';
import 'package:mtcomman/utils/enums/sub_scription_type.dart';
import 'package:robomate/utils/helper_methods.dart';
import 'package:mtcomman/utils/mt_constants.dart';
import 'package:robomate/utils/post_login.dart';
import 'package:mtcomman/utils/session_manager.dart';
import 'package:mtcomman/utils/utils.dart';
import 'package:sprintf/sprintf.dart';
import 'package:sqflite/sqflite.dart';
import 'package:path/path.dart' as path;
part 'home_screen_state.dart';

class HomeScreenCubit extends BaseCubit<HomeScreenState> {
  HomeScreenCubit() : super(initialValue: HomeScreenInitial());

  HomeRepository homeRepository = HomeRepository();
  AuthRepository authRepository = AuthRepository();

  final connectivityResult = Connectivity().checkConnectivity();

  loadDataFromDB(String userCode) async {
    final listProductModel = await DBHelper.getUserProductDetails(userCode);
    final listBatchModel = await DBHelper.getUserBatchDetails(userCode);
    SessionManager.instance.listProductModel = listProductModel;
    SessionManager.instance.listBatchModel = listBatchModel;
    // if (listProductModel.isNotEmpty) {
    //   SessionManager.instance.selectedProduct = listProductModel.first;
    // }
    getAllLMSCourseList();
  }

  Future getAllLMSCourseList() async {
    try {
      return await homeRepository.getAllLMSCourseList().then((response) {
        final categoryResponse = CourseCategoryResponse.fromJson(response.data);
        final add = categoryResponse.add ?? [];
        SessionManager.instance.listCourseCategory = add;
      });
    } catch (e) {
      AppMessage.errorMessage(e.toString());
      rethrow;
    }
  }

  saveProductDetails(List<ProductModel> listProductModels) async {
    final userCode = SessionManager.instance.userModel.userCode;
    await DBHelper.deleteAllUserProduct(userCode);
    await DBHelper.saveUserProductDetails(listProductModels);
    await loadDataFromDB(SessionManager.instance.userModel.userCode!);
  }

  void getUserProductDetailsEvent() async {
    // try {
    await authRepository.getUserProductDetails().then((response) async {
      ProductModelResponse productResponse =
          ProductModelResponse.fromJson(response.data);

      final isUatUser = productResponse.isUatUser;
      final add = productResponse.addList ?? [];
      final update = productResponse.updateList ?? [];

      pref.isUATProduct = isUatUser;
      List<ProductModel> listProductModels = [];

      listProductModels.addAll(add);
      listProductModels.addAll(update);
      // await SessionManager.instance.init();
      SessionManager.instance.listProductModel = listProductModels;

      if (listProductModels.isNotEmpty) {
        pref.selectedProduct = listProductModels.first;
        SessionManager.instance.selectedProduct = listProductModels.first;
        pref.productStartDate =
            pref.selectedProduct?.validityStartDate.toString();
        pref.productEndDate = pref.selectedProduct?.validityEndDate.toString();
      }

      if (productResponse.addList != null) {
        for (var addList in productResponse.addList ?? []) {
          pref.isStoreEnabled = addList.isStoreEnabled ?? false;
          pref.isGroupEnabled = addList.isGroupEnabled ?? false;
          pref.lectureScheduleType =
              addList.lectureScheduleType == 0 ? false : true;
          pref.marketingAnalyticsAppsflyerEnabled =
              addList.marketingAnalyticsAppsflyerEnabled;
          pref.isShareShow = addList.isShareShow;
          pref.isVideoSlowLoadingShow = addList.isVideoSlowLoadingShow;
          pref.isTestNative = addList.isTestNative;
          pref.isDynamicTestEnabled = addList.isDynamicTestEnabled;
          pref.isBooksEnabled = addList.isBooksEnabled;
          pref.isPerformanceEnabled = addList.isPerformanceEnabled;
          pref.isSubjectivePaperUploadEnabled =
              addList.isSubjectivePaperUploadEnabled;
          pref.isMessageEnabled = addList.isMessageEnabled;
          pref.isDownloadContentStructure = addList.isDownloadContentstructure;
          pref.isDownloadTest = addList.isDownloadTest;
          pref.isDownloadLecture = addList.isDownloadLecture;
          pref.isDownloadTestActivation = addList.isDownloadTestActivation;
          pref.isTestomaniaEnabled = false;
          pref.isReferalShow = addList.isReferalShow;
          pref.isQrScannerShow = addList.isQrScannerShow;
        }
      }
      //save user product details to local db
      await saveProductDetails(listProductModels);
      emit(TopBannerState());
    });
    // emit(state);
    // } catch (e) {
    //   AppMessage.errorMessage(e.toString());
    //   rethrow;
    // }
  }

  void getProductBanner() async {
    BannerModelResponse res;
    final productCode = SessionManager.instance.selectedProduct.productCode;
    emit(BannerPicsInitState());
    try {
      res = await HelperMethods.loadBannerFromLocal();
      emit(BannerPicsLocalState(response: res));

      await homeRepository.getProductBanner(productCode).then((response) async {
        res = BannerModelResponse.fromJson(response.data);
        if (response.data != null && res.banner!.isEmpty) {
          res = await HelperMethods.loadBannerFromLocal();
        }
        emit(BannerPicsState(response: res));
      });
    } catch (e) {
      res = await HelperMethods.loadBannerFromLocal();
      emit(BannerPicsLocalState(response: res));
    }
  }

  void callSyncSettingService() async {
    List<bool> activityUploadStatus =
        await CourseDBHelper.getStudentActivityDataUploadStatus(
            SessionManager.instance.userModel.userCode ?? "");
    bool isUploadActivityStatus =
        activityUploadStatus.elementAtOrNull(0) ?? false;
    bool testUploadStatus = activityUploadStatus.elementAtOrNull(1) ?? false;
    bool lectureUploadStatus = activityUploadStatus.elementAtOrNull(2) ?? false;
    bool vNoteUploadStatus = activityUploadStatus.elementAtOrNull(3) ?? false;

    bool syncIsVisible = false;
    String? syncValue;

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

    if (ConnectivityResult.none != connectivityResult) {
      await getServiceData().then((value) {
        if (value) {
          if (Utils.getSyncCount() > 0) {
            syncIsVisible = true;
            syncValue = Utils.getSyncCount().toString();
          } else {
            syncIsVisible = false;
          }
          emit(
            SyncDataState(
              syncIsVisible: syncIsVisible,
              syncCount: syncValue ?? "0",
            ),
          );
        }
      });
    } else {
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
      emit(
        SyncDataState(
          syncIsVisible: syncIsVisible,
          syncCount: syncValue ?? "0",
        ),
      );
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
      await homeRepository.getServiceData(url).then((response) {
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

  Future<Map<String, dynamic>> initialiseData() async {
    final DateTime now = DateTime.now();
    final DateFormat formatter = DateFormat('yyyy-MM-dd');
    pref.calenderSelectedDate = formatter.format(now);
    CourseDBHelper.dbPath = await getProductDatabasePath() ?? '';
    CourseDBHelper.dbName =
        '${SessionManager.instance.selectedProduct.productCode}.db';
    SessionManager.instance.userModel = pref.userModel!;
    if (SessionManager.instance.userModel.userCode != null) {
      await loadDataFromDB(SessionManager.instance.userModel.userCode!);
    }
    return {
      "status": HomeStatus.valid,
      "isReferal": pref.isReferalShow ?? false,
      "qrScannerEnabled": pref.isQrScannerShow ?? false,
    };
  }

  void getContentRatingAndTestRanking(BuildContext context) async {
    emit(SubscriptionDetailsInitState());
    ContentRatingRanking contentRatingRanking = ContentRatingRanking(
      pref: pref,
      homeRepository: homeRepository,
    );
    await initialiseData();
    await contentRatingRanking.getContentRatingAndTestRanking().then((val) {
      emit(
        SubscriptionDetailsState(
          courseName: contentRatingRanking.courseName,
          subscribeButton: contentRatingRanking.subscribeButton,
          subscribeButtonText: contentRatingRanking.subscribeButtonText,
          isSubscriptionExpired: contentRatingRanking.isSubscriptionExpired,
          qrScannerEnable: true,
          subscriptionRemaining: contentRatingRanking.subscriptionRemaining,
        ),
      );
    });
  }

  Future<String?> getProductDatabasePath() async {
    try {
      String? externalDir = await getDatabasesPath();
      if (Platform.isIOS) {
        externalDir = (await getApplicationSupportDirectory()).path;
      }
      String directory =
          "$externalDir${Platform.pathSeparator}${SessionManager.instance.selectedProduct.productCode}";
      return directory;
    } catch (e) {
      AppLogger.log(e.toString());
      return null;
    }
  }

  void getSubjectList() async {
    emit(SubjectsListInitState());
    var productCode = SessionManager.instance.selectedProduct.productCode ?? "";
    CourseDBHelper.dbPath = await getProductDatabasePath() ?? '';
    CourseDBHelper.dbName =
        '${SessionManager.instance.selectedProduct.productCode}.db';
    List<SubjectListModel> subjectList = [];

    await CourseDBHelper.getSubjectListForCourse(productCode).then((val) {
      subjectList = val;
    });
    SessionManager.instance.listSubject = subjectList;
    emit(
      SubjectsListState(
        status: HomeStatus.valid,
        subjectList: subjectList,
      ),
    );
  }

  void subscribeBanner() async {
    if (SessionManager.instance.selectedProduct.getSubscriptionType() ==
        SubScriptionType.MTCLASSROOM.getStringName) {
      emit(SubscribeBannerState(show: true));
    } else {
      emit(SubscribeBannerState(show: false));
    }
  }

  getYoutubeTbcntList(String? code) async {
    var tblst = await DBHelper.getYoutubeTblstList();
    List<Tbcnt> tbcnt = await DBHelper.getYoutubeTbcntList(code!);
    emit(
      FreeCourseListState(
        status: HomeStatus.valid,
        tblistList: tblst,
        tbcntList: tbcnt,
      ),
    );
  }

  void getYoutubeTblstList() async {
    List<Tbcnt>? tbcnt;
    emit(FreeCourseListInitState());
    var tblst = await DBHelper.getYoutubeTblstList();
    tblst = await DBHelper.getYoutubeTblstList();
    if (tblst.isNotEmpty) {
      tbcnt = await DBHelper.getYoutubeTbcntList(tblst.first.code);
    }
    emit(
      FreeCourseListState(
        status: HomeStatus.valid,
        tblistList: tblst,
        tbcntList: tbcnt,
      ),
    );

    PostLogin postLogin = PostLogin();
    await postLogin.saveFreeCourseList();
    var updTblst = await DBHelper.getYoutubeTblstList();
    if (updTblst.isNotEmpty) {
      var updTbcnt = await DBHelper.getYoutubeTbcntList(updTblst.first.code);
      emit(
        FreeCourseListState(
          status: HomeStatus.valid,
          tblistList: updTblst,
          tbcntList: updTbcnt,
        ),
      );
    }
  }

  void postLogin() async {
    emit(PostLoginStarted());
    PostLogin postLogin = PostLogin();
    await postLogin.mainMethod().then((val) {
      emit(PostLoginCompleted());
    });
  }

  void getProductModels() async {
    emit(GetProductModelInitState());
    String userCode = SessionManager.instance.userModel.userCode!;
    final listProductModel = await DBHelper.getUserProductDetails(userCode);
    SessionManager.instance.listProductModel = listProductModel;
    emit(GetProductModelSuccessState(products: listProductModel));
  }

  void getAllLMSCourseListEvent() async {
    emit(GetALLLMSCourseListInitState());
    if (SessionManager.instance.listCourseCategory.isEmpty) {
      Response<dynamic> response = await homeRepository.getAllLMSCourseList();
      final categoryResponse = CourseCategoryResponse.fromJson(response.data);
      final add = categoryResponse.add ?? [];
      SessionManager.instance.listCourseCategory = add;
      emit(GetALLLMSCourseListSuccessState(categories: add));
    } else {
      List<CourseCategory> categories =
          SessionManager.instance.listCourseCategory;
      Future.delayed(const Duration(milliseconds: 150)).then((val) {
        emit(
          GetALLLMSCourseListSuccessState(
            categories: categories,
          ),
        );
      });
    }
  }

  Future<void> getCoursePath() async {
    emit(GetCouresePathInitState());
    if (!pref.productDBCopySuccessFull) {
      try {
        final String? externalDir = await getUnZipTempDirectory();
        String directory =
            "$externalDir${Platform.pathSeparator}${SessionManager.instance.selectedProduct.productCode}.zip";

        await homeRepository.getCoursePath().then((value) async {
          // AppLogger.log("getCoursePath :${value.data['coursedbpath']}");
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
                  downloadMessage,
                  dbPath,
                  true,
                );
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
                    String fileName = path
                        .basename(coursePath ?? "")
                        .replaceAll(".zip", ".db");
                    Directory appDocDir =
                        await getApplicationDocumentsDirectory();
                    String dbPath = path.join(appDocDir.path,
                        '${SessionManager.instance.selectedProduct.productCode}.db');
                    String sourceFilePath = path.join(
                        unzipDirectory,
                        SessionManager.instance.selectedProduct.productCode,
                        fileName);
                    result = await Utils.copyFileFromSourceToDestn(
                      sourceFilePath,
                      dbPath,
                      true,
                    );
                  } else {
                    result = false;
                    emit(GetCouresePathFailedState(errorMessage: "Failed"));
                  }
                } catch (e) {
                  result = false;
                  emit(GetCouresePathFailedState(errorMessage: e.toString()));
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

          emit(
            GetCouresePathCompletedState(
              coursePath: coursePath ?? "-",
              destinationFileName: directory,
            ),
          );
          //  await downloadCourse(
          //   url: coursePath ?? "",
          //   destinationFileName: directory,
          // );
        });
      } catch (e) {
        emit(GetCouresePathFailedState(errorMessage: e.toString()));
      }
    } else {
      emit(AllSet());
    }
  }

  Future<String> getDatabasePath(String courseCode) async {
    Directory appDocDir = await getApplicationDocumentsDirectory();
    return "${appDocDir.path}/$courseCode";
  }

  Future<void> downloadCourse({
    required String url,
    required String destinationFileName,
  }) async {
    emit(DownloadInitiated());
    try {
      var completer = Completer<bool>();
      String? externalDir = await getDatabasesPath();
      if (Platform.isIOS) {
        externalDir = (await getApplicationSupportDirectory()).path;
      }
      String directory = "$externalDir${Platform.pathSeparator}";
      double progress = 0;

      await homeRepository.downloadCourseDB(url, destinationFileName, (
        received,
        total,
      ) async {
        if (total != -1) {
          progress = (received / total) * 100;
          emit(DownloadProgress(
            progress: progress,
          ));
          // AppLogger.log("${progress.toStringAsFixed(0)}%");
          if (progress == 100) {
            completer.complete(true);
            //   await unzipAndDeleteFile(destinationFileName, directory),
            // );
            emit(
              DownloadCompleted(
                destinationFileName: destinationFileName,
                directory: directory,
              ),
            );
          }
        }
      });

      await completer.future;
    } catch (e) {
      // AppLogger.log('Error downloading course: $e');
      emit(DownloadFailed(errorMessage: "Download Failed"));
      rethrow;
    }
  }

  Future<void> unzipAndDeleteFile(
      String zipFilePath, String extractToPath) async {
    emit(UnzippingInitiated());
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
      emit(UnzippingCompleted());
      // return true;
    } catch (e) {
      emit(DownloadFailed(errorMessage: e.toString()));
      // AppLogger.log('Error unzipping and deleting file: $e');
      // return false;
    }
  }

  Future<String?> getUnZipTempDirectory() async {
    try {
      Directory? externalDir = Platform.isAndroid
          ? await getExternalStorageDirectory()
          : await getApplicationSupportDirectory();

      String directory =
          "${externalDir?.path}${Platform.pathSeparator}unZipTemp${Platform.pathSeparator}";
      AppLogger.log('getUnZipTempDirectory Path: $directory');
      return directory;
    } catch (e) {
      AppLogger.log('Error creating getUnZipTempDirectory: $e');
      rethrow;
    }
  }
}

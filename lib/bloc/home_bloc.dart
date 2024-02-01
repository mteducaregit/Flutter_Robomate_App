import 'dart:convert';
import 'dart:io';

import 'package:archive/archive.dart';
import 'package:flutter/services.dart';
import 'package:path_provider/path_provider.dart';
import 'package:robomate/helpers/app_common.dart';
import 'package:robomate/models/banner_model.dart';
import 'package:robomate/models/course_model.dart';
import 'package:robomate/models/demo_video_model.dart';
import 'package:robomate/models/live_stats_model.dart';
import 'package:robomate/models/toc_item_DB_model.dart';
import 'package:robomate/repository/home_repo.dart';
import 'package:robomate/utils/session_manager.dart';
import 'package:sqflite/sqflite.dart';

import '../helpers/app_message.dart';
import '../helpers/db_helper.dart';
import '../models/book_category_model.dart';
import '../models/book_list_DB_model.dart';
import '../models/book_list_model.dart';
import '../models/book_toc_model.dart';
import '../models/product_model.dart';
import '../repository/auth_repo.dart';
import 'base_bloc.dart';

enum HomeStatus {
  invalid,
  valid,
}

// State
class HomeState {
  HomeStatus status;
  final List<Tbcnt> tbcntList;
  final List<Tblst> tblistList;
  int selectedTbListIndex = 0;
  int liveStatusBlinkCurrentIndex = 0;
  String? courseCode = '';
  String? productCode = '';

  HomeState(
      {this.status = HomeStatus.invalid,
      this.tbcntList = const [],
      this.tblistList = const [],
      this.selectedTbListIndex = 0,
      this.liveStatusBlinkCurrentIndex = 0,
      this.courseCode = '',
      this.productCode = ''});

  HomeState copyWith(
      {HomeStatus? status,
      List<Tbcnt>? tbcntList,
      List<Tblst>? tblistList,
      int? selectedTbListIndex,
      int? liveStatusBlinkCurrentIndex,
      String? courseCode,
      String? productCode}) {
    return HomeState(
      status: status ?? this.status,
      tbcntList: tbcntList ?? this.tbcntList,
      tblistList: tblistList ?? this.tblistList,
      selectedTbListIndex: selectedTbListIndex ?? this.selectedTbListIndex,
      liveStatusBlinkCurrentIndex:
          liveStatusBlinkCurrentIndex ?? this.liveStatusBlinkCurrentIndex,
      courseCode: courseCode ?? this.courseCode,
      productCode: productCode ?? this.productCode,
    );
  }

  @override
  String toString() {
    return '''HomeState { status: $status }''';
  }
}

class HomeBloc extends BaseCubit<HomeState> {
  HomeBloc() : super(initialValue: HomeState());
  final HomeRepository _homeRepository = HomeRepository();
  final AuthRepository _authRepository = AuthRepository();

  LiveStatsModel? liveStatsData;
  bool isLiveDataReceive = false;

  Future<BannerModelResponse?> getProductBanner(String? productCode) async {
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
        SessionManager.instance.listCourseCategory = categoryResponse.add ?? [];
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
        await deleteDemoYoutubeVideo();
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
    AppLogger.log("getYoutubeTbcntList:  ${tbcnt}");
    commit(state.copyWith(
        status: HomeStatus.valid,
        tbcntList: tbcnt,
        selectedTbListIndex: index));
    AppLogger.log("getYoutubeTbcntList index :${index}");
  }

  Future<void> getYoutubeTblstList() async {
    var tblst = await DBHelper.getYoutubeTblstList();
    commit(state.copyWith(status: HomeStatus.valid, tblistList: tblst));
    await getYoutubeTbcntList(0);
    AppLogger.log("getYoutubeTblstList:  ${state.tblistList}");
  }

  deleteDemoYoutubeVideo() async {
    await DBHelper.deleteDemoYoutubeVideos();
  }

  Future<BannerModelResponse> loadBannerFromLocal() async {
    String data = await rootBundle.loadString('assets/banner_message.json');
    return BannerModelResponse.fromJson(jsonDecode(data));
  }

  Future<void> initialiseData() async {
    SessionManager.instance.userModel = pref.userModel!;
    if (SessionManager.instance.userModel.userCode != null) {
      await loadDataFromDB(SessionManager.instance.userModel.userCode!);
    }
  }

  //load data from DB
  loadDataFromDB(String userCode) async {
    final listProductModel = await DBHelper.getUserProductDetails(userCode);
    final listBatchModel = await DBHelper.getUserBatchDetails(userCode);
    SessionManager.instance.listProductModel = listProductModel;
    SessionManager.instance.listBatchModel = listBatchModel;
    if (listProductModel.isNotEmpty) {
      SessionManager.instance.selectedProduct = listProductModel.first;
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

  //BookList API's
  Future<bool> getFreeCourseList(String userCode) async {
    try {
      return await _homeRepository.getFreeCourseList().then((response) async {
        AppLogger.log("getFreeCourseList : ${response}");
        return true;
      });
    } catch (e) {
      print(e);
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
        late List<BooksModel> bookList = [];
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
            bookList.add(BooksModel(
                bookWebid: book.bookid,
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
      print(e);
      rethrow;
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

  Future<bool> getCoursePath() async {
    try {
      final String? externalDir = await getUnZipTempDirectory();
      String directory =
          "${externalDir}${Platform.pathSeparator}${SessionManager.instance.selectedProduct.courseCode}.Zip";

      return await _homeRepository.getCoursePath().then((value) {
        AppLogger.log("getCoursePath :${value.data['coursedbpath']}");
        AppLogger.log("getCoursePath externalDir  path :${directory}");
        downloadCourse(
          url: value.data['coursedbpath'],
          destinationFileName: directory,
        ).then((value) {
          if (value) {
            return true;
          }
        });
        return false;
      });
    } catch (e) {
      rethrow;
    }
  }

  Future<bool> downloadCourse(
      {required String url, required String destinationFileName}) async {
    try {
      final String externalDir = await getDatabasesPath();
      String directory = "${externalDir}${Platform.pathSeparator}";

      return await _homeRepository
          .downloadCourseDB(url, destinationFileName)
          .then((value) {
        unzipFile(zipFile: File(destinationFileName), extractToPath: directory);
        AppLogger.log("downloadCourseDB :${value.data}");
        return true;
      });
    } catch (e) {
      rethrow;
    }
  }

  Future<String?> getUnZipTempDirectory() async {
    try {
      // Get the external storage directory
      final Directory? externalDir = await getExternalStorageDirectory();

      String directory =
          "${externalDir?.path}${Platform.pathSeparator}unZipTemp${Platform.pathSeparator}";
      AppLogger.log('getUnZipTempDirectory Path: $directory');
      return directory;
    } catch (e) {
      AppLogger.log('Error creating getUnZipTempDirectory: $e');
      return null;
    }
  }

  Future<void> unzipFile({
    required File zipFile,
    required String extractToPath,
  }) async {
    // Read the Zip file from disk.
    final bytes = await zipFile.readAsBytes();
    // Decode the Zip file
    final Archive archive = ZipDecoder().decodeBytes(bytes);
    // Extract the contents of the Zip archive to extractToPath.
    for (final ArchiveFile file in archive) {
      final String filename = file.name;
      if (file.isFile) {
        final data = file.content as List<int>;
        File('$extractToPath/$filename')
          ..createSync(recursive: true)
          ..writeAsBytesSync(data);
      } else {
        // it should be a directory
        Directory('$extractToPath/$filename').create(recursive: true);
      }
    }
    await deleteFile(zipFile.path);
  }

  Future<void> deleteFile(String zipFile) async {
    try {
      AppLogger.log('deleteFile: $zipFile');

      final file = await File(zipFile);
      await file.delete();
    } catch (e) {
      AppLogger.log('Error deleteFile: $e');
    }
  }
}

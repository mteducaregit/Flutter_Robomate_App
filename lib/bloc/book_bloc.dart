import 'dart:io';

import 'package:archive/archive.dart';
import 'package:dio/dio.dart';
import 'package:flutter/foundation.dart';
import 'package:path_provider/path_provider.dart';
import 'package:robomate/helpers/app_common.dart';
import 'package:robomate/helpers/app_message.dart';
import 'package:robomate/models/book_category_model.dart';
import 'package:robomate/models/book_list_model.dart';

import '../helpers/db_helper/db_helper.dart';
import '../models/book_toc_model.dart';
import '../repository/home_repo.dart';
import '../utils/session_manager.dart';
import 'base_bloc.dart';

enum BookStatus {
  invalid,
  valid,
}

// State
class BookState {
  BookStatus status;
  Subject? subjectName;
  List<BookCategoryModel>? bookCategorySubject;
  List<Books>? bookItems;
  List<Tocitem>? bookTocItem;
  int? selectedSubject = 0;
  bool enableSearch = false;
  bool isDownloading = false;
  bool? isFileAvailable = false;
  double? bookDownloadValue = 0;
  BookState(
      {this.status = BookStatus.invalid,
      this.subjectName,
      this.bookCategorySubject,
      this.bookItems,
      this.bookTocItem,
      this.selectedSubject = 0,
      this.enableSearch = false,
      this.isDownloading = false,
      this.isFileAvailable = false,
      this.bookDownloadValue = 0});

  BookState copyWith({
    BookStatus? status,
    Subject? subjectName,
    List<BookCategoryModel>? bookCategorySubject,
    List<Books>? bookItems,
    List<Tocitem>? bookTocItem,
    int? selectedSubject,
    bool? enableSearch,
    bool? isDownloading,
    bool? isFileAvailable,
    double? bookDownloadValue,
  }) {
    return BookState(
        status: status ?? this.status,
        subjectName: subjectName ?? this.subjectName,
        bookCategorySubject: bookCategorySubject ?? this.bookCategorySubject,
        bookItems: bookItems ?? this.bookItems,
        bookTocItem: bookTocItem ?? this.bookTocItem,
        selectedSubject: selectedSubject ?? this.selectedSubject,
        enableSearch: enableSearch ?? this.enableSearch,
        isDownloading: isDownloading ?? this.isDownloading,
        isFileAvailable: isFileAvailable ?? this.isFileAvailable,
        bookDownloadValue: bookDownloadValue ?? this.bookDownloadValue);
  }

  @override
  String toString() {
    return 'BookState { status: $status }';
  }
}

class BookBloc extends BaseCubit<BookState> {
  BookBloc() : super(initialValue: BookState());
  final HomeRepository _homeRepository = HomeRepository();
  String searchHelpText =
      "Search \n Quickly search a particular book by typing say the book title";
  String bookCategoryHelpText =
      "Subject \n Select a to view books associated with it.";
  String buyNowHelpText =
      "BUY NOW \n Buy/Subscribe/Renew your courses,Test Series,eBooks,etc.online.";
  late TextEditingController searchController;

  String get _searchBook => searchController.text;
  bool get _isSearchBookValid => _searchBookValid;

  CancelToken? _cancelToken;

  bool get _searchBookValid => searchController.text.isNotEmpty;
  validator() async {
    if (_isSearchBookValid) {
      await searchBookItems(
          state.bookCategorySubject
              ?.elementAt(state.selectedSubject!)
              .categoryCourseID,
          state.bookCategorySubject?.elementAt(state.selectedSubject!).id,
          _searchBook);
    }
  }

  createController() {
    searchController = TextEditingController();
    searchController.addListener(() {
      validator();
    });
    commit(state.copyWith(status: BookStatus.valid, enableSearch: false));
  }

  Future<bool> init() async {
    try {
      List<BookCategoryModel>? bookCategorySubjects =
          await DBHelper.getBookCategoryList(
              SessionManager.instance.selectedProduct.courseCode.toString());
      AppLogger.log("getCategorysFromDB  in init: $bookCategorySubjects");
      List<Books>? bookItems = await DBHelper.getBookList(
          bookCategorySubjects.first.id,
          SessionManager.instance.selectedProduct.courseCode.toString());
      AppLogger.log("getBookItemFromDB in init : $bookItems");

      commit(state.copyWith(
          status: BookStatus.valid,
          selectedSubject: 0,
          bookCategorySubject: bookCategorySubjects,
          bookItems: bookItems));
      return true;
    } catch (e) {
      return false;
    }
  }

  Future getCategoryFromDB() async {
    List<BookCategoryModel>? bookCategorySubjects =
        await DBHelper.getBookCategoryList(
            SessionManager.instance.selectedProduct.courseCode.toString());
    AppLogger.log("getCategorysFromDB : $bookCategorySubjects");
    commit(state.copyWith(
        status: BookStatus.valid,
        bookCategorySubject: bookCategorySubjects,
        selectedSubject: 0));
  }

  Future getBookItemFromDB(int? categoryId, int index) async {
    List<Books>? bookItems = await DBHelper.getBookList(categoryId,
        SessionManager.instance.selectedProduct.courseCode.toString());
    AppLogger.log("getBookItemFromDB : $bookItems");

    commit(state.copyWith(
        status: BookStatus.valid,
        bookItems: bookItems,
        selectedSubject: index));
  }

  Future<bool> saveBookToc(String bookWebId, int id) async {
    List<Tocitem>? tocItem = [];
    try {
      return await _homeRepository.getBookToc(bookWebId).then((value) async {
        BookTocModel bookToc = BookTocModel.fromJson(value.data);
        for (var tocItems in bookToc.tocitem) {
          tocItem.add(Tocitem(
              bookId: id,
              pdf: tocItems.pdf,
              tocId: tocItems.tocId,
              title: tocItems.title,
              startPageNo: tocItems.startPage?.pageno.toString(),
              startPageDisplayName: tocItems.startPage?.display,
              endPageNo: tocItems.endPage?.pageno.toString(),
              endPageDisplayName: tocItems.endPage?.display,
              completeStatus: 0));
        }
        await DBHelper.saveBookTocList(tocItem, id);
        return true;
      });
    } catch (e) {
      AppMessage.errorMessage(e.toString());
      if (kDebugMode) {
        print(e);
      }
      rethrow;
    }
  }

  Future<List<Tocitem>> getBookToc(Books books) async {
    try {
      return await DBHelper.getBookTocList(
          bookId: books.id, bookWebId: books.bookid);
    } catch (e) {
      AppMessage.errorMessage(e.toString());
      rethrow;
    }
  }

  Future<void> searchBookItems(
      String? courseId, int? categoryId, String searchValue) async {
    List<Books>? bookItems =
        await DBHelper.searchBookItems(courseId, categoryId, searchValue);
    AppLogger.log("searchBookItems : $bookItems");
    commit(state.copyWith(status: BookStatus.valid, bookItems: bookItems));
  }

  enableSearch(bool value) {
    commit(state.copyWith(
        status: value ? BookStatus.valid : BookStatus.invalid,
        enableSearch: value));
  }

  downloading(String url, String? destinationFileNames,
      String destinationZipFileName) async {
    // Cancel the ongoing download if it exists
    _cancelToken?.cancel();

    // Create a new CancelToken
    _cancelToken = CancelToken();

    double progress = 0;
    String? file = await createBookDirectory(destinationZipFileName);

    if (file != null) {
      await _homeRepository.downloadTocBook(url, file, _cancelToken,
          (received, total) {
        if (total != -1) {
          AppLogger.log("${(received / total * 100).toStringAsFixed(0)}%");
          progress = (received / total * 100);
          if (progress == 100) {
            progressCompleted(file, destinationFileNames);
            commit(state.copyWith(
              status: progress > 0 ? BookStatus.valid : BookStatus.invalid,
              isDownloading: false,
              bookDownloadValue: 0,
            ));
          } else {
            commit(state.copyWith(
              status: progress > 0 ? BookStatus.valid : BookStatus.invalid,
              isDownloading: true,
              bookDownloadValue: progress,
            )); // Update progress value
          }
        }
      });
    }
  }

  Future<String?> createBookDirectory(String bookWebId) async {
    try {
      // Get the external storage directory
      final Directory? externalDir = await getExternalStorageDirectory();

      String directory =
          "${externalDir?.path}${Platform.pathSeparator}unZipTemp${Platform.pathSeparator}$bookWebId";
      AppLogger.log('Book Directory Path: $directory');
      return directory;
    } catch (e) {
      AppLogger.log('Error creating book directory: $e');
      return null;
    }
  }

  Future<void> getDownloadBookFromFile(
      String? fileName, String? zipFileName) async {
    try {
      var fileIsAvailable =
          await checkDownloadBookFromFile(fileName, zipFileName);
      AppLogger.log('fileIsAvailable: $fileIsAvailable');
      commit(state.copyWith(
          status: fileIsAvailable ? BookStatus.valid : BookStatus.invalid,
          isFileAvailable: fileIsAvailable));
    } catch (e) {
      AppLogger.log('Error getDownloadBookFromFile: $e');
    }
  }

  Future<bool> checkDownloadBookFromFile(
      String? fileName, String? zipFileName) async {
    try {
      // Get the external storage directory
      final Directory? externalDir = await getExternalStorageDirectory();

      String directory =
          "${externalDir?.path}${Platform.pathSeparator}.Books${Platform.pathSeparator}$fileName";

      // Create the directory if it doesn't exist
      //  Directory(directory).createSync(recursive: true);
      AppLogger.log('checkDownloadBookFromFile Path: $directory');
      return await Directory(directory).exists();
    } catch (e) {
      AppLogger.log('Error checkDownloadBookFromFile: $e');
      return false;
    }
  }

  Future<String?> getPdfFileFromBook(
      String? fileName, String? pdfFileName) async {
    try {
      // Get the external storage directory
      final Directory? externalDir = await getExternalStorageDirectory();

      String directory =
          "${externalDir?.path}${Platform.pathSeparator}.Books${Platform.pathSeparator}$fileName${Platform.pathSeparator}pdf${Platform.pathSeparator}$pdfFileName.pdf";

      // Create the directory if it doesn't exist
      //  Directory(directory).createSync(recursive: true);
      AppLogger.log('getPdfFileFromBook Path: $directory');
      return await directory;
    } catch (e) {
      AppLogger.log('Error getPdfFileFromBook: $e');
      return "";
    }
  }

  progressCompleted(String zipFilePath, String? destinationFileName) async {
    final Directory? externalDir = await getExternalStorageDirectory();

    String pathDirectory =
        "${externalDir?.path}${Platform.pathSeparator}.Books${Platform.pathSeparator}$destinationFileName";
    await unzipFile(zipFile: File(zipFilePath), extractToPath: pathDirectory);
    var fileIsAvailable =
        await checkDownloadBookFromFile(destinationFileName, zipFilePath);
    AppLogger.log('fileIsAvailable: $fileIsAvailable');
    commit(state.copyWith(
        status: fileIsAvailable ? BookStatus.valid : BookStatus.invalid,
        isFileAvailable: fileIsAvailable));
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
      await deleteFile(zipFile.path);
    }
  }

  Future<void> deleteFile(String zipFile) async {
    try {
      AppLogger.log('deleteFile: $zipFile');

      final file = File(zipFile);
      await file.delete();
    } catch (e) {
      AppLogger.log('Error deleteFile: $e');
    }
  }
}

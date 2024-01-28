import 'dart:io';

import 'package:dio/dio.dart';
import 'package:flutter_file_downloader/flutter_file_downloader.dart';
import 'package:path_provider/path_provider.dart';
import 'package:robomate/helpers/app_common.dart';
import 'package:robomate/helpers/app_message.dart';
import 'package:robomate/models/book_category_model.dart';
import 'package:robomate/models/book_list_model.dart';

import '../helpers/db_helper.dart';
import '../models/book_list_DB_model.dart';
import '../models/book_toc_model.dart';
import '../models/toc_item_DB_model.dart';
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
  List<BooksModel>? bookItems;
  List<TocItemDBModel>? bookTocItem;
  int? selectedSubject = 0;
  bool enableSearch = false;
  double? bookDownloadValue = 0;
  BookState(
      {this.status = BookStatus.invalid,
      this.subjectName,
      this.bookCategorySubject,
      this.bookItems,
      this.bookTocItem,
      this.selectedSubject = 0,
      this.enableSearch = false,
      this.bookDownloadValue = 0});

  BookState copyWith({
    BookStatus? status,
    Subject? subjectName,
    List<BookCategoryModel>? bookCategorySubject,
    List<BooksModel>? bookItems,
    List<TocItemDBModel>? bookTocItem,
    int? selectedSubject,
    bool? enableSearch,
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

  Future init() async {
    List<BookCategoryModel>? bookCategorySubjects =
        await DBHelper.getBookCategoryList(
            SessionManager.instance.selectedProduct.courseCode.toString());
    AppLogger.log("getCategorysFromDB  in init: $bookCategorySubjects");
    List<BooksModel>? bookItems = await DBHelper.getBookList(
        bookCategorySubjects.first.id,
        SessionManager.instance.selectedProduct.courseCode.toString());
    AppLogger.log("getBookItemFromDB in init : $bookItems");
    commit(state.copyWith(
        status: BookStatus.valid,
        selectedSubject: 0,
        bookCategorySubject: bookCategorySubjects,
        bookItems: bookItems));
  }

  Future getCategorysFromDB() async {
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
    List<BooksModel>? bookItems = await DBHelper.getBookList(categoryId,
        SessionManager.instance.selectedProduct.courseCode.toString());
    AppLogger.log("getBookItemFromDB : $bookItems");
    commit(state.copyWith(
        status: BookStatus.valid,
        bookItems: bookItems,
        selectedSubject: index));
  }

  Future<bool> saveBookToc(String bookWebId, int id) async {
    List<TocItemDBModel>? tocItem = [];
    try {
      return await _homeRepository.getBookToc(bookWebId).then((value) async {
        BookTocModel bookToc = BookTocModel.fromJson(value.data);
        for (var tocItems in bookToc.tocitem) {
          tocItem.add(TocItemDBModel(
              bookId: id,
              pdf: tocItems.pdf,
              tocId: tocItems.tocId,
              title: tocItems.title,
              startPageNo: tocItems.startPage.pageno,
              startPageDisplayName: tocItems.startPage.display,
              endPageNo: tocItems.endPage.pageno,
              endPageDisplayName: tocItems.endPage.display,
              completeStatus: 0));
        }
        await DBHelper.saveBookTocList(tocItem, id);
        return true;
      });
    } catch (e) {
      AppMessage.errorMessage(e.toString());
      print(e);
      rethrow;
    }
  }

  Future<List<TocItemDBModel>> getBookToc(int bookId) async {
    try {
      return await DBHelper.getBookTocList(bookId);
    } catch (e) {
      AppMessage.errorMessage(e.toString());
      rethrow;
    }
  }

  Future searchBookItems(
      String? courseId, int? categoryId, String searchValue) async {
    List<BooksModel>? bookItems =
        await DBHelper.searchBookItems(courseId, categoryId, searchValue);
    AppLogger.log("searchBookItems : $bookItems");
    commit(state.copyWith(status: BookStatus.valid, bookItems: bookItems));
  }

  enableSearch(bool value) {
    commit(state.copyWith(
        status: value ? BookStatus.valid : BookStatus.invalid,
        enableSearch: value));
  }

  downloading(String url, String destinationFileName) async {
/*    // Cancel the ongoing download if it exists
    _cancelToken?.cancel();

    // Create a new CancelToken
    _cancelToken = CancelToken();

    double progress = 0;
    String? file = await createBookDirectory(destinationFileName);
    AppLogger.log("file path: $file");

    if (file != null) {
      await _homeRepository.downloadTocBook(url, file!, _cancelToken,
          (received, total) {
        if (total != -1) {
          AppLogger.log((received / total * 100).toStringAsFixed(0) + "%");
          progress = (received / total * 100);
          commit(state.copyWith(
            status: progress > 0 ? BookStatus.valid : BookStatus.invalid,
            bookDownloadValue: progress,
          )); // Update progress value
        }
      });
    }*/
  }

  Future<String?> createBookDirectory(String bookWebId) async {
    try {
      // Get the external storage directory
      final Directory? externalDir = await getExternalStorageDirectory();

      // Create a subdirectory named ".Books" and the bookWebId within it
      String directory =
          "${externalDir?.path}${Platform.pathSeparator}.Books${Platform.pathSeparator}$bookWebId";

      // Create the directory if it doesn't exist
      Directory(directory).createSync(recursive: true);
      AppLogger.log('Book Directory Path: $directory');
      return directory;
    } catch (e) {
      AppLogger.log('Error creating book directory: $e');
      return null;
    }
  }
}

import 'package:robomate/helpers/app_common.dart';
import 'package:robomate/models/book_category_model.dart';
import 'package:robomate/models/book_list_model.dart';

import '../helpers/db_helper.dart';
import '../models/book_list_DB_model.dart';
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
  int? selectedSubject = 0;
  bool enableSearch = false;
  BookState(
      {this.status = BookStatus.invalid,
      this.subjectName,
      this.bookCategorySubject,
      this.bookItems,
      this.selectedSubject = 0,
      this.enableSearch = false});

  BookState copyWith(
      {BookStatus? status,
      Subject? subjectName,
      List<BookCategoryModel>? bookCategorySubject,
      List<BooksModel>? bookItems,
      int? selectedSubject,
      bool? enableSearch}) {
    return BookState(
        status: status ?? this.status,
        subjectName: subjectName ?? this.subjectName,
        bookCategorySubject: bookCategorySubject ?? this.bookCategorySubject,
        bookItems: bookItems ?? this.bookItems,
        selectedSubject: selectedSubject ?? this.selectedSubject,
        enableSearch: enableSearch ?? this.enableSearch);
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
}

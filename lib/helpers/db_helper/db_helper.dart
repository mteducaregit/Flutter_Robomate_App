import 'package:robomate/helpers/app_common.dart';
import 'package:robomate/models/book_analyse_model.dart';
import 'package:robomate/models/demo_video_model.dart';
import 'package:robomate/models/product_model.dart';
import 'package:robomate/models/user_batch_model.dart';
import 'package:robomate/utils/session_manager.dart';

import '../../models/book_category_model.dart';
import '../../models/book_list_model.dart';
import '../../models/book_toc_model.dart';
import '../../storage/db_manager.dart';

class DBHelper {
  static Future saveUserBatchDetails(List<UserBatchModel> listUserBatch) async {
    DbManager db = await DbManager.getInstance();
    for (var batchModel in listUserBatch) {
      Map<String, dynamic> map = batchModel.toJson();
      await db.insert(
          DbManager.scheduleDatabaseName, // db name
          DbManager.userBatchTable, // table name
          map, // row
          false // isReplace
      );
    }
  }

  static Future<List<UserBatchModel>> getUserBatchDetails(
      String? userCode) async {
    DbManager db = await DbManager.getInstance();
    final listUserBatch = await db.queryRows(DbManager.scheduleDatabaseName,
        DbManager.userBatchTable, 'UserCode = ?', [userCode]);
    if (listUserBatch != null) {
      return List<UserBatchModel>.from(
          listUserBatch.map((x) => UserBatchModel.fromJson(x)));
    }
    return [];
  }

  static Future deleteAllUserBatch(String? userCode) async {
    DbManager db = await DbManager.getInstance();
    await db.delete(
        DbManager.scheduleDatabaseName, // db name
        DbManager.userBatchTable, // table name
        'UserCode = ?', [userCode] // query
    );
  }

  static Future deleteDemoYoutubeVideos() async {
    DbManager db = await DbManager.getInstance();
    await db.deleteAll(DbManager.databaseName, DbManager.youtubeTbcntListTable);
    await db.deleteAll(DbManager.databaseName, DbManager.youtubeTblstListTable);
  }

  static Future deleteAllUserProduct(String? userCode) async {
    DbManager db = await DbManager.getInstance();
    await db.delete(DbManager.scheduleDatabaseName, DbManager.userProductTable,
        'UserCode = ?', [userCode]);
  }

  static Future<List<ProductModel>> getUserProductDetails(
      String? userCode) async {
    DbManager db = await DbManager.getInstance();
    final listProductBatch = await db.queryRows(DbManager.scheduleDatabaseName,
        DbManager.userProductTable, 'UserCode = ?', [userCode]);
    if (listProductBatch != null) {
      return List<ProductModel>.from(
          listProductBatch.map((x) => ProductModel.fromMap(x)));
    }
    return [];
  }

  static Future saveUserProductDetails(
      List<ProductModel> listUserProducts) async {
    DbManager db = await DbManager.getInstance();
    for (var productModel in listUserProducts) {
      Map<String, dynamic> map = productModel.toMap();
      await db.insert(DbManager.scheduleDatabaseName,
          DbManager.userProductTable, map, false);
    }
  }

  static Future saveBookList(List<Books> book) async {
    try {
      if (book.isEmpty) {
        return;
      }
      DbManager db = await DbManager.getInstance();
      List<Books> existingBookList = await getAllBookList(
          SessionManager.instance.selectedProduct.courseCode.toString());

      for (var newBooks in book) {
        if (!existingBookList
            .any((existing) => existing.courseId == newBooks.courseId)) {
          Map<String, dynamic> map = newBooks.toMap();
          await db.insert(
            DbManager.scheduleDatabaseName,
            DbManager.bookTable,
            map,
            false,
          );
        }
      }
    } catch (e) {
      print('Error in saveBookList: $e');
    }
  }

  static Future<void> saveBookCategoryList(
      List<BookCategoryModel>? bookCategory) async {
    try {
      if (bookCategory == null || bookCategory.isEmpty) {
        return;
      }

      DbManager db = await DbManager.getInstance();
      List<BookCategoryModel> existingCategories =
          await getBookAllCategoryList();

      for (var newCategory in bookCategory) {
        if (!existingCategories.any((existing) =>
            existing.categoryCourseID == newCategory.categoryCourseID)) {
          Map<String, dynamic> map = newCategory.toJson();
          await db.insert(
            DbManager.scheduleDatabaseName,
            DbManager.bookCategoryTable,
            map,
            false,
          );
        }
      }
    } catch (e) {
      print('Error in saveBookCategoryList: $e');
    }
  }

  static Future<void> saveBookTocList(
      List<Tocitem>? bookToc, int bookId) async {
    try {
      if (bookToc == null || bookToc.isEmpty) {
        return;
      }
      DbManager db = await DbManager.getInstance();
      List<Tocitem>? existingBookToc = await getBookTocList(bookId);

      for (var newBookToc in bookToc) {
        if (!existingBookToc
            .any((element) => element.bookId == newBookToc.bookId)) {
          Map<String, dynamic> map = newBookToc.toMap();
          AppLogger.log("saveBookTocList map: ${map}");
          await db.insert(
            DbManager.scheduleDatabaseName,
            DbManager.bookTocTable,
            map,
            false,
          );
        }
      }
    } catch (e) {
      print('Error in saveBookTocList: $e');
    }
  }

  static Future<List<BookCategoryModel>> getBookCategoryList(
      String categorycourseid) async {
    DbManager db = await DbManager.getInstance();
    final bookCateList = await db.queryRows(
        DbManager.scheduleDatabaseName,
        DbManager.bookCategoryTable,
        'categorycourseid = ?',
        [categorycourseid]);
    if (bookCateList != null) {
      return List<BookCategoryModel>.from(
          bookCateList.map((x) => BookCategoryModel.fromJson(x)));
    }
    return [];
  }

  static Future<List<BookCategoryModel>> getBookAllCategoryList() async {
    DbManager db = await DbManager.getInstance();
    final bookCateList = await db.queryAllRows(
      DbManager.scheduleDatabaseName,
      DbManager.bookCategoryTable,
    );
    if (bookCateList != null) {
      return List<BookCategoryModel>.from(
          bookCateList.map((x) => BookCategoryModel.fromJson(x)));
    }
    return [];
  }

  static Future<List<Books>> getBookList(
      int? categoryid, String courseid) async {
    DbManager db = await DbManager.getInstance();
    final bookList = await db.queryRows(
        DbManager.scheduleDatabaseName,
        DbManager.bookTable,
        'categoryid = ? AND courseid = ?',
        [categoryid, courseid]);
    AppLogger.log("categoryid:$categoryid courseid:$courseid");
    if (bookList != null) {
      return List<Books>.from(bookList.map((x) => Books.fromMap(x)));
    }
    return [];
  }

  static Future<List<Tocitem>> getBookTocList(int? bookId) async {
    DbManager db = await DbManager.getInstance();
    final bookTocList = await db.queryRows(DbManager.scheduleDatabaseName,
        DbManager.bookTocTable, 'book_id = ?', [bookId]);
    if (bookTocList != null) {
      return List<Tocitem>.from(bookTocList.map((x) => Tocitem.fromMap(x)));
    }
    return [];
  }

  static Future<Tocitem?> getBookToc(int? bookId, String? tocId) async {
    DbManager db = await DbManager.getInstance();
    final bookTocList = await db.queryRows(DbManager.scheduleDatabaseName,
        DbManager.bookTocTable, 'book_id = ? AND toc_id = ?', [bookId, tocId]);
    if (bookTocList != null) {
      return Tocitem.fromMap(bookTocList.first);
    }
  }

  static Future<List<Books>> searchBookItems(
      String? courseId, int? categoryId, String searchValue) async {
    DbManager db = await DbManager.getInstance();
    final bookList = await db.queryRows(
        DbManager.scheduleDatabaseName,
        DbManager.bookTable,
        ' courseid = ? AND categoryid =?  AND displayname LIKE ?',
        [courseId, categoryId, '%$searchValue%']);
    if (bookList != null) {
      return List<Books>.from(bookList.map((x) => Books.fromMap(x)));
    }
    return [];
  }

  static Future<List<Books>> getAllBookList(String courseid) async {
    DbManager db = await DbManager.getInstance();
    final bookList = await db.queryRows(DbManager.scheduleDatabaseName,
        DbManager.bookTable, 'courseid = ?', [courseid]);
    if (bookList != null) {
      return List<Books>.from(bookList.map((x) => Books.fromMap(x)));
    }
    return [];
  }

  static Future saveYoutubeFreeVideos(
      DemoYoutubeVideoModel demoYoutubeVideoModel) async {
    DbManager db = await DbManager.getInstance();

    for (var tbcnt in demoYoutubeVideoModel.data.tbcnt) {
      Map<String, dynamic> map = tbcnt.toJson();
      await db.insert(
          DbManager.databaseName, DbManager.youtubeTbcntListTable, map, false);
    }

    for (var tblst in demoYoutubeVideoModel.data.tblst) {
      Map<String, dynamic> map = tblst.toJson();
      await db.insert(
          DbManager.databaseName, DbManager.youtubeTblstListTable, map, false);
    }
  }

  static Future<List<Tbcnt>> getYoutubeTbcntList(String code) async {
    DbManager db = await DbManager.getInstance();
    var receiveDate = await db.queryRows(DbManager.databaseName,
        DbManager.youtubeTbcntListTable, 'cccode = ?', [code]);
    AppLogger.log("receive getYoutubeTbcntList from DB : ${receiveDate}");
    if (receiveDate != null) {
      return List<Tbcnt>.from(receiveDate.map((x) => Tbcnt.fromJson(x)));
    } else {
      return [];
    }
  }

  static Future<List<Tblst>> getYoutubeTblstList() async {
    DbManager db = await DbManager.getInstance();
    var receiveDate = await db.queryAllRows(
        DbManager.databaseName, DbManager.youtubeTblstListTable);
    AppLogger.log("receive getYoutubeTblstList from DB : ${receiveDate}");
    if (receiveDate != null) {
      return List<Tblst>.from(receiveDate.map((x) => Tblst.fromJson(x)));
    }
    return [];
  }

  static Future<void> storeBookAnalyticsDate(
      BookAnalyseModel bookAnalyseData) async {
    try {
      DbManager db = await DbManager.getInstance();

      Map<String, dynamic> map = bookAnalyseData.toJson();
      await db.insert(
        DbManager.scheduleDatabaseName,
        DbManager.bookAnalyseTable,
        map,
        true,
      );
    } catch (e) {
      print('Error in saveBookTocList: $e');
    }
  }

  static Future<void> getBookAnalyticsDate(
      BookAnalyseModel bookAnalyseData) async {
    try {
      DbManager db = await DbManager.getInstance();

      await db.queryRows(
          DbManager.scheduleDatabaseName,
          DbManager.bookAnalyseTable,
          'book_id = ? AND book_page_id=?',
          [bookAnalyseData.bookId]);
    } catch (e) {
      print('Error in saveBookTocList: $e');
    }
  }
}

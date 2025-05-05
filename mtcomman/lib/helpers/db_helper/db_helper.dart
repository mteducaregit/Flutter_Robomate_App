import 'package:robomate/helpers/app_common.dart';
import 'package:mtcomman/models/book_analyse_model.dart';
import 'package:mtcomman/models/demo_video_model.dart';
import 'package:mtcomman/models/product_model.dart';
import 'package:mtcomman/models/user_batch_model.dart';
import 'package:robomate/storage/roboassess_db_manager.dart';
import 'package:mtcomman/utils/session_manager.dart';

import 'package:mtcomman/models/book_category_model.dart';
import 'package:mtcomman/models/book_list_model.dart';
import 'package:mtcomman/models/book_toc_model.dart';
import 'package:mtcomman/models/user_model.dart';
import 'package:robomate/storage/db_manager.dart';
import 'package:robomate/utils/db_table_column.dart';

class DBHelper {
  static Future<bool> _isRecordExists(String table,
      {String? columnName, required String where}) async {
    DbManager db = await DbManager.getInstance();

    try {
      var count = await db.rawQueryAllRows(DbManager.scheduleDatabaseName,
          "SELECT COUNT($columnName) FROM $table WHERE $where");
      var v = count?.first;
      return v?.values.first > 0;
    } catch (e) {
      return false;
    }
  }
  static Future<bool> _isRecordRobomateDBExists(String table,
      {String? columnName, required String where}) async {
    DbManager db = await DbManager.getInstance();

    try {
      var count = await db.rawQueryAllRows(DbManager.databaseName,
          "SELECT COUNT($columnName) FROM $table WHERE $where");
      var v = count?.first;
      return v?.values.first > 0;
    } catch (e) {
      return false;
    }
  }
  static Future<bool> deleteUserinfo(String userCode) async {
    bool isSuccessful = true;
    DbManager db = await DbManager.getInstance();

    try {
      await db.delete(
          DbManager.scheduleDatabaseName, // db name
          DBTableColumn.tableUserDetails,
          'UserCode = ?',
          [userCode] // query
          );
    } catch (e) {
      isSuccessful = false;
      print('Error deleting user info: $e');
    } finally {
      // If you have a custom method to close the database, call it here
      // await closeDatabase();
    }

    return isSuccessful;
  }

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

  static Future manipulateUserBatchDetails(
      UserBatchModelResponse bathList, String userCode) async {
    DbManager db = await DbManager.getInstance();

    for (UserBatchModel deleteBatch in bathList.deleteList ?? []) {
      db.delete(
          DbManager.scheduleDatabaseName,
          DbManager.userBatchTable,
          " ${DBTableColumn.columnUserBatchDetailsBatchCode}= ${deleteBatch.batchCode} AND ${DBTableColumn.columnUserBatchDetailsUserCode} = ${deleteBatch.userCode} AND ${DBTableColumn.columnUserBatchDetailsProductCode} = ${deleteBatch.productCode}",
          []);
    }

    for (UserBatchModel addBatch in bathList.addList ?? []) {
      bool batchIsAvailable = await _isRecordExists(
          DBTableColumn.tableUserBatchDetails,
          columnName: DBTableColumn.columnUserBatchDetailsBatchCode,
          where:
              "${DBTableColumn.columnUserBatchDetailsBatchCode} = '${addBatch.batchCode ?? ""}' AND ${DBTableColumn.columnUserBatchDetailsUserCode} = '${addBatch.userCode ?? ""}' AND ${DBTableColumn.columnUserBatchDetailsProductCode} = '${addBatch.productCode ?? ""}'");

      if (!batchIsAvailable == true) {
        await db.insertWithConfig(DbManager.scheduleDatabaseName,
            DBTableColumn.tableUserBatchDetails, addBatch.toJson());
      }
    }

    for (UserBatchModel updateBatch in bathList.updateList ?? []) {
      bool batchIsAvailable = await _isRecordExists(
          DBTableColumn.tableUserBatchDetails,
          columnName: DBTableColumn.columnUserBatchDetailsBatchCode,
          where:
              "${DBTableColumn.columnUserBatchDetailsBatchCode} = '${updateBatch.batchCode ?? ""}' AND ${DBTableColumn.columnUserBatchDetailsUserCode} = '${updateBatch.userCode ?? ""}' AND ${DBTableColumn.columnUserBatchDetailsProductCode} = '${updateBatch.productCode ?? ""}'");
      String whereClause =
          "${DBTableColumn.columnUserBatchDetailsBatchCode} = '${updateBatch.batchCode ?? ""}' AND ${DBTableColumn.columnUserBatchDetailsUserCode} = '${updateBatch.userCode ?? ""}' AND ${DBTableColumn.columnUserBatchDetailsProductCode} = '${updateBatch.productCode ?? ""}'";

      if (batchIsAvailable) {
        await db.updateWithConfig(
          DbManager.scheduleDatabaseName,
          DBTableColumn.tableUserBatchDetails,
          updateBatch.toJson(),
          whereClause,
        );
      }
    }
  }

  static Future<bool> updateUserPropertyIsUat(
      int value, String userCode) async {
    DbManager db = await DbManager.getInstance();

    var whereClause = "${DBTableColumn.columnUserDetailsUserCode} = '$value '";
    Map<String, dynamic> cv = {"IsUAT": value};

    bool userDetailsIsAvailable = await _isRecordExists(
        DBTableColumn.tableUserDetails,
        columnName: DBTableColumn.columnUserDetailsUserCode,
        where: whereClause);
    if (userDetailsIsAvailable) {
      int? id = await db.updateWithConfig(
            DbManager.scheduleDatabaseName,
            DBTableColumn.tableUserBatchDetails,
            cv,
            whereClause,
          ) ??
          0;
      if (id > 0) {
        return true;
      }
    }
    return false;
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
        'UserCode = ?',
        [userCode] // query
        );
  }

  static Future deleteDemoYoutubeVideos() async {
    DbManager db = await DbManager.getInstance();
    await db.deleteAll(DbManager.databaseName, DbManager.youtubeTbcntListTable);
    await db.deleteAll(DbManager.databaseName, DbManager.youtubeTblstListTable);
  }

  static Future<bool> deleteAllUserProduct(String? userCode) async {
    try {
      DbManager db = await DbManager.getInstance();
      var query = "DELETE  FROM UserProductDetails WHERE UserCode='${userCode}'";
      await db.rawQueryAllRows(DbManager.scheduleDatabaseName, query);
    return true;
    }catch(e){
      return false;
    }

  }

  static Future<List<ProductModel>> getUserProductDetails(
      String? userCode) async {
    DbManager db = await DbManager.getInstance();
    final listProductBatch = await db.queryRows(DbManager.scheduleDatabaseName,
        DbManager.userProductTable, 'UserCode = ?', ['${userCode}']);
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
      var whereClause = "UserCode = '${productModel.userCode} '";

      bool isAvailable = await _isRecordExists(
          DbManager.userProductTable,
          columnName: DBTableColumn.columnUserDetailsUserCode,
          where: whereClause);

      if(!isAvailable) {
        await db.insert(DbManager.scheduleDatabaseName,
            DbManager.userProductTable, map, false);
      }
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
      List<Tocitem>? existingBookToc = await getBookTocList(bookId: bookId);

      for (var newBookToc in bookToc) {
        if (!existingBookToc
            .any((element) => element.bookId == newBookToc.bookId)) {
          Map<String, dynamic> map = newBookToc.toMap();
          AppLogger.log("saveBookTocList map: $map");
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
    List<Books> listOfBook = [];

    try {
      DbManager db = await DbManager.getInstance();
      final bookList = await db.queryRows(
          DbManager.scheduleDatabaseName,
          DbManager.bookTable,
          'categoryid = ? AND courseid = ?',
          [categoryid, courseid]);
      if (bookList != null) {
        for (var list in bookList) {
          Books book = Books.fromMap(list);
          var content = await setBookCompletedStatus(
              book, SessionManager.instance.userModel.userCode ?? "");
          if (content != null && content.isNotEmpty) {
            int totalPage = int.tryParse(book.totalpages ?? "0") ?? 0;
            int pageVisited = content.length;
            int percentCovered = ((pageVisited / totalPage) * 100).round();
            book.bookCompleteStatus = percentCovered;
            int totalTimeSpent = 0;
            for (var data in content) {
              totalTimeSpent += data["book_time_spent"] as int;
            }
            book.totalTimeSpent = totalTimeSpent;
          }
          listOfBook.add(book);
        }
      }
    } catch (e) {
      AppLogger.log(" error in getBookList  :$e ");
    }
    return listOfBook;
  }

  static Future<List<Tocitem>> getBookTocList(
      {int? bookId, String? bookWebId}) async {
    DbManager db = await DbManager.getInstance();
    final bookTocList = await db.queryRows(DbManager.scheduleDatabaseName,
        DbManager.bookTocTable, 'book_id = ?', [bookId]);
    List<Tocitem> tocItems = [];

    if (bookTocList != null) {
      for (var bookTocMap in bookTocList) {
        Tocitem tocitem = Tocitem.fromMap(bookTocMap);
        String? endPages = tocitem.endPageNo;
        String? startPages = tocitem.startPageNo;

        var totalPage = (endPages != null && startPages != null)
            ? (int.parse(endPages) - int.parse(startPages)) + 1
            : null;

        var content = await setBookTOCCompletedStatus(tocitem, bookWebId ?? "",
            SessionManager.instance.userModel.userCode ?? "");

        if (content != null && content.isNotEmpty) {
          int pageVisited = content.length;
          int percentCovered = ((pageVisited / totalPage!) * 100).round();
          tocitem.completeStatus = percentCovered;
          int totalTimeSpent = 0;
          for (var data in content) {
            totalTimeSpent += data["book_time_spent"] as int;
          }
          tocitem.totalTimeSpent = totalTimeSpent;
        }
        tocItems.add(tocitem);
      }
    }
    return tocItems;
  }

  static Future<Tocitem?> getBookToc(int? bookId, String? tocId) async {
    DbManager db = await DbManager.getInstance();
    final bookTocList = await db.queryRows(DbManager.scheduleDatabaseName,
        DbManager.bookTocTable, 'book_id = ? AND toc_id = ?', [bookId, tocId]);
    if (bookTocList != null) {
      return Tocitem.fromMap(bookTocList.first);
    }
    return null;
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
      var whereClause = "id = '${tbcnt.id}'";

      Map<String, dynamic> map = tbcnt.toJson();
      bool isAvailable = await _isRecordRobomateDBExists(
          DbManager.youtubeTbcntListTable,
          columnName: "id",
          where: whereClause);
      if(!isAvailable)
        {
          db.insertWithConfig( DbManager.databaseName, DbManager.youtubeTbcntListTable, map);
        }else{
        db.updateWithConfig( DbManager.databaseName, DbManager.youtubeTbcntListTable, map,whereClause);

      }
   /*   await db.insert(
          DbManager.databaseName, DbManager.youtubeTbcntListTable, map, false);*/
    }
    for (var tblst in demoYoutubeVideoModel.data.tblst) {
      Map<String, dynamic> map = tblst.toJson();
      var whereClause = "code = '${tblst.code}'";

      bool isAvailable = await _isRecordRobomateDBExists(
          DbManager.youtubeTblstListTable,
          columnName: "code",
          where: whereClause);
      if(!isAvailable)
      {
        db.insertWithConfig( DbManager.databaseName, DbManager.youtubeTblstListTable, map);
      }else{
        db.updateWithConfig( DbManager.databaseName, DbManager.youtubeTblstListTable, map,whereClause);

      }

   /*   await db.insert(
          DbManager.databaseName, DbManager.youtubeTblstListTable, map, false);*/
    }
  }

  static Future<List<Tbcnt>> getYoutubeTbcntList(String code) async {
    DbManager db = await DbManager.getInstance();
    var receiveDate = await db.queryRows(
      DbManager.databaseName,
      DbManager.youtubeTbcntListTable,
      'cccode = ?',
      [code],
    );
    // AppLogger.log("receive getYoutubeTbcntList from DB : $receiveDate");
    if (receiveDate != null) {
      return List<Tbcnt>.from(receiveDate.map((x) => Tbcnt.fromJson(x)));
    } else {
      return [];
    }
  }

  static Future<List<Tblst>> getYoutubeTblstList() async {
    DbManager db = await DbManager.getInstance();
    var receiveDate = await db.queryAllRows(
      DbManager.databaseName,
      DbManager.youtubeTblstListTable,
    );
    // AppLogger.log("receive getYoutubeTblstList from DB : $receiveDate");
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

      String whereClause =
          "book_page_id= '${bookAnalyseData.bookPageId}' AND book_userid = '${bookAnalyseData.bookUserId}' AND book_tocid = '${bookAnalyseData.bookTocId}'";
      int bookTimeSpentExists = await _bookTimeSpentExists(
            DbManager.scheduleDatabaseName,
            DbManager.bookAnalyseTable,
            where: whereClause,
          ) ??
          0;

      if (bookTimeSpentExists > 1) {
        BookAnalyseModel localBookAnalyseData = BookAnalyseModel(
          bookId: bookAnalyseData.bookId,
          bookPageId: bookAnalyseData.bookPageId,
          bookTocId: bookAnalyseData.bookTocId,
          bookUserId: bookAnalyseData.bookUserId,
          bookTimeSpent:
              (bookAnalyseData.bookTimeSpent ?? 0) + bookTimeSpentExists,
        );

        Map<String, dynamic> json = localBookAnalyseData.toJson();

        await db.updateWithConfig(
          DbManager.scheduleDatabaseName,
          DbManager.bookAnalyseTable,
          json,
          whereClause,
        );
      } else {
        await db.insertWithConfig(
          DbManager.scheduleDatabaseName,
          DbManager.bookAnalyseTable,
          map,
        );
      }
    } catch (e) {
      print('Error in saveBookTocList: $e');
    }
  }

  static Future<List<Map<String, dynamic>>?> setBookCompletedStatus(
      Books book, String userCode) async {
    try {
      DbManager db = await DbManager.getInstance();

      return await db.queryRows(
          DbManager.scheduleDatabaseName,
          DbManager.bookAnalyseTable,
          'book_id = ? AND book_userid=?',
          [book.bookid, userCode]);
    } catch (e) {
      print('Error in setBookCompletedStatus: $e');
    }
    return null;
  }

  static Future<int?> _bookTimeSpentExists(String dBName, String table,
      {required String where}) async {
    int? time = 0;

    try {
      DbManager db = await DbManager.getInstance();
      List<Map<String, dynamic>>? result = await db.rawQueryAllRows(
          DbManager.scheduleDatabaseName,
          "SELECT  book_time_spent FROM $table WHERE $where");
      AppLogger.log("_bookTimeSpentExists $result");
      if (result != null && result.isNotEmpty) {
        dynamic count = result.first['book_time_spent'];
        time = int.tryParse(count.toString());
      }

      return time; // Return the parsed time
    } catch (e) {
      // Handle any exceptions that occur during the database operation
      print("Error: $e"); // Print the error for debugging purposes
      return null; // Return null to indicate an error occurred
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

  static Future<List<Map<String, dynamic>>?> setBookTOCCompletedStatus(
      Tocitem tocItem, String bookWebId, String userCode) async {
    try {
      DbManager db = await DbManager.getInstance();

      var content = await db.queryRows(
          DbManager.scheduleDatabaseName,
          DbManager.bookAnalyseTable,
          ' book_userid = ? AND  book_tocid = ? AND  book_id = ? AND book_page_id =?',
          [userCode, tocItem.bookId, bookWebId, tocItem.startPageNo]);
      return content;
    } catch (e) {
      AppLogger.log('Error in setBookTOCCompletedStatus: $e');
    }
    return null;
  }

  static Future<bool> insertUserDetails(UserModel userDetails) async {
    DbManager db = await DbManager.getInstance();

    int id = 0;
    try {
      await deleteUserinfo(userDetails.userCode ?? "");
      var whereClause = "UserCode= ${userDetails.userCode ?? ""}";

      bool userDetailsIsAvailable = await _isRecordExists(
          DBTableColumn.tableUserDetails,
          columnName: DBTableColumn.columnUserDetailsUserCode,
          where: whereClause);
      if (!userDetailsIsAvailable) {
        id = await db.insertWithConfig(
              DbManager.scheduleDatabaseName,
              DBTableColumn.tableUserDetails,
              userDetails.toDBJson(),
            ) ??
            0;
      }
      if (id > 0) {
        return true;
      }
    } catch (e) {}
    return false;
  }

  static Future<UserModel?> getUserDetails(
      String userName, String password) async {
    DbManager db = await DbManager.getInstance();
    UserModel? userModel;

    var query =
        "SELECT * FROM ${DBTableColumn.tableUserDetails} WHERE trim(lower(${DBTableColumn.columnUserDetailsLoginId})) = trim(lower('$userName'))";
    if (userName.isEmpty && password.isEmpty) {
      query =
          "SELECT * FROM ${DBTableColumn.tableUserDetails}WHERE${DBTableColumn.columnUserDetailsLoginId}=${1}";
    }
    var content =
        await db.rawQueryAllRows(DbManager.scheduleDatabaseName, query);

    if (content != null) {
      userModel = UserModel.fromJson(content[0]);
    }

    if (userModel != null && userModel.userCode != null) {
      await getUserProductDetails(userModel.userCode).then((value) {
        if (value.isNotEmpty) {
          userModel?.productDetails = value;
        }
      });
    }

    return userModel;
  }
}

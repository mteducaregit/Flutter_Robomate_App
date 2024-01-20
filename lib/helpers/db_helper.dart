import 'package:robomate/helpers/app_common.dart';
import 'package:robomate/models/demo_video_model.dart';
import 'package:robomate/models/product_model.dart';
import 'package:robomate/models/user_batch_model.dart';

import '../storage/db_manager.dart';

class DBHelper {
  static Future saveUserBatchDetails(List<UserBatchModel> listUserBatch) async {
    DbManager db = await DbManager.getInstance();
    for (var batchModel in listUserBatch) {
      Map<String, dynamic> map = batchModel.toJson();
      await db.insert(DbManager.userBatchTable, map, false);
    }
  }

  static Future<List<UserBatchModel>> getUserBatchDetails(
      String? userCode) async {
    DbManager db = await DbManager.getInstance();
    final listUserBatch = await db
        .queryRows(DbManager.userBatchTable, 'UserCode = ?', [userCode]);
    if (listUserBatch != null) {
      return List<UserBatchModel>.from(
          listUserBatch.map((x) => UserBatchModel.fromJson(x)));
    }
    return [];
  }

  static Future deleteAllUserBatch(String? userCode) async {
    DbManager db = await DbManager.getInstance();
    await db.delete(DbManager.userBatchTable, 'UserCode = ?', [userCode]);
  }

  static Future deleteDemoYoutubeVideos() async {
    DbManager db = await DbManager.getInstance();
    await db.deleteAll(DbManager.youtubeTbcntListTable);
    await db.deleteAll(DbManager.youtubeTblstListTable);
  }

  static Future deleteAllUserProduct(String? userCode) async {
    DbManager db = await DbManager.getInstance();
    await db.delete(DbManager.userProductTable, 'UserCode = ?', [userCode]);
  }

  static Future<List<ProductModel>> getUserProductDetails(
      String? userCode) async {
    DbManager db = await DbManager.getInstance();
    final listProductBatch = await db
        .queryRows(DbManager.userProductTable, 'UserCode = ?', [userCode]);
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
      await db.insert(DbManager.userProductTable, map, false);
    }
  }

  static Future saveYoutubeFreeVideos(
      DemoYoutubeVideoModel demoYoutubeVideoModel) async {
    DbManager db = await DbManager.getInstance();
    for (var tbcnt in demoYoutubeVideoModel.data.tbcnt) {
      Map<String, dynamic> map = tbcnt.toJson();
      await db.insert(DbManager.youtubeTbcntListTable, map, false);
    }
    for (var tblst in demoYoutubeVideoModel.data.tblst) {
      Map<String, dynamic> map = tblst.toJson();
      await db.insert(DbManager.youtubeTblstListTable, map, false);
    }
  }

  static Future<List<Tbcnt>> getYoutubeTbcntList(String code) async {
    DbManager db = await DbManager.getInstance();
    var receiveDate = await db
        .queryRows(DbManager.youtubeTbcntListTable, 'cccode = ?', [code]);
    AppLogger.log("receive getYoutubeTbcntList from DB : ${receiveDate}");
    if (receiveDate != null) {
      return List<Tbcnt>.from(receiveDate.map((x) => Tbcnt.fromJson(x)));
    } else {
      return [];
    }
  }

  static Future<List<Tblst>> getYoutubeTblstList() async {
    DbManager db = await DbManager.getInstance();
    var receiveDate = await db.queryAllRows(DbManager.youtubeTblstListTable);
    AppLogger.log("receive getYoutubeTblstList from DB : ${receiveDate}");
    if (receiveDate != null) {
      return List<Tblst>.from(receiveDate.map((x) => Tblst.fromJson(x)));
    }
    return [];
  }
}

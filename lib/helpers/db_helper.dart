import 'package:robomate/models/product_model.dart';
import 'package:robomate/models/user_batch_model.dart';

import '../storage/db_manager.dart';

class DBHelper {
  static Future saveUserBatchDetails(List<dynamic> listUserBatch) async {
    DbManager db = await DbManager.getInstance();
    db.insertData(DbManager.userBatchTable, listUserBatch);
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
          listProductBatch.map((x) => ProductModel.fromJson(x)));
    }
    return [];
  }
}

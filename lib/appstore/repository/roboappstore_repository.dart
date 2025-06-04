import 'package:appstore/appstore/feature/board/boardName_model.dart';
import 'package:appstore/appstore/feature/chapterListByProduct/chapterlistbyproduct.dart';
import 'package:appstore/appstore/feature/courselist/courselistmodel.dart';
import 'package:appstore/appstore/feature/payment_gateway_screen/appStore_paymentWay_model.dart';
import 'package:appstore/appstore/feature/productDetails/product_model.dart';
import 'package:dio/dio.dart';
import 'package:mtcomman/models/boarddetails_model.dart';

abstract class AppstoreRepository {
  Future<List<BoardNameModel>> fetchBoardName({required String boardCode});
  Future<List<BoardDetailsModel>> fetchBoardDetails(
      {required String courseCode});
  Future<List<CourseListModel>> fetchCourseList({required String boardCode});
  Future<AppStorePaymentWayModel> fetchGatewayStates();
  Future<ProductListModel?> fetchProducts({required String productCode});
  Future<Response> getUserDetails(
      {required String userCode,
      required String address,
      required String district,
      required String location,
      required String phone,
      required String pincode,
      required String stateName});
  Future<List<ChapterListByProduct>> chapterListByProductCode(
      {required String productCode});
}

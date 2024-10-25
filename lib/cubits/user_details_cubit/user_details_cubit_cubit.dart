import 'package:dio/dio.dart';
import 'package:robomate/bloc/base_bloc.dart';
import 'package:robomate/helpers/app_message.dart';
import 'package:robomate/helpers/db_helper/db_helper.dart';
import 'package:robomate/models/product_model.dart';
import 'package:robomate/models/user_batch_model.dart';
import 'package:robomate/models/user_model.dart';
import 'package:robomate/repository/auth_repo.dart';
import 'package:robomate/utils/session_manager.dart';

part 'user_details_cubit_state.dart';

class UserDetailsCubit extends BaseCubit<UserDetailsCubitState> {
  UserDetailsCubit() : super(initialValue: UserDetailsCubitInitial());
  AuthRepository authRepository = AuthRepository();

  Future<void> getUserDetails() async {
    try {
      final Response response = await authRepository.getUserDetail();
      final UserModel userModel = UserModel.fromJson(response.data);
      SessionManager.instance.userModel = userModel;
      pref.userModel = userModel;
      if (userModel.productDetails != null) {
        SessionManager.instance.selectedProduct =
            userModel.productDetails!.first;
      }
      emit(UserData(userModel: userModel));
    } catch (e) {
      AppMessage.errorMessage(e.toString());
      rethrow;
    }
  }

  Future<void> getUserProductDetails() async {
    emit(GetUserProductsInitState());
    try {
      Response response = await authRepository.getUserProductDetails();
      ProductModelResponse productResponse =
          ProductModelResponse.fromJson(response.data);
      final isUatUser = productResponse.isUatUser;
      final add = productResponse.addList ?? [];
      final update = productResponse.updateList ?? [];

      pref.isUATProduct = isUatUser;
      List<ProductModel> listProductModels = [];

      listProductModels.addAll(add);
      listProductModels.addAll(update);
      print(listProductModels);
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
      emit(GetUserProductsCompletedState());
    } catch (e) {
      AppMessage.errorMessage(e.toString());
      rethrow;
    }
  }

  Future<void> getUserBatchDetails() async {
    emit(GetUserBatchsInitState());
    try {
      Response response = await authRepository.getUserBatchDetails();
      UserBatchModelResponse userBatchResponse =
          UserBatchModelResponse.fromJson(response.data);
      List<UserBatchModel> add = userBatchResponse.addList ?? [];
      List<UserBatchModel> update = userBatchResponse.updateList ?? [];

      List<UserBatchModel> listBatchModels = [];
      listBatchModels.addAll(add);
      listBatchModels.addAll(update);

      //save user batch details to local db
      SessionManager.instance.listBatchModel = listBatchModels;
      await saveUserDetails(listBatchModels);
      emit(GetUserBatchsCompletedState());
    } catch (e) {
      AppMessage.errorMessage(e.toString());
      rethrow;
    }
  }

  saveProductDetails(List<ProductModel> listProductModels) async {
    final userCode = SessionManager.instance.userModel.userCode;
    await DBHelper.deleteAllUserProduct(userCode);
    await DBHelper.saveUserProductDetails(listProductModels);
  }

  saveUserDetails(List<UserBatchModel> listBatchModel) async {
    final userCode = SessionManager.instance.userModel.userCode;
    await DBHelper.deleteAllUserBatch(userCode);
    await DBHelper.saveUserBatchDetails(listBatchModel);
  }
}

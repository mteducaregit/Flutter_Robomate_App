import 'package:robomate/bloc/base_bloc.dart';
import 'package:robomate/helpers/app_message.dart';
import 'package:robomate/helpers/db_helper/db_helper.dart';
import 'package:robomate/models/banner_model.dart';
import 'package:robomate/models/product_model.dart';
import 'package:robomate/repository/auth_repo.dart';
import 'package:robomate/repository/home_repo.dart';
import 'package:robomate/utils/session_manager.dart';

part 'home_screen_state.dart';

class HomeScreenCubit extends BaseCubit<HomeScreenState> {
  HomeScreenCubit() : super(initialValue: HomeScreenInitial());

  saveProductDetails(List<ProductModel> listProductModels) async {
    final userCode = SessionManager.instance.userModel.userCode;
    await DBHelper.deleteAllUserProduct(userCode);
    await DBHelper.saveUserProductDetails(listProductModels);
  }

  void getUserProductDetailsEvent() async {
    AuthRepository authRepository = AuthRepository();
    try {
      await authRepository.getUserProductDetails().then((response) async {
        ProductModelResponse productResponse =
            ProductModelResponse.fromJson(response.data);

        final isUatUser = productResponse.isUatUser;
        final add = productResponse.addList ?? [];
        final update = productResponse.updateList ?? [];

        pref.isUATProduct = isUatUser;
        List<ProductModel> listProductModels = [];

        listProductModels.addAll(add);
        listProductModels.addAll(update);

        SessionManager.instance.listProductModel = listProductModels;
        if (listProductModels.isNotEmpty) {
          pref.selectedProduct = listProductModels.first;
          SessionManager.instance.selectedProduct = listProductModels.first;
          pref.productStartDate =
              pref.selectedProduct?.validityStartDate.toString();
          pref.productEndDate =
              pref.selectedProduct?.validityEndDate.toString();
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
            pref.isDownloadContentStructure =
                addList.isDownloadContentstructure;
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
        emit(TopBannerState());
      });
      // emit(state);
    } catch (e) {
      AppMessage.errorMessage(e.toString());
      rethrow;
    }
  }

  void getProductBanner() async {
    HomeRepository homeRepository = HomeRepository();
    final productCode = SessionManager.instance.selectedProduct.productCode;
    emit(BannerPicsInitState());
    try {
      await homeRepository.getProductBanner(productCode).then((response) {
        BannerModelResponse res = BannerModelResponse.fromJson(response.data);
        emit(BannerPicsState(response: res));
      });
    } catch (e) {
      rethrow;
    }
  }
}

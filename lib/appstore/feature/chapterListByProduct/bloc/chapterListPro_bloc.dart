import 'package:appstore/appstore/repository/roboappstore_repository.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import '../../../../helpers/app_message.dart';
import '../../../../storage/app_shared_pref.dart';
import '../../../../utils/session_manager.dart';
import '../../../repository/roboappstore_repositoryimpl.dart';
import '../event/chapterListPro_one_time_bloc.dart';
import '../event/chapterListPro_one_time_event.dart';
import 'chapterListPro_event.dart';
import 'chapterListPro_state.dart';

class ChapterListProBloc
    extends Bloc<ChapterlistproEvent, ChapterlistproState> {
  final RoboAppstoreRepositoryImpl repository;

  ChapterListProBloc({required this.repository})
      : super(ChapterlistproState.initial()) {
    on<ChapterlistproEvent>((event, emit) async {
      switch (event) {
        case getChapterListPro():
          await fetchChapterListByProductCode(
              productCode: event.productCode,
              oneTimeBloc: event.oneTimeBloc,
              emitter: emit);
          break;
        case getAddToCart():
          await _onAddToCart(
              product: event.product,
              oneTimeBloc: event.oneTimeBloc,
              emitter: emit,
              deviceCode: event.deviceCode);
          break;
      }
    });
  }

  Future<void> fetchChapterListByProductCode({
    required String productCode,
    required ChapterlistproOneTimeBloc oneTimeBloc,
    required Emitter<ChapterlistproState> emitter,
  }) async {
    oneTimeBloc.add(ChapterlistproOneTimeShowLoaderEvent());
    try {
      final chapterListByProduct =
          await repository.chapterListByProductCode(productCode: productCode);
      if (chapterListByProduct.isEmpty) {
        emit(state.copyWith(
          uiState: ChapterlistproEmpty(),
          chapterListByProduct: [],
        ));
      } else {
        emit(state.copyWith(
          uiState: ChapterlistproHasData(),
          chapterListByProduct: chapterListByProduct,
        ));
      }
      oneTimeBloc.add(ChapterlistproOneTimeHideLoaderEvent());
    } catch (e) {
      oneTimeBloc.add(ChapterlistproOneTimeHideLoaderEvent());
      AppMessage.errorMessage(e.toString());
      rethrow;
    }
  }

  Future<void> _onAddToCart({
    required String deviceCode,
    required String product,
    required ChapterlistproOneTimeBloc oneTimeBloc,
    required Emitter<ChapterlistproState> emitter,
  }
      // FetchAddToCart event, Emitter<ChapterListByProductState> emit
      ) async {
    try {
      /* AppSharedPref pref = AppSharedPref.instance;
      var deviceCode = pref.deviceCode;
      */ /*final cartModel =
          await repository.fetchAddToCart(event.product, deviceCode);*/ /*
      var cardId = cartModel.table.firstOrNull?.cartId;
      var previusCardId = pref.appStoreCardId;
      if (previusCardId == null || previusCardId.isEmpty) {
        pref.appStoreCardId = cardId;
      } else {
        pref.appStoreCardId = "${previusCardId},${cardId}";
      }
      var count = pref.getUserBudgetCount(
              SessionManager.instance.selectedProduct.productCode) ??
          0;
      count++;

      pref.setUserBudgetCount(
          count, SessionManager.instance.selectedProduct.productCode);
   //   pref?.setAppStoreCardCountForProduct(1, event.product?.productCode);
      AppMessage.successMessage("Cart has been added successfully.");*/
    } catch (e) {
      AppMessage.errorMessage(e.toString());
    } finally {
      // hideLoader(event.context);
    }
  }
}

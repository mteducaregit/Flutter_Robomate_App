import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:mtcomman/utils/session_manager.dart';
import '../../../helper/app_message.dart';
import '../../../helper/widgets/loader.dart';
import '../../../repository/roboappstore_repository.dart';
import 'package:mtcomman/storage/app_shared_pref.dart';
import 'package:mtcomman/utils/session_manager.dart';

import 'chapterlistbyproduct_event.dart';
import 'chapterlistbyproduct_state.dart';

class ChapterListProductBloc
    extends Bloc<ChapterListByProductEvent, ChapterListByProductState> {
  final RoboAppstoreRepository repository;

  ChapterListProductBloc(this.repository) : super(ChapterInitial()) {
    on<FetchChapters>(_onFetchChapters);
    on<FetchAddToCart>(_onAddToCart);
  }

  Future<void> _onFetchChapters(
      FetchChapters event, Emitter<ChapterListByProductState> emit) async {
    showLoader(event.context);
    try {
      final chapters =
          await repository.chapterListByProductCode(event.productCode);
      emit(ChapterLoaded(chapters));
    } catch (e) {
      AppMessage.errorMessage(e.toString());
    }finally{
      hideLoader(event.context);
    }
  }

  Future<void> _onAddToCart(
      FetchAddToCart event, Emitter<ChapterListByProductState> emit) async {
    showLoader(event.context);

    try {
      AppSharedPref pref = AppSharedPref.instance;
      var deviceCode = pref.deviceCode;
      final cartModel =
          await repository.fetchAddToCart(event.product, deviceCode);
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
      pref?.setAppStoreCardCountForProduct(1, event.product?.productCode);
      AppMessage.successMessage("Cart has been added successfully.");

    } catch (e) {
      AppMessage.errorMessage(e.toString());
    }  finally{
  hideLoader(event.context);
  }
  }
}

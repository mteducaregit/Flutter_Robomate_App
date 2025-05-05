import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:appstore/appstore/repository/roboappstore_repository.dart';
import 'package:mtcomman/helpers/app_common.dart';
import 'package:mtcomman/helpers/app_message.dart';
import 'package:mtcomman/storage/app_shared_pref.dart';
import 'package:mtcomman/utils/session_manager.dart';

import 'cartitem_event.dart';
import 'cartitem_state.dart';

class CartBloc extends Bloc<CartEvent, CartState> {
  final RoboAppstoreRepository repository;

  CartBloc(this.repository) : super(CartInitial()) {
    on<FetchCartDetails>(_onFetchCartDetails);
    on<FetchReferedTransactionToParent>(_onFetchReferedTransactionToParent);
    on<HandleRemoveItem>(_onHandleRemoveItem);
    on<VerifyDiscountCode>(_onVerifyDiscountCode);
  }

  Future<void> _onFetchCartDetails(
      FetchCartDetails event, Emitter<CartState> emit) async {
    showLoader(event.context);
    try {
      final cartItems = await repository.getCartDetails(
        event.userCode,
        event.cartIds,
      );
      emit(CartLoaded(cartItems));
    } catch (e) {
      AppMessage.errorMessage("Failed to fetch cart details");
    } finally {
      hideLoader(event.context);
    }
  }

  Future<void> _onFetchReferedTransactionToParent(
      FetchReferedTransactionToParent event, Emitter<CartState> emit) async {
    showLoader(event.context);
    try {
      AppSharedPref pref = AppSharedPref.instance;
      final transactionId = await repository.getReferedTransactionToParent(
          userCode: pref.userModel?.userCode,
          emailId: event.emailId,
          mobileNo: event.mobileNo,
          cartIds: event.cartIds,
          linkType: event.linkType.toString(),
          paymentAmount: event.amount);

      hideLoader(event.context);
      emit(CartNavigateToHome(transactionId));
    } catch (e) {
      hideLoader(event.context);
      AppMessage.errorMessage("Failed to fetch cart details");
    } finally {}
  }

  Future<void> _onHandleRemoveItem(
      HandleRemoveItem event, Emitter<CartState> emit) async {
    showLoader(event.context);
    try {
      AppSharedPref pref = AppSharedPref.instance;
      pref.setAppStoreCardCountForProduct(0, event.cartItem?.productCode);
      await repository.removeProductFromAppStoreCart(
          cardId: event.cartItem.cartID);
      var previousCartId = pref.appStoreCardId;
      if (previousCartId != null) {
        String cartId = previousCartId!.replaceAll(event.cartItem.cartID, "");
        if (cartId == ",") {
          pref.appStoreCardId = "";
        } else {
          pref.appStoreCardId = cartId;
        }

        var count = pref.getUserBudgetCount(
            SessionManager.instance.selectedProduct.productCode);
        count--;
        if (count >= 0) {
          pref.setUserBudgetCount(
              count, SessionManager.instance.selectedProduct.productCode);
        }
        hideLoader(event.context);
        var userCode = SessionManager.instance.userModel.userCode;

        final cartItems = await repository.getCartDetails(
          userCode,
          cartId,
        );
        emit(CartLoaded(cartItems));
      }
    } catch (e) {
      AppMessage.errorMessage("Failed to fetch cart details");
    } finally {
      hideLoader(event.context);
    }
  }

  Future<void> _onVerifyDiscountCode(
      VerifyDiscountCode event, Emitter<CartState> emit) async {
    showLoader(event.context);
    try {
      AppSharedPref pref = AppSharedPref.instance;

      var model = await repository.verifyDiscountCode(
          userCode: pref.userModel?.userCode,
          discountCode: event.discountCode,
          cardId: pref.appStoreCardId);
      hideLoader(event.context);

      AppMessage.successMessage(
          model.promoCodeMsg.firstOrNull?.msgText ?? "Valid Promo Code");
    } catch (e) {
      hideLoader(event.context);
      AppMessage.errorMessage("Failed to Verify Code");
    } finally {}
  }
}

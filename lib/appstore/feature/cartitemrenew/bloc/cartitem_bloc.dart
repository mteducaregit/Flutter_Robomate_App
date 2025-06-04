import 'package:appstore/appstore/repository/roboappstore_repository.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:robomate/appstore/feature/cartitemrenew/event/cartitem_one_time_event.dart';
import '../../../../helpers/app_message.dart';
import '../../../../storage/app_shared_pref.dart';
import '../../../../utils/session_manager.dart';
import '../../../repository/roboappstore_repositoryimpl.dart';
import '../event/cartitem_one_time_bloc.dart';
import 'cartitem_event.dart';
import 'cartitem_state.dart';

class CartitemBloc extends Bloc<CartEvent, CartitemState> {
  final RoboAppstoreRepositoryImpl repository;

  CartitemBloc({required this.repository}) : super(CartInitial()) {
    on<CartEvent>((event, emit) async {
      switch (event) {
        case FetchCartDetails():
          _onFetchCartDetails(
            userCode: event.userCode,
            cartIds: event.cartIds.toString(),
            emit: emit,
            oneTimeBloc: event.oneTimeBloc,
          );
          break;
        case FetchReferedTransactionToParent():
          _onFetchReferedTransactionToParent(
            emailId: event.emailId,
            mobileNo: event.mobileNo,
            cartIds: event.cartIds.toString(),
            linkType: event.linkType.toString(),
            amount: event.amount,
            emit: emit,
            oneTimeBloc: event.oneTimeBloc,
          );
          break;
        case HandleRemoveItem():
          _onHandleRemoveItem(
              event: event, emit: emit, oneTimeBloc: event.oneTimeBloc);

          break;
        case VerifyDiscountCode():
          _onVerifyDiscountCode(
              emitter: emit,
              discountCode: event.discountCode,
              oneTimeBloc: event.oneTimeBloc);
          break;
      }
    });
  }

  Future<void> _onFetchCartDetails({
    required String userCode,
    required String cartIds,
    required Emitter<CartitemState> emit,
    required CartitemOneTimeBloc oneTimeBloc,
  }) async {
    oneTimeBloc.add(CartitemOneTimeShowLoaderEvent());
    try {
      final cartItems = await repository.getCartDetails(
        userCode,
        cartIds,
      );
      emit(CartLoaded(cartItems));
      oneTimeBloc.add(CartitemOneTimeHideLoaderEvent());
    } catch (e) {
      AppMessage.errorMessage("Failed to fetch cart details");
    } finally {
      oneTimeBloc.add(CartitemOneTimeHideLoaderEvent());
    }
  }

  Future<void> _onFetchReferedTransactionToParent({
    required String emailId,
    required String mobileNo,
    required String cartIds,
    required String linkType,
    required int amount,
    required Emitter<CartitemState> emit,
    required CartitemOneTimeBloc oneTimeBloc,
  }) async {
    try {
      oneTimeBloc.add(CartitemOneTimeShowLoaderEvent());
      AppSharedPref pref = AppSharedPref.instance;
      final transactionId = await repository.getReferedTransactionToParent(
          userCode: pref.userModel?.userCode,
          emailId: emailId,
          mobileNo: mobileNo,
          cartIds: cartIds,
          linkType: linkType.toString(),
          paymentAmount: amount);

      emit(CartNavigateToHome(transactionId));
      oneTimeBloc.add(CartitemOneTimeHideLoaderEvent());
    } catch (e) {
      AppMessage.errorMessage("Failed to fetch cart details");
    } finally {
      oneTimeBloc.add(CartitemOneTimeHideLoaderEvent());
    }
  }

  Future<void> _onHandleRemoveItem({
    required HandleRemoveItem event,
    required Emitter<CartitemState> emit,
    required CartitemOneTimeBloc oneTimeBloc,
  }) async {
    try {
      oneTimeBloc.add(CartitemOneTimeShowLoaderEvent());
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

        var userCode = SessionManager.instance.userModel.userCode;

        final cartItems = await repository.getCartDetails(
          userCode,
          cartId,
        );
        emit(CartLoaded(cartItems));
        oneTimeBloc.add(CartitemOneTimeHideLoaderEvent());
      }
    } catch (e) {
      AppMessage.errorMessage("Failed to fetch cart details");
    } finally {
      oneTimeBloc.add(CartitemOneTimeHideLoaderEvent());
    }
  }

  Future<void> _onVerifyDiscountCode({
    required Emitter<CartitemState> emitter,
    required String discountCode,
    required CartitemOneTimeBloc oneTimeBloc,
  }) async {
    try {
      oneTimeBloc.add(CartitemOneTimeShowLoaderEvent());
      AppSharedPref pref = AppSharedPref.instance;

      var model = await repository.verifyDiscountCode(
          userCode: pref.userModel?.userCode,
          discountCode: discountCode,
          cardId: pref.appStoreCardId);

      AppMessage.successMessage(
          model.promoCodeMsg.firstOrNull?.msgText ?? "Valid Promo Code");
      oneTimeBloc.add(CartitemOneTimeHideLoaderEvent());
    } catch (e) {
      AppMessage.errorMessage("Failed to Verify Code");
    } finally {
      oneTimeBloc.add(CartitemOneTimeHideLoaderEvent());
    }
  }
}

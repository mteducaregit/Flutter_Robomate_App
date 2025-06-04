import 'package:appstore/appstore/feature/cartitem/cartitemmodel.dart';
import 'package:equatable/equatable.dart';

import '../../../../helpers/app_common.dart';

import '../event/cartitem_one_time_bloc.dart';

abstract class CartEvent extends Equatable {
  @override
  List<Object> get props => [];
}

final class FetchCartDetails extends CartEvent {
  final String userCode;
  final String? cartIds;
  BuildContext context;
  final CartitemOneTimeBloc oneTimeBloc;
  FetchCartDetails(
      {required this.userCode,
      required this.cartIds,
      required this.oneTimeBloc,
      required this.context});

  @override
  List<Object> get props => [
        userCode,
        cartIds ?? "",
      ];
}

class FetchReferedTransactionToParent extends CartEvent {
  final String emailId;
  final String mobileNo;
  final String? cartIds;
  int linkType = 1;
  final int amount;
  BuildContext context;
  final CartitemOneTimeBloc oneTimeBloc;
  FetchReferedTransactionToParent(
      {required this.context,
      required this.emailId,
      required this.mobileNo,
      required this.cartIds,
      required this.linkType,
      required this.amount,
      required this.oneTimeBloc});

  @override
  List<Object> get props =>
      [emailId, mobileNo, cartIds ?? "", linkType, amount];
}

class HandleRemoveItem extends CartEvent {
  CartItem cartItem;
  BuildContext context;
  final CartitemOneTimeBloc oneTimeBloc;
  HandleRemoveItem(
      {required this.context,
      required this.cartItem,
      required this.oneTimeBloc});

  @override
  List<Object> get props => [
        cartItem,
      ];
}

class VerifyDiscountCode extends CartEvent {
  String discountCode;
  BuildContext context;
  final CartitemOneTimeBloc oneTimeBloc;
  VerifyDiscountCode(
      {required this.context,
      required this.discountCode,
      required this.oneTimeBloc});

  @override
  List<Object> get props => [
        discountCode,
      ];
}

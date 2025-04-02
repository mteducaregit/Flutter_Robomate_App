import 'package:equatable/equatable.dart';
import 'package:robomate/helpers/app_common.dart';

import '../cartitemmodel.dart';

abstract class CartEvent extends Equatable {
  @override
  List<Object> get props => [];
}

class FetchCartDetails extends CartEvent {
  final String userCode;
  final String? cartIds;
BuildContext context;
  FetchCartDetails(
    this.userCode,
    this.cartIds,
      this.context
  );

  @override
  List<Object> get props => [
        userCode,
         cartIds??"",
      ];
}
class FetchReferedTransactionToParent extends CartEvent {

  final String emailId;
  final String mobileNo;
  final String? cartIds;
   int linkType=1;
final int amount;
  BuildContext context;
  FetchReferedTransactionToParent(
  this.context,
      this.emailId,
      this.mobileNo,
      this.cartIds,
      this.linkType,
    this.amount
      );

  @override
  List<Object> get props => [
    emailId,
    mobileNo,
    cartIds??"",
    linkType,
    amount
  ];
}


class HandleRemoveItem extends CartEvent {

   CartItem cartItem;
   BuildContext context;
  HandleRemoveItem(
   this.context,
      this.cartItem,
      );

  @override
  List<Object> get props => [
    cartItem,
  ];
}

class VerifyDiscountCode extends CartEvent {

  String discountCode;
  BuildContext context;
  VerifyDiscountCode(
      this.context,
      this.discountCode,
      );

  @override
  List<Object> get props => [
    discountCode,
  ];
}
import 'package:equatable/equatable.dart';

class AddToCartModel extends Equatable {
  final String cartId;
  final String tokenId;
  final String productCode;
  final String planId;
  final int qty;
  final double price;
  final bool isActive;
  final bool isDeleted;
  final String createdDate;
  final String transactionId;
  final bool isSubscription;
  final int monthCount;
  final int totalAvailMonth;
  final double planPrice;
  final double devicePrice;
  final String deviceCode;

  const AddToCartModel({
    required this.cartId,
    required this.tokenId,
    required this.productCode,
    required this.planId,
    required this.qty,
    required this.price,
    required this.isActive,
    required this.isDeleted,
    required this.createdDate,
    required this.transactionId,
    required this.isSubscription,
    required this.monthCount,
    required this.totalAvailMonth,
    required this.planPrice,
    required this.devicePrice,
    required this.deviceCode,
  });

  @override
  List<Object?> get props => [
        cartId,
        tokenId,
        productCode,
        planId,
        qty,
        price,
        isActive,
        isDeleted,
        createdDate,
        transactionId,
        isSubscription,
        monthCount,
        totalAvailMonth,
        planPrice,
        devicePrice,
        deviceCode,
      ];
}

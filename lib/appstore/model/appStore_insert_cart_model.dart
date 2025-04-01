import 'dart:convert';

class AppStoreInsertCartModel {
  List<AppStoreCartItem> table;

  AppStoreInsertCartModel({required this.table});

  factory AppStoreInsertCartModel.fromJson(Map<String, dynamic> json) {
    return AppStoreInsertCartModel(
      table: (json['Table'] as List<dynamic>?)?.map((e) => AppStoreCartItem.fromJson(e)).toList() ?? [],
    );
  }
}

class AppStoreCartItem {
  String? cartId;
  String? tokenId;
  String? productCode;
  String? planId;
  int? qty;
  double? price;
  bool? isActive;
  bool? isDeleted;
  String? createdDate;
  String? transactionId;
  bool? isSubscription;
  int? monthCount;
  int? totalAvailMonth;
  int? planPrice;
  String? devicePrice;
  String? deviceCode;

  AppStoreCartItem({
    this.cartId,
    this.tokenId,
    this.productCode,
    this.planId,
    this.qty,
    this.price,
    this.isActive,
    this.isDeleted,
    this.createdDate,
    this.transactionId,
    this.isSubscription,
    this.monthCount,
    this.totalAvailMonth,
    this.planPrice,
    this.devicePrice,
    this.deviceCode,
  });

  factory AppStoreCartItem.fromJson(Map<String, dynamic> json) {
    return AppStoreCartItem(
      cartId: json['CartId'] as String?,
      tokenId: json['TokenId'] as String?,
      productCode: json['ProductCode'] as String?,
      planId: json['PlanId'] as String?,
      qty: (json['Qty'] as num?)?.toInt(),
      price: (json['Price'] as num?)?.toDouble(),
      isActive: json['IsActive'] == true || json['IsActive'] == 'true',
      isDeleted: json['IsDeleted'] == true || json['IsDeleted'] == 'true',
      createdDate: json['CreatedDate'] as String?,
      transactionId: json['TransactionId'] as String?,
      isSubscription: json['IsSubscription'] == true || json['IsSubscription'] == 'true',
      monthCount:(json['MonthCount'] as num?)?.toInt(),
      totalAvailMonth: (json['TotalAvailMonth'] as num?)?.toInt(),
      planPrice:  (json['PlanPrice'] as num?)?.toInt(),
      devicePrice: json['DevicePrice'] as String?,
      deviceCode: json['DeviceCode'] as String?,
    );
  }
}

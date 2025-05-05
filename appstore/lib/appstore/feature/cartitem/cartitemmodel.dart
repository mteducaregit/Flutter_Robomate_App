class CartItem {
  final String cartID;
  final String tokenId;
  final String productCode;
  final String planId;
  final String qty;
  final String? price;
  final String isActive;
  final String isDeleted;
  final String createdDate;
  final String transactionId;
  final String productName;
  final String planName;
  final String isSubscription;
  final String monthCount;
  final String totalAvailMonth;
  final String planActPrice;
  final String devicePrice;
  final String deviceCode;
  final String isValidate;
  final String errMsg;

  CartItem({
    required this.cartID,
    required this.tokenId,
    required this.productCode,
    required this.planId,
    required this.qty,
    required this.price,
    required this.isActive,
    required this.isDeleted,
    required this.createdDate,
    required this.transactionId,
    required this.productName,
    required this.planName,
    required this.isSubscription,
    required this.monthCount,
    required this.totalAvailMonth,
    required this.planActPrice,
    required this.devicePrice,
    required this.deviceCode,
    required this.isValidate,
    required this.errMsg,
  });

  factory CartItem.fromJson(Map<String, dynamic> json) {
    return CartItem(
      cartID: json['CartID'] ?? '',
      tokenId: json['TokenId'] ?? '',
      productCode: json['ProductCode'] ?? '',
      planId: json['PlanId'] ?? '',
      qty: json['Qty'] ?? '',
      price: json['Price'] ?? '',
      isActive: json['IsActive'] ?? '',
      isDeleted: json['IsDeleted'] ?? '',
      createdDate: json['CreatedDate'] ?? '',
      transactionId: json['TransactionId'] ?? '',
      productName: json['ProductName'] ?? '',
      planName: json['PlanName'] ?? '',
      isSubscription: json['IsSubscription'] ?? '',
      monthCount: json['MonthCount'] ?? '',
      totalAvailMonth: json['TotalAvailMonth'] ?? '',
      planActPrice: json['PlanActPrice'] ?? '',
      devicePrice: json['DevicePrice'] ?? '',
      deviceCode: json['deviceCode'] ?? '',
      isValidate: json['IsValidate'] ?? '',
      errMsg: json['ErrMsg'] ?? '',
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'CartID': cartID,
      'TokenId': tokenId,
      'ProductCode': productCode,
      'PlanId': planId,
      'Qty': qty,
      'Price': price,
      'IsActive': isActive,
      'IsDeleted': isDeleted,
      'CreatedDate': createdDate,
      'TransactionId': transactionId,
      'ProductName': productName,
      'PlanName': planName,
      'IsSubscription': isSubscription,
      'MonthCount': monthCount,
      'TotalAvailMonth': totalAvailMonth,
      'PlanActPrice': planActPrice,
      'DevicePrice': devicePrice,
      'deviceCode': deviceCode,
      'IsValidate': isValidate,
      'ErrMsg': errMsg,
    };
  }
}

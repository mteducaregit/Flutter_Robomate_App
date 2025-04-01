import 'dart:convert';

import 'package:equatable/equatable.dart';
import 'package:flutter/foundation.dart';


class AppStoreValidateModel {
  final String? cartID;
  final String? tokenId;
  final String? productCode;
  final String? planId;
  final String? qty;
  final String? price;
  final String? isActive;
  final String? isDeleted;
  final String? createdDate;
  final String? transactionId;
  final String? productName;
  final String? planName;
  final String? isSubscription;
  final String? monthCount;
  final String? totalAvailMonth;
  final String? planActPrice;
  final String? devicePrice;
  final String? deviceCode;
  final String? isValidate;
  final String? errMsg;

  const AppStoreValidateModel({
    this.cartID,
    this.tokenId,
    this.productCode,
    this.planId,
    this.qty,
    this.price,
    this.isActive,
    this.isDeleted,
    this.createdDate,
    this.transactionId,
    this.productName,
    this.planName,
    this.isSubscription,
    this.monthCount,
    this.totalAvailMonth,
    this.planActPrice,
    this.devicePrice,
    this.deviceCode,
    this.isValidate,
    this.errMsg,
  });

  /// Factory method to create an instance from JSON
  factory AppStoreValidateModel.fromJson(Map<String, dynamic> json) {
    return AppStoreValidateModel(
      cartID: json['CartID'],
      tokenId: json['TokenId'],
      productCode: json['ProductCode'],
      planId: json['PlanId'],
      qty: json['Qty'],
      price: json['Price'],
      isActive: json['IsActive'],
      isDeleted: json['IsDeleted'],
      createdDate: json['CreatedDate'],
      transactionId: json['TransactionId'],
      productName: json['ProductName'],
      planName: json['PlanName'],
      isSubscription: json['IsSubscription'],
      monthCount: json['MonthCount'],
      totalAvailMonth: json['TotalAvailMonth'],
      planActPrice: json['PlanActPrice'],
      devicePrice: json['DevicePrice'],
      deviceCode: json['deviceCode'],
      isValidate: json['IsValidate'],
      errMsg: json['ErrMsg'],
    );
  }

  /// Convert object to JSON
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



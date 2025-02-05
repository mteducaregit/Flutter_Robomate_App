class ProductListModel {
  final List<ProductDetails> productDetails;
  final List<ProductPlanDetails> productPlanDetails;
  final List<dynamic> productDeviceDetails;

  ProductListModel({
    required this.productDetails,
    required this.productPlanDetails,
    required this.productDeviceDetails,
  });

  factory ProductListModel.fromJson(Map<String, dynamic> json) {
    return ProductListModel(
      productDetails: (json['ProductDetails'] as List)
          .map((e) => ProductDetails.fromJson(e))
          .toList(),
      productPlanDetails: (json['ProductPlanDetails'] as List)
          .map((e) => ProductPlanDetails.fromJson(e))
          .toList(),
      productDeviceDetails: json['ProductDeviceDetails'] ?? [],
    );
  }
}

class ProductDetails {
  final String productCode;
  final String productName;
  final String productDescription;
  final String? additionalInfo;
  final String graphics;
  final String colorCode;
  final String iconFont;
  final String planId;
  final int planPrice;

  ProductDetails({
    required this.productCode,
    required this.productName,
    required this.productDescription,
    required this.additionalInfo,
    required this.graphics,
    required this.colorCode,
    required this.iconFont,
    required this.planId,
    required this.planPrice,
  });

  factory ProductDetails.fromJson(Map<String, dynamic> json) {
    return ProductDetails(
      productCode: json['ProductCode'],
      productName: json['ProductName'],
      productDescription: json['ProductDescription'] ?? '',
      additionalInfo: json['AdditionalInfo'],
      graphics: json['Graphics'],
      colorCode: json['ColorCode'],
      iconFont: json['IconFont'],
      planId: json['PlanId'],
      planPrice: json['PlanPrice'],
    );
  }
}

class ProductPlanDetails {
  final String productCode;
  final String productName;
  final String planId;
  final String planName;
  final String validityEndDate;
  final int totalAvailMonth;
  final int planPrice;
  final bool isSubscription;
  final String productDescription;
  final String contentMsg;
  final String deliver;
  final String plantileDesc;
  final String isDiscount;
  final String isDevice;
  final String isDisplayActPrice;
  final String isActPrice;
  final String isActPricePercentage;
  final String isDisplayFinServe;
  final int finServMinAmount;
  final String finServDesc;
  final String isDisplayBundleDiv;
  final String bundleDescription;

  ProductPlanDetails({
    required this.productCode,
    required this.productName,
    required this.planId,
    required this.planName,
    required this.validityEndDate,
    required this.totalAvailMonth,
    required this.planPrice,
    required this.isSubscription,
    required this.productDescription,
    required this.contentMsg,
    required this.deliver,
    required this.plantileDesc,
    required this.isDiscount,
    required this.isDevice,
    required this.isDisplayActPrice,
    required this.isActPrice,
    required this.isActPricePercentage,
    required this.isDisplayFinServe,
    required this.finServMinAmount,
    required this.finServDesc,
    required this.isDisplayBundleDiv,
    required this.bundleDescription,
  });

  factory ProductPlanDetails.fromJson(Map<String, dynamic> json) {
    return ProductPlanDetails(
      productCode: json['ProductCode'],
      productName: json['ProductName'],
      planId: json['PlanId'],
      planName: json['PlanName'],
      validityEndDate: json['ValidityEndDate'],
      totalAvailMonth: json['TotalAvailMonth'],
      planPrice: json['PlanPrice'],
      isSubscription: json['IsSubscription'],
      productDescription: json['ProductDescription'],
      contentMsg: json['ContentMsg'],
      deliver: json['deliver'],
      plantileDesc: json['PlantileDesc'],
      isDiscount: json['IsDiscount'],
      isDevice: json['IsDevice'],
      isDisplayActPrice: json['ISDispayActPrice'],
      isActPrice: json['ISActPrice'],
      isActPricePercentage: json['ISActPricePercentage'],
      isDisplayFinServe: json['IsDisplayFinServe'],
      finServMinAmount: json['FinServMinAmount'],
      finServDesc: json['FinServDesc'],
      isDisplayBundleDiv: json['IsDisplayBundleDiv'],
      bundleDescription: json['BundleDescription'],
    );
  }
}
